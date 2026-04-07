import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_response_model.dart';
import '../models/blood_request_model.dart';
import '../models/blood_stock_model.dart';
import '../models/donor_model.dart';
import '../models/notification_model.dart';
import '../../utils/api_constants.dart';

/// Exception thrown when API request fails
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// API Service for handling all HTTP requests
class ApiService {
  late Dio _dio;
  final SharedPreferences _prefs;

  ApiService(this._prefs) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(
          milliseconds: ApiConstants.connectTimeout,
        ),
        receiveTimeout: const Duration(
          milliseconds: ApiConstants.receiveTimeout,
        ),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add pretty logger interceptor for debugging
    _dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
      ),
    );

    // Add authentication interceptor
    _dio.interceptors.add(_AuthInterceptor(_prefs, _dio));
  }

  /// Set access token for authenticated requests
  void setAccessToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// Remove authentication headers
  void clearTokens() {
    _dio.options.headers.remove('Authorization');
    _prefs.remove(StorageKeys.accessToken);
    _prefs.remove(StorageKeys.refreshToken);
  }

  // ==================== AUTH ENDPOINTS ====================

  /// Register a new user
  /// POST /api/auth/register/
  Future<AuthResponseModel> register({
    required String name,
    required String phone,
    required String wilaya,
    required String dateNaissance,
    required String password,
    String? bloodType,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.registerEndpoint,
        data: {
          'name': name,
          'phone': phone,
          'wilaya': wilaya,
          'date_naissance': dateNaissance,
          'password': password,
          if (bloodType != null) 'blood_type': bloodType,
        },
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        return AuthResponseModel.fromJson(response.data);
      } else {
        throw ApiException('Failed to register');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  /// Login user
  /// POST /api/auth/login/
  Future<AuthResponseModel> login({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.loginEndpoint,
        data: {
          'phone': phone,
          'password': password,
        },
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        return AuthResponseModel.fromJson(response.data);
      } else {
        throw ApiException('Failed to login');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  /// Update device token for push notifications
  /// PATCH /api/auth/device-token/
  Future<void> updateDeviceToken(String deviceToken) async {
    try {
      await _dio.patch(
        ApiConstants.deviceTokenEndpoint,
        data: {
          'device_token': deviceToken,
        },
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  /// Update authenticated donor profile
  /// PATCH /api/auth/donor-profile/
  Future<AuthResponseModel> updateDonorProfile({
    String? name,
    String? phone,
    String? wilaya,
    String? bloodType,
    String? lastDonationDate,
    String? dateNaissance,
  }) async {
    try {
      final data = <String, dynamic>{
        if (name != null) 'name': name,
        if (phone != null) 'phone': phone,
        if (wilaya != null) 'wilaya': wilaya,
        if (bloodType != null) 'blood_type': bloodType,
        if (lastDonationDate != null) 'last_donation_date': lastDonationDate,
        if (dateNaissance != null) 'date_naissance': dateNaissance,
      };

      if (data.isEmpty) {
        throw ApiException('No fields provided for profile update');
      }

      final response = await _dio.patch(
        ApiConstants.donorProfileEndpoint,
        data: data,
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        return AuthResponseModel.fromJson(response.data);
      }
      print('Failed to update profile: ${response.statusCode} - ${response.data}');

      throw ApiException('Failed to update profile');
    } on DioException catch (e) {
      print(
        'DioException during profile update: '
        'type=${e.type}, '
        'message=${e.message}, '
        'error=${e.error}, '
        'uri=${e.requestOptions.uri}, '
        'method=${e.requestOptions.method}, '
        'data=${e.requestOptions.data}, '
        'status=${e.response?.statusCode}, '
        'response=${e.response?.data}',
      );

      throw _handleDioException(e);
    } catch (e) {
      print('Exception during profile update: $e');
      throw ApiException('Unknown error occurred: $e');
    }
  }

  /// Get authenticated donor profile
  /// GET /api/auth/donor-profile/
  /// Reset password (after OTP verification)
  /// POST /api/auth/reset-password/
  Future<void> resetPassword({
    required String phone,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.resetPasswordEndpoint,
        data: {
          'phone': phone,
          'new_password': newPassword,
        },
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        return;
      }

      throw ApiException('Failed to reset password');
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  /// Get authenticated donor profile
  /// GET /api/auth/donor-profile/
  Future<DonorModel> getCurrentDonorProfile() async {
    try {
      final response = await _dio.get(ApiConstants.donorProfileEndpoint);

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        return DonorModel.fromJson(response.data);
      }

      throw ApiException('Failed to fetch donor profile');
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  // ==================== DONOR ENDPOINTS ====================

  /// Get list of donors with optional filters
  /// GET /api/donors/?blood_type=&wilaya=
  Future<List<DonorModel>> getDonors({
    String? bloodType,
    String? wilaya,
    int page = 1,
  }) async {
    try {
      final params = <String, dynamic>{
        if (bloodType != null) ApiConstants.bloodTypeParam: bloodType,
        if (wilaya != null) ApiConstants.wilayaParam: wilaya,
      };

      final response = await _dio.get(
        ApiConstants.donorsEndpoint,
        queryParameters: params,
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        final List<dynamic> data = response.data is List
            ? response.data
            : response.data['results'] ?? [];
        return data
            .map((json) => DonorModel.fromJson(json))
            .toList();
      } else {
        throw ApiException('Failed to fetch donors');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  /// Get donor by ID
  /// GET /api/donors/{id}/
  Future<DonorModel> getDonorById(int id) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.donorDetailEndpoint}$id/',
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        return DonorModel.fromJson(response.data);
      } else {
        throw ApiException('Failed to fetch donor');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  /// Create a donor profile for current user
  /// POST /api/donors/
  Future<DonorModel> createDonorProfile(String bloodType) async {
    try {
      final response = await _dio.post(
        ApiConstants.donorsEndpoint,
        data: {
          'blood_type': bloodType,
        },
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        return DonorModel.fromJson(response.data);
      } else {
        throw ApiException('Failed to create donor profile');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  // ==================== BLOOD REQUEST ENDPOINTS ====================

  /// Get list of blood requests with optional filters
  /// GET /api/blood-requests/?blood_type=&wilaya=
  Future<List<BloodRequestModel>> getBloodRequests({
    String? bloodType,
    String? wilaya,
    int page = 1,
  }) async {
    try {
      final params = <String, dynamic>{
        if (bloodType != null) ApiConstants.bloodTypeParam: bloodType,
        if (wilaya != null) ApiConstants.wilayaParam: wilaya,
      };

      final response = await _dio.get(
        ApiConstants.bloodRequestsEndpoint,
        queryParameters: params,
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        final List<dynamic> data = response.data is List
            ? response.data
            : response.data['results'] ?? [];
        return data
            .map((json) => BloodRequestModel.fromJson(json))
            .toList();
      } else {
        throw ApiException('Failed to fetch blood requests');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  /// Get blood request by ID
  /// GET /api/blood-requests/{id}/
  Future<BloodRequestModel> getBloodRequestById(int id) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.bloodRequestDetailEndpoint}$id/',
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        return BloodRequestModel.fromJson(response.data);
      } else {
        throw ApiException('Failed to fetch blood request');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  /// Create a new blood request
  /// POST /api/blood-requests/
  Future<BloodRequestModel> createBloodRequest({
    required String patientName,
    required String bloodType,
    required String wilaya,
    required String hospital,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.bloodRequestsEndpoint,
        data: {
          'patient_name': patientName,
          'blood_type': bloodType,
          'wilaya': wilaya,
          'hospital': hospital,
        },
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        return BloodRequestModel.fromJson(response.data);
      } else {
        throw ApiException('Failed to create blood request');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  // ==================== BLOOD STOCK ENDPOINTS ====================

  /// Get blood stock list
  /// GET /api/blood-stock/
  Future<List<BloodStockModel>> getBloodStock() async {
    try {
      final response = await _dio.get(ApiConstants.bloodStockEndpoint);

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        final List<dynamic> data = response.data is List
            ? response.data
            : response.data['results'] ?? [];
        return data
            .map((json) => BloodStockModel.fromJson(json))
            .toList();
      } else {
        throw ApiException('Failed to fetch blood stock');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  // ==================== NOTIFICATION ENDPOINTS ====================

  /// Get all notifications for the current user
  /// GET /api/notifications/
  Future<List<NotificationModel>> getNotifications() async {
    try {
      final response = await _dio.get(ApiConstants.notificationsEndpoint);

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        final List<dynamic> data = response.data is List
            ? response.data
            : response.data['results'] ?? [];
        return data
            .map((json) => NotificationModel.fromJson(json))
            .toList();
      } else {
        throw ApiException('Failed to fetch notifications');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  /// Get count of unread notifications
  /// GET /api/notifications/unread_count/
  Future<int> getUnreadCount() async {
    try {
      final response = await _dio.get(
        ApiConstants.notificationsUnreadCountEndpoint,
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        return response.data['unread_count'] as int? ?? 0;
      } else {
        throw ApiException('Failed to fetch unread count');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  /// Mark notification as read
  /// POST /api/notifications/{id}/mark_as_read/
  Future<NotificationModel> markNotificationAsRead(int notificationId) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.notificationsEndpoint}$notificationId/mark_as_read/',
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        return NotificationModel.fromJson(response.data);
      } else {
        throw ApiException('Failed to mark notification as read');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  /// Mark all notifications as read
  /// POST /api/notifications/mark_all_read/
  Future<void> markAllNotificationsAsRead() async {
    try {
      final response = await _dio.post(
        ApiConstants.notificationsMarkAllReadEndpoint,
      );

      if (response.statusCode! < 200 || response.statusCode! >= 300) {
        throw ApiException('Failed to mark all notifications as read');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw ApiException('Unknown error occurred: $e');
    }
  }

  // ==================== ERROR HANDLING ====================

  /// Handle DioException and convert to ApiException
  ApiException _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return ApiException('Connection timeout');
      case DioExceptionType.connectionError:
        return ApiException(
          'Connection error: ${e.error ?? e.message ?? 'Unable to reach server'}',
        );
      case DioExceptionType.sendTimeout:
        return ApiException('Send timeout');
      case DioExceptionType.receiveTimeout:
        return ApiException('Receive timeout');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final data = e.response?.data;
        final message = data is Map
            ? (data['detail'] ?? data['message'] ?? 'Bad response')
            : 'Bad response: $statusCode';
        return ApiException(message, statusCode: statusCode);
      case DioExceptionType.cancel:
        return ApiException('Request cancelled');
      case DioExceptionType.badCertificate:
        return ApiException('Bad certificate');
      default:
        return ApiException(
          'Network error: ${e.error ?? e.message ?? 'Unknown network error'}',
        );
    }
  }
}

/// Interceptor for handling authentication
class _AuthInterceptor extends Interceptor {
  final SharedPreferences _prefs;
  final Dio _dio;

  _AuthInterceptor(this._prefs, this._dio);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = _prefs.getString(StorageKeys.accessToken);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      final refreshToken = _prefs.getString(StorageKeys.refreshToken);
      if (refreshToken != null) {
        try {
          final response = await _dio.post(
            ApiConstants.tokenRefreshEndpoint,
            data: {'refresh': refreshToken},
            options: Options(
              headers: {
                'Authorization': null,
              },
            ),
          );

          if (response.statusCode == 200) {
            final newAccessToken = response.data['access'];
            await _prefs.setString(StorageKeys.accessToken, newAccessToken);

            // Retry original request
            final options = err.requestOptions;
            options.headers['Authorization'] = 'Bearer $newAccessToken';
            final retryResponse = await _dio.fetch<dynamic>(options);
            return handler.resolve(retryResponse);
          }
        } catch (e) {
          // If refresh fails, logout user
          _prefs.clear();
        }
      }
    }
    return handler.next(err);
  }
}

/// Storage keys for SharedPreferences
class StorageKeys {
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String userName = 'user_name';
  static const String userPhone = 'user_phone';
  static const String userWilaya = 'user_wilaya';
  static const String deviceToken = 'device_token';
  static const String isLoggedIn = 'is_logged_in';
  static const String isDonor = 'is_donor';
}
