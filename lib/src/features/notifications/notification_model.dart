/// Notification Model
///
/// Data model for notifications received from FCM
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

/// Notification model
@freezed
class AppNotification with _$AppNotification {
  const factory AppNotification({
    required String id,
    required String title,
    required String message,
    required DateTime timestamp,
    required NotificationType type,
    String? referenceId, // Booking ID, Service ID, etc.
    String? imageUrl,
    @Default(false) bool isRead,
    Map<String, dynamic>? data,
  }) = _AppNotification;

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      _$AppNotificationFromJson(json);
}

/// Notification types
enum NotificationType {
  booking,
  payment,
  review,
  service,
  staff,
  system,
  promotion,
}

/// Extension for notification type
extension NotificationTypeExtension on NotificationType {
  String get displayName {
    switch (this) {
      case NotificationType.booking:
        return 'Booking';
      case NotificationType.payment:
        return 'Payment';
      case NotificationType.review:
        return 'Review';
      case NotificationType.service:
        return 'Service';
      case NotificationType.staff:
        return 'Staff';
      case NotificationType.system:
        return 'System';
      case NotificationType.promotion:
        return 'Promotion';
    }
  }

  String get iconName {
    switch (this) {
      case NotificationType.booking:
        return 'calendar_today';
      case NotificationType.payment:
        return 'monetization_on';
      case NotificationType.review:
        return 'star';
      case NotificationType.service:
        return 'check_circle';
      case NotificationType.staff:
        return 'person';
      case NotificationType.system:
        return 'info';
      case NotificationType.promotion:
        return 'campaign';
    }
  }
}
