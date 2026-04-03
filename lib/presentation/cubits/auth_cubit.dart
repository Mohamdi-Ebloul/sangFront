import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get_it/get_it.dart';
import '../../data/models/auth_response_model.dart';
import '../../data/models/user_model.dart';
import '../../data/services/api_service.dart';
import '../../utils/api_constants.dart' as app_constants;
import 'donor_cubit.dart';

/// Events for AuthCubit
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthRegisterEvent extends AuthEvent {
  final String name;
  final String phone;
  final String dateNaissance;
  final String wilaya;
  final String password;
  final String? bloodType;

  const AuthRegisterEvent({
    required this.name,
    required this.phone,
    required this.dateNaissance,
    required this.wilaya,
    required this.password,
    this.bloodType,
  });

  @override
  List<Object?> get props => [
        name,
        phone,
        dateNaissance,
        wilaya,
        password,
        bloodType,
      ];
}

class AuthLoginEvent extends AuthEvent {
  final String phone;
  final String password;

  const AuthLoginEvent({
    required this.phone,
    required this.password,
  });

  @override
  List<Object?> get props => [phone, password];
}

class AuthCheckStatusEvent extends AuthEvent {
  const AuthCheckStatusEvent();
}

class AuthLogoutEvent extends AuthEvent {
  const AuthLogoutEvent();
}

/// States for AuthCubit
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthSuccess extends AuthState {
  final UserModel user;
  final String accessToken;

  const AuthSuccess({
    required this.user,
    required this.accessToken,
  });

  @override
  List<Object?> get props => [user, accessToken];
}

class AuthFailure extends AuthState {
  final String message;

  const AuthFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Cubit for managing authentication
class AuthCubit extends Cubit<AuthState> {
  final ApiService apiService;
  final SharedPreferences prefs;

  AuthCubit({
    required this.apiService,
    required this.prefs,
  }) : super(const AuthInitial());

  /// Register new user
  Future<void> register({
    required String name,
    required String phone,
    required String dateNaissance,
    required String wilaya,
    required String password,
    String? bloodType,
  }) async {
    emit(const AuthLoading());
    try {
      final response = await apiService.register(
        name: name,
        phone: phone,
        dateNaissance: dateNaissance,
        wilaya: wilaya,
        password: password,
        bloodType: bloodType,
      );

      // Save tokens
      await _saveTokens(response);
      apiService.setAccessToken(response.accessToken);
      await _storeDonorFromResponse(response);

      emit(AuthSuccess(
        user: response.user,
        accessToken: response.accessToken,
      ));
    } on ApiException catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      emit(AuthFailure('An unexpected error occurred: $e'));
    }
  }

  /// Login user
  Future<void> login({
    required String phone,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final response = await apiService.login(
        phone: phone,
        password: password,
      );

      // Save tokens
      await _saveTokens(response);
      apiService.setAccessToken(response.accessToken);
      await _storeDonorFromResponse(response);

      emit(AuthSuccess(
        user: response.user,
        accessToken: response.accessToken,
      ));
    } on ApiException catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      emit(AuthFailure('An unexpected error occurred: $e'));
    }
  }

  /// Check if user is already logged in
  Future<void> checkAuthStatus() async {
    try {
      final isLoggedIn =
          prefs.getBool(app_constants.StorageKeys.isLoggedIn) ?? false;
      final accessToken =
          prefs.getString(app_constants.StorageKeys.accessToken);
      if (isLoggedIn && accessToken != null && accessToken.isNotEmpty) {
        final userId = prefs.getInt(app_constants.StorageKeys.userId);
        final userName =
            prefs.getString(app_constants.StorageKeys.userName) ?? '';
        final userPhone =
            prefs.getString(app_constants.StorageKeys.userPhone) ?? '';
        final userDateNaissance =
            prefs.getString(app_constants.StorageKeys.userDateNaissance);
        final userWilaya =
            prefs.getString(app_constants.StorageKeys.userWilaya) ?? '';

        apiService.setAccessToken(accessToken);
        await _refreshDonorProfileCache();

        final user = UserModel(
          id: userId ?? 0,
          name: userName,
          phone: userPhone,
          dateNaissance:
              (userDateNaissance != null && userDateNaissance.isNotEmpty)
                  ? userDateNaissance
                  : null,
          wilaya: userWilaya,
        );

        emit(AuthSuccess(
          user: user,
          accessToken: accessToken,
        ));
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (e) {
      emit(const AuthUnauthenticated());
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      apiService.clearTokens();
      await prefs.clear();
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(AuthFailure('Failed to logout: $e'));
    }
  }

  Future<void> updateProfile({
    String? name,
    String? phone,
    String? wilaya,
    String? bloodType,
    String? lastDonationDate,
    String? dateNaissance,
  }) async {
    final currentState = state;
    if (currentState is! AuthSuccess) {
      emit(const AuthFailure('No authenticated user found'));
      return;
    }

    if (name == null &&
        phone == null &&
        wilaya == null &&
        bloodType == null &&
        lastDonationDate == null &&
        dateNaissance == null) {
      emit(const AuthFailure('Aucune modification a enregistrer'));
      emit(currentState);
      return;
    }

    emit(const AuthLoading());

    try {
      final response = await apiService.updateDonorProfile(
        name: name,
        phone: phone,
        wilaya: wilaya,
        bloodType: bloodType,
        lastDonationDate: lastDonationDate,
        dateNaissance: dateNaissance,
      );

      final mergedResponse = AuthResponseModel(
        user: response.user,
        donor: response.donor,
        accessToken: response.accessToken.isNotEmpty
            ? response.accessToken
            : currentState.accessToken,
        refreshToken: response.refreshToken.isNotEmpty
            ? response.refreshToken
            : (prefs.getString(app_constants.StorageKeys.refreshToken) ?? ''),
      );

      await _saveTokens(mergedResponse);
      apiService.setAccessToken(mergedResponse.accessToken);
      await _storeDonorFromResponse(mergedResponse);

      emit(AuthSuccess(
        user: mergedResponse.user,
        accessToken: mergedResponse.accessToken,
      ));
    } catch (e) {
      emit(AuthFailure('Failed to update profile: $e'));
      emit(currentState);
    }
  }

  /// Save tokens to SharedPreferences
  Future<void> _saveTokens(AuthResponseModel response) async {
    await prefs.setString(
      app_constants.StorageKeys.accessToken,
      response.accessToken,
    );
    await prefs.setString(
      app_constants.StorageKeys.refreshToken,
      response.refreshToken,
    );
    await prefs.setInt(app_constants.StorageKeys.userId, response.user.id);
    await prefs.setString(
      app_constants.StorageKeys.userName,
      response.user.name,
    );
    await prefs.setString(
      app_constants.StorageKeys.userPhone,
      response.user.phone,
    );
    await prefs.setString(
      app_constants.StorageKeys.userDateNaissance,
      response.user.dateNaissance ?? '',
    );
    await prefs.setString(
      app_constants.StorageKeys.userWilaya,
      response.user.wilaya,
    );
    await prefs.setBool(app_constants.StorageKeys.isLoggedIn, true);
  }

  Future<void> _refreshDonorProfileCache() async {
    if (GetIt.I.isRegistered<DonorCubit>()) {
      await GetIt.I<DonorCubit>().refreshCurrentDonorProfile();
    }
  }

  Future<void> _storeDonorFromResponse(AuthResponseModel response) async {
    if (GetIt.I.isRegistered<DonorCubit>()) {
      await GetIt.I<DonorCubit>().setDonorProfileFromAuth(response.donor);
    }
  }
}
