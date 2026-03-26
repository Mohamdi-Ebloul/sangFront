import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/blood_request_model.dart';
import '../../data/services/api_service.dart';

/// Events for BloodRequestCubit
abstract class BloodRequestEvent extends Equatable {
  const BloodRequestEvent();

  @override
  List<Object?> get props => [];
}

class FetchBloodRequestsEvent extends BloodRequestEvent {
  final String? bloodType;
  final String? wilaya;
  final int page;

  const FetchBloodRequestsEvent({
    this.bloodType,
    this.wilaya,
    this.page = 1,
  });

  @override
  List<Object?> get props => [bloodType, wilaya, page];
}

class CreateBloodRequestEvent extends BloodRequestEvent {
  final String patientName;
  final String bloodType;
  final String wilaya;
  final String hospital;

  const CreateBloodRequestEvent({
    required this.patientName,
    required this.bloodType,
    required this.wilaya,
    required this.hospital,
  });

  @override
  List<Object?> get props => [patientName, bloodType, wilaya, hospital];
}

class GetBloodRequestDetailEvent extends BloodRequestEvent {
  final int requestId;

  const GetBloodRequestDetailEvent(this.requestId);

  @override
  List<Object?> get props => [requestId];
}

/// States for BloodRequestCubit
abstract class BloodRequestState extends Equatable {
  const BloodRequestState();

  @override
  List<Object?> get props => [];
}

class BloodRequestInitial extends BloodRequestState {
  const BloodRequestInitial();
}

class BloodRequestLoading extends BloodRequestState {
  const BloodRequestLoading();
}

class BloodRequestsLoaded extends BloodRequestState {
  final List<BloodRequestModel> requests;
  final bool hasMore;

  const BloodRequestsLoaded({
    required this.requests,
    this.hasMore = false,
  });

  @override
  List<Object?> get props => [requests, hasMore];
}

class BloodRequestDetailLoaded extends BloodRequestState {
  final BloodRequestModel request;

  const BloodRequestDetailLoaded(this.request);

  @override
  List<Object?> get props => [request];
}

class BloodRequestCreated extends BloodRequestState {
  final BloodRequestModel request;

  const BloodRequestCreated(this.request);

  @override
  List<Object?> get props => [request];
}

class BloodRequestFailure extends BloodRequestState {
  final String message;

  const BloodRequestFailure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Cubit for managing blood requests
class BloodRequestCubit extends Cubit<BloodRequestState> {
  final ApiService apiService;

  BloodRequestCubit({required this.apiService})
      : super(const BloodRequestInitial());

  /// Fetch blood requests with optional filters
  Future<void> fetchBloodRequests({
    String? bloodType,
    String? wilaya,
    int page = 1,
  }) async {
    emit(const BloodRequestLoading());
    try {
      final requests = await apiService.getBloodRequests(
        bloodType: bloodType,
        wilaya: wilaya,
        page: page,
      );

      emit(BloodRequestsLoaded(
        requests: requests,
        hasMore: requests.length >= 20,
      ));
    } on ApiException catch (e) {
      emit(BloodRequestFailure(e.message));
    } catch (e) {
      emit(BloodRequestFailure('Failed to fetch blood requests: $e'));
    }
  }

  /// Create new blood request
  Future<void> createBloodRequest({
    required String patientName,
    required String bloodType,
    required String wilaya,
    required String hospital,
  }) async {
    emit(const BloodRequestLoading());
    try {
      final request = await apiService.createBloodRequest(
        patientName: patientName,
        bloodType: bloodType,
        wilaya: wilaya,
        hospital: hospital,
      );

      emit(BloodRequestCreated(request));

      // Refresh blood requests list
      await fetchBloodRequests();
    } on ApiException catch (e) {
      emit(BloodRequestFailure(e.message));
    } catch (e) {
      emit(BloodRequestFailure('Failed to create blood request: $e'));
    }
  }

  /// Get blood request details by ID
  Future<void> getBloodRequestDetail(int requestId) async {
    emit(const BloodRequestLoading());
    try {
      final request = await apiService.getBloodRequestById(requestId);
      emit(BloodRequestDetailLoaded(request));
    } on ApiException catch (e) {
      emit(BloodRequestFailure(e.message));
    } catch (e) {
      emit(BloodRequestFailure('Failed to fetch blood request: $e'));
    }
  }
}
