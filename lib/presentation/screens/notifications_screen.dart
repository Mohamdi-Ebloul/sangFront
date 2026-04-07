import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../data/models/notification_model.dart';
import '../../localization/app_localizations.dart';
import '../../presentation/cubits/notification_cubit.dart';

// ---------------------------------------------------------------------------
// Helpers de type de notification
// ---------------------------------------------------------------------------

IconData _iconForType(String type) {
  switch (type) {
    case 'blood_request':
      return Icons.bloodtype_outlined;
    case 'blood_match':
      return Icons.favorite_outline;
    case 'donation_reminder':
      return Icons.calendar_today_outlined;
    default:
      return Icons.notifications_outlined;
  }
}

Color _colorForType(String type) {
  switch (type) {
    case 'blood_request':
      return const Color(0xFFD32F2F);
    case 'blood_match':
      return const Color(0xFFE91E63);
    case 'donation_reminder':
      return const Color(0xFFFF6F00);
    default:
      return const Color(0xFF546E7A);
  }
}

String _typeLabel(BuildContext context, String type) {
  final key = 'notif_type_$type';
  return context.tr(key);
}

String _relativeDate(BuildContext context, DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final d = DateTime(date.year, date.month, date.day);

  if (d == today) return context.tr('notif_today');
  if (d == yesterday) return context.tr('notif_yesterday');
  return DateFormat('dd/MM/yyyy').format(date);
}

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationCubit>().initializeNotifications();
  }

  List<NotificationModel> _notifications(NotificationState state) {
    if (state is NotificationsLoaded) return state.notifications;
    if (state is NotificationUpdated) return state.notifications;
    return [];
  }

  int _unreadCount(NotificationState state) {
    if (state is NotificationsLoaded) return state.unreadCount;
    if (state is NotificationUpdated) return state.unreadCount;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const kRed = Color(0xFFD32F2F);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: _buildAppBar(context, theme, kRed),
      body: BlocConsumer<NotificationCubit, NotificationState>(
        listener: (context, state) {
          if (state is NotificationFailure) {
            debugPrint('[NotificationsScreen] Erreur: ${state.message}');
          }
        },
        builder: (context, state) {
          // ── Loading ──
          if (state is NotificationInitial || state is NotificationLoading) {
            return const Center(
              child: CircularProgressIndicator(color: kRed),
            );
          }

          // ── Error ──
          if (state is NotificationFailure) {
            debugPrint('[NotificationsScreen] Affichage erreur: ${state.message}');
            return _buildError(context, state.message, kRed);
          }

          final notifications = _notifications(state);

          // ── Empty ──
          if (notifications.isEmpty) {
            return _buildEmpty(context);
          }

          // ── List ──
          return RefreshIndicator(
            color: kRed,
            onRefresh: () =>
                context.read<NotificationCubit>().refreshNotifications(),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              itemCount: notifications.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                return _NotificationCard(
                  notification: notifications[index],
                  onTap: () {
                    final n = notifications[index];
                    if (!n.isRead) {
                      context.read<NotificationCubit>().markAsRead(n.id);
                    }
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  AppBar _buildAppBar(
      BuildContext context, ThemeData theme, Color kRed) {
    return AppBar(
      backgroundColor: kRed,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      title: BlocBuilder<NotificationCubit, NotificationState>(
        builder: (context, state) {
          final count = _unreadCount(state);
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.tr('notif_title'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      color: Color(0xFFD32F2F),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
      actions: [
        BlocBuilder<NotificationCubit, NotificationState>(
          builder: (context, state) {
            final count = _unreadCount(state);
            if (count == 0) return const SizedBox.shrink();
            return TextButton.icon(
              onPressed: () =>
                  context.read<NotificationCubit>().markAllAsRead(),
              icon: const Icon(Icons.done_all, color: Colors.white, size: 18),
              label: Text(
                context.tr('notif_mark_all_read'),
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_none_outlined,
              size: 56,
              color: Colors.red.shade300,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            context.tr('notif_empty_title'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF37474F),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr('notif_empty_subtitle'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String message, Color kRed) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: kRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () =>
                  context.read<NotificationCubit>().initializeNotifications(),
              icon: const Icon(Icons.refresh),
              label: Text(context.tr('notif_error_retry')),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Carte de notification
// ---------------------------------------------------------------------------

class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final typeColor = _colorForType(notification.notificationType);
    final isUnread = !notification.isRead;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: isUnread ? Colors.red.shade50 : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border(
              left: BorderSide(
                color: typeColor,
                width: 4,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icône
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _iconForType(notification.notificationType),
                  color: typeColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              // Contenu
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isUnread
                                  ? FontWeight.bold
                                  : FontWeight.w600,
                              color: const Color(0xFF212121),
                            ),
                          ),
                        ),
                        if (isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFFD32F2F),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: typeColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _typeLabel(context, notification.notificationType),
                            style: TextStyle(
                              fontSize: 10,
                              color: typeColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Icon(Icons.access_time,
                                size: 11, color: Colors.grey.shade400),
                            const SizedBox(width: 3),
                            Text(
                              '${_relativeDate(context, notification.createdAt)} · ${DateFormat('HH:mm').format(notification.createdAt)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade400,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
