/// API configuration and constants
class ApiConstants {
  /// Base API URL.
  ///
  /// Override with:
  /// flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/
  static const String _rawBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.1.211:8000/api',
  );

  static String get baseUrl =>
      _rawBaseUrl.endsWith('/') ? _rawBaseUrl : '$_rawBaseUrl/';

  /// Timeouts
  static const int connectTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds

  /// Authentication endpoints
  static const String registerEndpoint = 'auth/register/';
  static const String loginEndpoint = 'auth/login/';
  static const String tokenRefreshEndpoint = 'auth/token/refresh/';
  static const String deviceTokenEndpoint = 'auth/device-token/';
  static const String donorProfileEndpoint = 'auth/donor-profile/';
  static const String resetPasswordEndpoint = 'auth/reset-password/';

  /// Donor endpoints
  static const String donorsEndpoint = 'donors/';
  static const String donorDetailEndpoint = 'donors/';

  /// Blood request endpoints
  static const String bloodRequestsEndpoint = 'blood-requests/';
  static const String bloodRequestDetailEndpoint = 'blood-requests/';

  /// Blood stock endpoints
  static const String bloodStockEndpoint = 'blood-stock/';

  /// Notification endpoints
  static const String notificationsEndpoint = 'notifications/';
  static const String notificationsUnreadCountEndpoint =
      'notifications/unread_count/';
  static const String notificationsMarkAllReadEndpoint =
      'notifications/mark_all_read/';

  /// Query parameters
  static const String pageParam = 'page';
  static const String bloodTypeParam = 'blood_type';
  static const String wilayaParam = 'wilaya';

  /// Pagination
  static const int pageSize = 20;
}

/// Storage keys for local preferences
class StorageKeys {
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String userName = 'user_name';
  static const String userPhone = 'user_phone';
  static const String userDateNaissance = 'user_date_naissance';
  static const String userWilaya = 'user_wilaya';
  static const String donorProfile = 'donor_profile';
  static const String donorBloodType = 'donor_blood_type';
  static const String deviceToken = 'device_token';
  static const String isLoggedIn = 'is_logged_in';
  static const String isDonor = 'is_donor';
}

/// Blood types
class BloodTypes {
  static const List<String> all = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];
}

/// Mauritanian Wilayas (Regions)
class MauritanieWilayas {
  static const List<String> all = [
    'Adrar',
    'Assaba',
    'Brakna',
    'Dakhlet Nouadhibou',
    'Gorgol',
    'Guidimaka',
    'Hodh Ech Chargui',
    'Hodh El Gharbi',
    'Inchiri',
    'Nouakchott-Nord',
    'Nouakchott-Ouest',
    'Nouakchott-Sud',
    'Tagant',
    'Tiris Zemmour',
    'Trarza',
  ];
}
