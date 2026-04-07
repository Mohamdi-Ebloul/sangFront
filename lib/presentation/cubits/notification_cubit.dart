import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/services/firebase_messaging_service.dart';
import '../../data/models/notification_model.dart';
import '../../data/services/api_service.dart';

// ---------------------------------------------------------------------------
// Events
// ---------------------------------------------------------------------------

abstract class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

class FetchNotificationsEvent extends NotificationEvent {
  const FetchNotificationsEvent();
}

class RefreshNotificationsEvent extends NotificationEvent {
  const RefreshNotificationsEvent();
}

class MarkAsReadEvent extends NotificationEvent {
  final int notificationId;
  const MarkAsReadEvent(this.notificationId);
  @override
  List<Object?> get props => [notificationId];
}

class MarkAllAsReadEvent extends NotificationEvent {
  const MarkAllAsReadEvent();
}

class ClearNotificationsEvent extends NotificationEvent {
  const ClearNotificationsEvent();
}

class InitializeNotificationsEvent extends NotificationEvent {
  const InitializeNotificationsEvent();
}

// ---------------------------------------------------------------------------
// States
// ---------------------------------------------------------------------------

abstract class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {
  const NotificationInitial();
}

class NotificationLoading extends NotificationState {
  const NotificationLoading();
}

class NotificationsLoaded extends NotificationState {
  final List<NotificationModel> notifications;
  final int unreadCount;

  const NotificationsLoaded({
    required this.notifications,
    required this.unreadCount,
  });

  @override
  List<Object?> get props => [notifications, unreadCount];
}

class NotificationUpdated extends NotificationState {
  final List<NotificationModel> notifications;
  final int unreadCount;

  const NotificationUpdated({
    required this.notifications,
    required this.unreadCount,
  });

  @override
  List<Object?> get props => [notifications, unreadCount];
}

class NotificationFailure extends NotificationState {
  final String message;
  const NotificationFailure(this.message);

  @override
  List<Object?> get props => [message];
}

// ---------------------------------------------------------------------------
// Cubit
// ---------------------------------------------------------------------------

class NotificationCubit extends Cubit<NotificationState> {
  final FirebaseMessagingService firebaseMessagingService;
  final ApiService apiService;

  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _isInitialized = false;

  NotificationCubit({
    required this.firebaseMessagingService,
    required this.apiService,
  }) : super(const NotificationInitial());

  // ── Initialize ──────────────────────────────────────────────────────────

  Future<void> initializeNotifications() async {
    if (_isInitialized) {
      await refreshNotifications();
      return;
    }

    emit(const NotificationLoading());
    debugPrint('[NotificationCubit] initializeNotifications: début');

    // 1. Firebase en arrière-plan (ne bloque pas le chargement)
    firebaseMessagingService.initialize().then((_) {
      firebaseMessagingService.setOnMessageCallback(_onFirebaseMessage);
      firebaseMessagingService.setOnMessageOpenedAppCallback(_onFirebaseMessage);
      debugPrint('[NotificationCubit] Firebase Messaging initialisé');
    }).catchError((e) {
      debugPrint('[NotificationCubit] Erreur Firebase init: $e');
    });

    try {
      // 2. Charger les notifications depuis le backend
      debugPrint('[NotificationCubit] Chargement des notifications API...');
      _notifications = await apiService.getNotifications();
      _unreadCount = _notifications.where((n) => !n.isRead).length;
      debugPrint('[NotificationCubit] ${_notifications.length} notifications chargées');

      _isInitialized = true;

      emit(NotificationsLoaded(
        notifications: List.unmodifiable(_notifications),
        unreadCount: _unreadCount,
      ));
    } catch (e) {
      debugPrint('[NotificationCubit] Erreur chargement: $e');
      emit(NotificationFailure('Échec du chargement des notifications: $e'));
    }
  }

  // ── Fetch ────────────────────────────────────────────────────────────────

  Future<void> fetchNotifications() async {
    emit(const NotificationLoading());

    try {
      _notifications = await apiService.getNotifications();
      _unreadCount = _notifications.where((n) => !n.isRead).length;

      emit(NotificationsLoaded(
        notifications: List.unmodifiable(_notifications),
        unreadCount: _unreadCount,
      ));
    } catch (e) {
      emit(NotificationFailure('Échec du chargement des notifications: $e'));
    }
  }

  // ── Refresh ──────────────────────────────────────────────────────────────

  Future<void> refreshNotifications() async {
    try {
      _notifications = await apiService.getNotifications();
      _unreadCount = _notifications.where((n) => !n.isRead).length;

      emit(NotificationUpdated(
        notifications: List.unmodifiable(_notifications),
        unreadCount: _unreadCount,
      ));
    } catch (e) {
      emit(NotificationFailure('Échec du rafraîchissement: $e'));
    }
  }

  // ── Mark as read ─────────────────────────────────────────────────────────

  Future<void> markAsRead(int notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index == -1) return;
    if (_notifications[index].isRead) return;

    try {
      // Appel backend
      await apiService.markNotificationAsRead(notificationId);
    } catch (_) {
      // On met quand même à jour localement en cas d'erreur réseau
    }

    // Mise à jour locale
    final notification = _notifications[index];
    _notifications[index] = NotificationModel(
      id: notification.id,
      title: notification.title,
      message: notification.message,
      notificationType: notification.notificationType,
      isRead: true,
      createdAt: notification.createdAt,
      relatedBloodRequestId: notification.relatedBloodRequestId,
    );

    if (_unreadCount > 0) {
      _unreadCount--;
    }

    emit(NotificationUpdated(
      notifications: List.unmodifiable(_notifications),
      unreadCount: _unreadCount,
    ));
  }

  // ── Mark all as read ─────────────────────────────────────────────────────

  Future<void> markAllAsRead() async {
    try {
      // Appel backend
      await apiService.markAllNotificationsAsRead();
    } catch (_) {
      // On met quand même à jour localement en cas d'erreur réseau
    }

    // Mise à jour locale
    _notifications = _notifications
        .map((n) => NotificationModel(
              id: n.id,
              title: n.title,
              message: n.message,
              notificationType: n.notificationType,
              isRead: true,
              createdAt: n.createdAt,
              relatedBloodRequestId: n.relatedBloodRequestId,
            ))
        .toList();
    _unreadCount = 0;

    emit(NotificationUpdated(
      notifications: List.unmodifiable(_notifications),
      unreadCount: _unreadCount,
    ));
  }

  // ── Clear ────────────────────────────────────────────────────────────────

  Future<void> clearNotifications() async {
    _notifications.clear();
    _unreadCount = 0;
    emit(const NotificationsLoaded(
      notifications: [],
      unreadCount: 0,
    ));
  }

  // ── Firebase message handler ─────────────────────────────────────────────

  void _onFirebaseMessage(NotificationData data) {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch,
      title: data.title,
      message: data.body,
      notificationType: data.data['type'] as String? ?? 'general',
      isRead: false,
      createdAt: DateTime.now(),
    );

    _notifications.insert(0, notification);
    _unreadCount++;

    emit(NotificationUpdated(
      notifications: List.unmodifiable(_notifications),
      unreadCount: _unreadCount,
    ));
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  List<NotificationModel> getNotifications() => List.from(_notifications);
}