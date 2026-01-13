/// Notification Service
///
/// Manages FCM notifications and local notification state
library;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'notification_model.dart';
import '../../services/fcm_service.dart';

/// Notification service provider
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

/// Notification state notifier
class NotificationsNotifier extends StateNotifier<List<AppNotification>> {
  NotificationsNotifier() : super([]) {
    _initializeFCM();
  }

  /// Initialize FCM and listen for messages
  void _initializeFCM() async {
    print('🔔 [NOTIFICATIONS] Initializing FCM listeners...');

    // Initialize FCM service
    await FcmService().initialize();

    // Listen for foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('🔔 [NOTIFICATIONS] Foreground message received:');
      print('📬 Title: ${message.notification?.title}');
      print('📬 Body: ${message.notification?.body}');
      print('📬 Data: ${message.data}');

      _handleNotification(message);
    });

    // Handle notification taps when app is in background/terminated
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('🔔 [NOTIFICATIONS] Notification tapped (background):');
      print('📬 Data: ${message.data}');

      _handleNotificationTap(message);
    });

    // Check if app was opened from a notification (terminated state)
    FirebaseMessaging.instance
        .getInitialMessage()
        .then((RemoteMessage? message) {
      if (message != null) {
        print('🔔 [NOTIFICATIONS] App opened from notification (terminated):');
        print('📬 Data: ${message.data}');
        _handleNotificationTap(message);
      }
    });

    print('✅ [NOTIFICATIONS] FCM listeners initialized');
  }

  /// Handle incoming notification
  void _handleNotification(RemoteMessage message) {
    try {
      final data = message.data;
      final typeString = (data['type'] as String?)?.toLowerCase() ?? '';

      // Filter: Only show status change notifications (not BOOKING_CREATED)
      // Show only: BOOKING_CONFIRMED, BOOKING_COMPLETED, PAYMENT_*, etc.
      final shouldShow = typeString.contains('confirmed') ||
          typeString.contains('completed') ||
          typeString.contains('cancelled') ||
          typeString.contains('payment') ||
          typeString.contains('review') ||
          typeString.contains('staff') ||
          typeString.contains('promotion');

      if (!shouldShow) {
        print('⏩ [NOTIFICATIONS] Skipping notification type: ${data['type']}');
        print(
            '💡 [NOTIFICATIONS] Only showing status changes (confirmed/completed)');
        return;
      }

      final notification = _createNotificationFromMessage(message);
      if (notification != null) {
        // Add to beginning of list
        state = [notification, ...state];
        print('✅ [NOTIFICATIONS] Added notification: ${notification.title}');
      }
    } catch (e) {
      print('❌ [NOTIFICATIONS] Error handling notification: $e');
    }
  }

  /// Handle notification tap
  void _handleNotificationTap(RemoteMessage message) {
    // This will be handled by the navigation logic in the UI
    print('👆 [NOTIFICATIONS] Notification tapped, data: ${message.data}');
  }

  /// Create AppNotification from FCM message
  AppNotification? _createNotificationFromMessage(RemoteMessage message) {
    try {
      final data = message.data;
      final notification = message.notification;

      if (notification == null) return null;

      // Parse notification type
      NotificationType type = NotificationType.system;
      if (data.containsKey('type')) {
        try {
          // Backend sends types like "BOOKING_CREATED", "PAYMENT_COMPLETED", etc.
          // Convert to lowercase enum name
          String typeString = (data['type'] as String).toLowerCase();

          // Map backend types to enum
          if (typeString.contains('booking')) {
            type = NotificationType.booking;
          } else if (typeString.contains('payment')) {
            type = NotificationType.payment;
          } else if (typeString.contains('review')) {
            type = NotificationType.review;
          } else if (typeString.contains('service')) {
            type = NotificationType.service;
          } else if (typeString.contains('staff')) {
            type = NotificationType.staff;
          } else if (typeString.contains('promotion')) {
            type = NotificationType.promotion;
          } else {
            type = NotificationType.system;
          }

          print(
              '✅ [NOTIFICATIONS] Mapped type "${data['type']}" to ${type.name}');
        } catch (e) {
          print(
              '⚠️ [NOTIFICATIONS] Unknown notification type: ${data['type']}');
        }
      }

      final newNotification = AppNotification(
        id: message.messageId ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: notification.title ?? 'Notification',
        message: notification.body ?? '',
        timestamp: DateTime.now(),
        type: type,
        referenceId:
            data['bookingId'] as String? ?? data['referenceId'] as String?,
        imageUrl:
            notification.android?.imageUrl ?? notification.apple?.imageUrl,
        isRead: false,
        data: data,
      );

      print('✅ [NOTIFICATIONS] Created notification: ${newNotification.title}');
      print(
          '📋 [NOTIFICATIONS] Type: ${newNotification.type.name}, ID: ${newNotification.id}');

      return newNotification;
    } catch (e) {
      print('❌ [NOTIFICATIONS] Error creating notification: $e');
      return null;
    }
  }

  /// Mark notification as read
  void markAsRead(String notificationId) {
    state = state.map((notification) {
      if (notification.id == notificationId) {
        return notification.copyWith(isRead: true);
      }
      return notification;
    }).toList();
  }

  /// Mark all notifications as read
  void markAllAsRead() {
    state = state.map((notification) {
      return notification.copyWith(isRead: true);
    }).toList();
  }

  /// Remove notification
  void removeNotification(String notificationId) {
    state = state
        .where((notification) => notification.id != notificationId)
        .toList();
  }

  /// Clear all notifications
  void clearAll() {
    state = [];
  }

  /// Get unread count
  int get unreadCount => state.where((n) => !n.isRead).length;
}

/// Notifications state provider
final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<AppNotification>>((ref) {
  return NotificationsNotifier();
});

/// Unread notifications count provider
final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider);
  return notifications.where((n) => !n.isRead).length;
});

/// Notification service class
class NotificationService {
  /// Get notification navigation route based on type and data
  String? getNavigationRoute(AppNotification notification) {
    print('🧭 [NAVIGATION] Getting route for: ${notification.type.name}');
    print('🆔 [NAVIGATION] Reference ID: ${notification.referenceId}');

    switch (notification.type) {
      case NotificationType.booking:
        // Navigate to specific booking detail if ID available
        if (notification.referenceId != null) {
          print(
              '📍 [NAVIGATION] Navigating to booking detail: ${notification.referenceId}');
          return '/bookings/detail/${notification.referenceId}';
        }
        return '/bookings';

      case NotificationType.payment:
        print('📍 [NAVIGATION] Navigating to earnings screen');
        return '/earnings';

      case NotificationType.service:
        print('📍 [NAVIGATION] Navigating to services screen');
        if (notification.referenceId != null) {
          return '/services';
        }
        return '/services';

      case NotificationType.staff:
        return '/staff';

      case NotificationType.review:
        return '/bookings'; // Navigate to bookings to see reviews

      case NotificationType.promotion:
      case NotificationType.system:
        return null; // No specific route

      default:
        return null;
    }
  }
}
