import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Model for notification data
class NotificationData {
  final String title;
  final String body;
  final String? bloodType;
  final String? wilaya;
  final String? requestId;
  final Map<String, dynamic> data;

  NotificationData({
    required this.title,
    required this.body,
    this.bloodType,
    this.wilaya,
    this.requestId,
    required this.data,
  });

  factory NotificationData.fromRemoteMessage(RemoteMessage message) {
    return NotificationData(
      title: message.notification?.title ?? '',
      body: message.notification?.body ?? '',
      bloodType: message.data['blood_type'],
      wilaya: message.data['wilaya'],
      requestId: message.data['request_id'],
      data: message.data,
    );
  }
}

typedef NotificationCallback = void Function(NotificationData);

/// Firebase Messaging Service for handling push notifications
class FirebaseMessagingService {
  static final FirebaseMessagingService _instance =
      FirebaseMessagingService._internal();

  factory FirebaseMessagingService() {
    return _instance;
  }

  FirebaseMessagingService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  bool _isInitialized = false;

  // Callbacks for different notification states
  NotificationCallback? _onMessageCallback;
  NotificationCallback? _onMessageOpenedAppCallback;

  /// Initialize Firebase Messaging
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    try {
      final settings = await _firebaseMessaging.getNotificationSettings();

      if (settings.authorizationStatus == AuthorizationStatus.notDetermined) {
        await _firebaseMessaging.requestPermission(
          alert: true,
          announcement: false,
          badge: true,
          carPlay: false,
          criticalAlert: false,
          provisional: false,
          sound: true,
        );
      }

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle background message (top-level function)
      FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);

      // Handle message opened from terminated state
      final initialMessage = await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        _handleMessageOpenedApp(initialMessage);
      }

      // Handle message opened from background
      FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

      _isInitialized = true;

      debugPrint('Firebase Messaging initialized successfully');
    } catch (e) {
      debugPrint('Error initializing Firebase Messaging: $e');
    }
  }

  /// Get FCM token
  Future<String?> getToken() async {
    try {
      final token = await _firebaseMessaging.getToken();
      return token;
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      return null;
    }
  }

  /// Set callback for foreground messages
  void setOnMessageCallback(NotificationCallback callback) {
    _onMessageCallback = callback;
  }

  /// Set callback for messages that opened the app
  void setOnMessageOpenedAppCallback(NotificationCallback callback) {
    _onMessageOpenedAppCallback = callback;
  }

  /// Handle foreground message
  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('Foreground message received:');
    debugPrint('Title: ${message.notification?.title}');
    debugPrint('Body: ${message.notification?.body}');
    debugPrint('Data: ${message.data}');

    final notification = NotificationData.fromRemoteMessage(message);
    _onMessageCallback?.call(notification);
  }

  /// Handle background message (top-level function)
  static Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    debugPrint('Background message received:');
    debugPrint('Title: ${message.notification?.title}');
    debugPrint('Body: ${message.notification?.body}');
    debugPrint('Data: ${message.data}');
    // You can perform background tasks here
  }

  /// Handle message opened app
  void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('Message opened app:');
    debugPrint('Title: ${message.notification?.title}');
    debugPrint('Body: ${message.notification?.body}');
    debugPrint('Data: ${message.data}');

    final notification = NotificationData.fromRemoteMessage(message);
    _onMessageOpenedAppCallback?.call(notification);
  }

  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      debugPrint('Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('Error subscribing to topic: $e');
    }
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      debugPrint('Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('Error unsubscribing from topic: $e');
    }
  }

  /// Subscribe to blood type notifications
  Future<void> subscribeToBloodType(String bloodType) async {
    await subscribeToTopic('blood_type_$bloodType');
  }

  /// Unsubscribe from blood type notifications
  Future<void> unsubscribeFromBloodType(String bloodType) async {
    await unsubscribeFromTopic('blood_type_$bloodType');
  }

  /// Subscribe to wilaya notifications
  Future<void> subscribeToWilaya(String wilaya) async {
    await subscribeToTopic('wilaya_${wilaya.toLowerCase().replaceAll(' ', '_')}');
  }

  /// Unsubscribe from wilaya notifications
  Future<void> unsubscribeFromWilaya(String wilaya) async {
    await unsubscribeFromTopic('wilaya_${wilaya.toLowerCase().replaceAll(' ', '_')}');
  }
}

/// Handler for background messages - must be top-level or static
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Handling background message: ${message.messageId}');
  debugPrint('Title: ${message.notification?.title}');
  debugPrint('Body: ${message.notification?.body}');
}
