import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/services/firebase_messaging_service.dart';

/// Events for NotificationCubit
abstract class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

class InitializeNotificationsEvent extends NotificationEvent {
  const InitializeNotificationsEvent();
}

class ReceiveNotificationEvent extends NotificationEvent {
  final NotificationData notification;

  const ReceiveNotificationEvent(this.notification);

  @override
  List<Object?> get props => [notification];
}

class ClearNotificationsEvent extends NotificationEvent {
  const ClearNotificationsEvent();
}

class SubscribeToBloodTypeEvent extends NotificationEvent {
  final String bloodType;

  const SubscribeToBloodTypeEvent(this.bloodType);

  @override
  List<Object?> get props => [bloodType];
}

class SubscribeToWilayaEvent extends NotificationEvent {
  final String wilaya;

  const SubscribeToWilayaEvent(this.wilaya);

  @override
  List<Object?> get props => [wilaya];
}

/// States for NotificationCubit
abstract class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {
  const NotificationInitial();
}

class NotificationInitialized extends NotificationState {
  final String fcmToken;

  const NotificationInitialized(this.fcmToken);

  @override
  List<Object?> get props => [fcmToken];
}

class NotificationReceived extends NotificationState {
  final NotificationData notification;
  final List<NotificationData> allNotifications;

  const NotificationReceived(
    this.notification, {
    this.allNotifications = const [],
  });

  @override
  List<Object?> get props => [notification, allNotifications];
}

class NotificationCleared extends NotificationState {
  const NotificationCleared();
}

class NotificationSubscribed extends NotificationState {
  final String topic;

  const NotificationSubscribed(this.topic);

  @override
  List<Object?> get props => [topic];
}

class NotificationFailure extends NotificationState {
  final String message;

  const NotificationFailure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Cubit for managing notifications
class NotificationCubit extends Cubit<NotificationState> {
  final FirebaseMessagingService firebaseMessagingService;
  final List<NotificationData> _notifications = [];

  NotificationCubit({required this.firebaseMessagingService})
      : super(const NotificationInitial());

  /// Initialize Firebase Messaging
  Future<void> initializeNotifications() async {
    try {
      await firebaseMessagingService.initialize();

      // Set callbacks
      firebaseMessagingService.setOnMessageCallback(_onMessage);
      firebaseMessagingService.setOnMessageOpenedAppCallback(_onMessageOpenedApp);

      // Get FCM token
      final token = await firebaseMessagingService.getToken();

      if (token != null) {
        emit(NotificationInitialized(token));
      } else {
        emit(const NotificationFailure('Failed to get FCM token'));
      }
    } catch (e) {
      emit(NotificationFailure('Failed to initialize notifications: $e'));
    }
  }

  /// Handle foreground notification
  void _onMessage(NotificationData notification) {
    _notifications.insert(0, notification);
    emit(NotificationReceived(
      notification,
      allNotifications: List.from(_notifications),
    ));
  }

  /// Handle notification opened app
  void _onMessageOpenedApp(NotificationData notification) {
    _notifications.insert(0, notification);
    emit(NotificationReceived(
      notification,
      allNotifications: List.from(_notifications),
    ));
  }

  /// Get all notifications
  List<NotificationData> getNotifications() => List.from(_notifications);

  /// Clear all notifications
  void clearNotifications() {
    _notifications.clear();
    emit(const NotificationCleared());
  }

  /// Subscribe to blood type notifications
  Future<void> subscribeToBloodType(String bloodType) async {
    try {
      await firebaseMessagingService.subscribeToBloodType(bloodType);
      emit(NotificationSubscribed('blood_type_$bloodType'));
    } catch (e) {
      emit(NotificationFailure('Failed to subscribe: $e'));
    }
  }

  /// Subscribe to wilaya notifications
  Future<void> subscribeToWilaya(String wilaya) async {
    try {
      await firebaseMessagingService.subscribeToWilaya(wilaya);
      emit(NotificationSubscribed('wilaya_$wilaya'));
    } catch (e) {
      emit(NotificationFailure('Failed to subscribe: $e'));
    }
  }

  /// Unsubscribe from blood type notifications
  Future<void> unsubscribeFromBloodType(String bloodType) async {
    try {
      await firebaseMessagingService.unsubscribeFromBloodType(bloodType);
    } catch (e) {
      emit(NotificationFailure('Failed to unsubscribe: $e'));
    }
  }

  /// Unsubscribe from wilaya notifications
  Future<void> unsubscribeFromWilaya(String wilaya) async {
    try {
      await firebaseMessagingService.unsubscribeFromWilaya(wilaya);
    } catch (e) {
      emit(NotificationFailure('Failed to unsubscribe: $e'));
    }
  }
}
