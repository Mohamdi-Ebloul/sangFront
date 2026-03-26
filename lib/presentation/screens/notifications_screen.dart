import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../presentation/cubits/notification_cubit.dart';

/// Notifications Screen
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize notifications
    context.read<NotificationCubit>().initializeNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () {
              context.read<NotificationCubit>().clearNotifications();
            },
          ),
        ],
      ),
      body: BlocBuilder<NotificationCubit, NotificationState>(
        builder: (context, state) {
          if (state is NotificationInitial) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (state is NotificationInitialized) {
            final notifications =
                context.read<NotificationCubit>().getNotifications();
            if (notifications.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.notifications_off,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    const Text('No notifications yet'),
                  ],
                ),
              );
            }
            return ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: const Icon(Icons.notifications),
                    title: Text(notification.title),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(notification.body),
                        const SizedBox(height: 4),
                        if (notification.bloodType != null)
                          Text(
                            'Blood Type: ${notification.bloodType}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        if (notification.wilaya != null)
                          Text(
                            'Wilaya: ${notification.wilaya}',
                            style: const TextStyle(fontSize: 12),
                          ),
                      ],
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            );
          } else if (state is NotificationReceived) {
            final notifications =
                context.read<NotificationCubit>().getNotifications();
            if (notifications.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.notifications_off,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    const Text('No notifications yet'),
                  ],
                ),
              );
            }
            return ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  color: index == 0 ? Colors.blue[50] : null,
                  child: ListTile(
                    leading: const Icon(Icons.notifications),
                    title: Text(notification.title),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(notification.body),
                        const SizedBox(height: 4),
                        if (notification.bloodType != null)
                          Text(
                            'Blood Type: ${notification.bloodType}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        if (notification.wilaya != null)
                          Text(
                            'Wilaya: ${notification.wilaya}',
                            style: const TextStyle(fontSize: 12),
                          ),
                      ],
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            );
          } else if (state is NotificationFailure) {
            return Center(
              child: Text('Error: ${state.message}'),
            );
          }
          return const Center(
            child: Text('Loading notifications...'),
          );
        },
      ),
    );
  }
}
