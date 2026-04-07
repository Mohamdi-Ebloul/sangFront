import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../data/models/donor_model.dart';
import '../../data/services/api_service.dart';
import '../../utils/api_constants.dart' as app_constants;

/// Events for DonorCubit
abstract class DonorEvent extends Equatable {
  const DonorEvent();

  @override
  List<Object?> get props => [];
}

class FetchDonorsEvent extends DonorEvent {
  final String? bloodType;
  final String? wilaya;
  final int page;

  const FetchDonorsEvent({
    this.bloodType,
    this.wilaya,
    this.page = 1,
  });

  @override
  List<Object?> get props => [bloodType, wilaya, page];
}

class SearchDonorsEvent extends DonorEvent {
  final String bloodType;
  final String wilaya;

  const SearchDonorsEvent({
    required this.bloodType,
    required this.wilaya,
  });

  @override
  List<Object?> get props => [bloodType, wilaya];
}

class CreateDonorProfileEvent extends DonorEvent {
  final String bloodType;

  const CreateDonorProfileEvent(this.bloodType);

  @override
  List<Object?> get props => [bloodType];
}

class GetDonorDetailEvent extends DonorEvent {
  final int donorId;

  const GetDonorDetailEvent(this.donorId);

  @override
  List<Object?> get props => [donorId];
}

/// States for DonorCubit
abstract class DonorState extends Equatable {
  const DonorState();

  @override
  List<Object?> get props => [];
}

class DonorInitial extends DonorState {
  const DonorInitial();
}

class DonorLoading extends DonorState {
  const DonorLoading();
}

class DonorsLoaded extends DonorState {
  final List<DonorModel> donors;
  final bool hasMore;

  const DonorsLoaded({
    required this.donors,
    this.hasMore = false,
  });

  @override
  List<Object?> get props => [donors, hasMore];
}

class DonorDetailLoaded extends DonorState {
  final DonorModel donor;

  const DonorDetailLoaded(this.donor);

  @override
  List<Object?> get props => [donor];
}

class DonorProfileCreated extends DonorState {
  final DonorModel donor;

  const DonorProfileCreated(this.donor);

  @override
  List<Object?> get props => [donor];
}

class DonorProfileLoaded extends DonorState {
  final DonorModel donor;

  const DonorProfileLoaded(this.donor);

  @override
  List<Object?> get props => [donor];
}

class DonorFailure extends DonorState {
  final String message;

  const DonorFailure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Cubit for managing donors
class DonorCubit extends Cubit<DonorState> {
  final ApiService apiService;
  final SharedPreferences prefs;

  DonorCubit({required this.apiService, required this.prefs})
      : super(const DonorInitial());

  /// Fetch donors with optional filters
  Future<void> fetchDonors({
    String? bloodType,
    String? wilaya,
    int page = 1,
  }) async {
    emit(const DonorLoading());
    try {
      final donors = await apiService.getDonors(
        bloodType: bloodType,
        wilaya: wilaya,
        page: page,
      );

      emit(DonorsLoaded(
        donors: donors,
        hasMore: donors.length >= 20,
      ));
    } on ApiException catch (e) {
      emit(DonorFailure(e.message));
    } catch (e) {
      emit(DonorFailure('Failed to fetch donors: $e'));
    }
  }

  /// Search donors by blood type and wilaya
  Future<void> searchDonors({
    required String bloodType,
    required String wilaya,
  }) async {
    emit(const DonorLoading());
    try {
      final donors = await apiService.getDonors(
        bloodType: bloodType,
        wilaya: wilaya,
      );

      if (donors.isEmpty) {
        emit(const DonorFailure('No donors found for this criteria'));
      } else {
        emit(DonorsLoaded(
          donors: donors,
          hasMore: false,
        ));
      }
    } on ApiException catch (e) {
      emit(DonorFailure(e.message));
    } catch (e) {
      emit(DonorFailure('Search failed: $e'));
    }
  }

  /// Get donor details by ID
  Future<void> getDonorDetail(int donorId) async {
    emit(const DonorLoading());
    try {
      final donor = await apiService.getDonorById(donorId);
      emit(DonorDetailLoaded(donor));
    } on ApiException catch (e) {
      emit(DonorFailure(e.message));
    } catch (e) {
      emit(DonorFailure('Failed to fetch donor details: $e'));
    }
  }

  /// Create donor profile for current user
  Future<void> createDonorProfile(String bloodType) async {
    emit(const DonorLoading());
    try {
      final donor = await apiService.createDonorProfile(bloodType);
      await _persistDonorProfile(donor);
      emit(DonorProfileCreated(donor));
    } on ApiException catch (e) {
      emit(DonorFailure(e.message));
    } catch (e) {
      emit(DonorFailure('Failed to create donor profile: $e'));
    }
  }

  Future<void> refreshCurrentDonorProfile() async {
    try {
      final donor = await apiService.getCurrentDonorProfile();
      await _persistDonorProfile(donor);
      emit(DonorProfileLoaded(donor));
    } on ApiException catch (e) {
      if (e.statusCode == 404) {
        await clearStoredDonorProfile();
      }
    } catch (_) {
      // Keep the last cached donor profile on transient errors.
    }
  }

  Future<void> setDonorProfileFromAuth(DonorModel? donor) async {
    if (donor == null) {
      await clearStoredDonorProfile();
      return;
    }

    await _persistDonorProfile(donor);
  }

  Future<void> updateStoredDonorUser({
    required String name,
    required String phone,
    required String wilaya,
  }) async {
    final donorJson =
      prefs.getString(app_constants.StorageKeys.donorProfile);
    if (donorJson == null || donorJson.isEmpty) {
      return;
    }

    try {
      final donorMap = jsonDecode(donorJson) as Map<String, dynamic>;
      final donor = DonorModel.fromJson(donorMap);
      final updatedDonor = DonorModel(
        id: donor.id,
        user: donor.user.copyWith(
          name: name,
          phone: phone,
          wilaya: wilaya,
        ),
        bloodType: donor.bloodType,
        lastDonationDate: donor.lastDonationDate,
        isEligible: donor.isEligible,
        restrictionReason: donor.restrictionReason,
      );
      await _persistDonorProfile(updatedDonor);
    } catch (_) {
      await prefs.remove(app_constants.StorageKeys.donorProfile);
      await prefs.remove(app_constants.StorageKeys.donorBloodType);
    }
  }

  String? getStoredBloodType() {
    return prefs.getString(app_constants.StorageKeys.donorBloodType);
  }

  DonorModel? getStoredDonorProfile() {
    final donorJson =
        prefs.getString(app_constants.StorageKeys.donorProfile);
    if (donorJson == null || donorJson.isEmpty) {
      return null;
    }

    try {
      final donorMap = jsonDecode(donorJson) as Map<String, dynamic>;
      return DonorModel.fromJson(donorMap);
    } catch (_) {
      return null;
    }
  }

  bool? getStoredIsEligible() {
    return getStoredDonorProfile()?.isEligible;
  }

  Future<void> clearStoredDonorProfile() async {
    await prefs.remove(app_constants.StorageKeys.donorProfile);
    await prefs.remove(app_constants.StorageKeys.donorBloodType);
    await prefs.setBool(app_constants.StorageKeys.isDonor, false);
  }

  Future<void> _persistDonorProfile(DonorModel donor) async {
    await prefs.setString(
      app_constants.StorageKeys.donorProfile,
      jsonEncode(donor.toJson()),
    );
    await prefs.setString(
      app_constants.StorageKeys.donorBloodType,
      donor.bloodType,
    );
    await prefs.setBool(app_constants.StorageKeys.isDonor, true);
  }
}
