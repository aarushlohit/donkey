import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  reminderTriggered,
  reminderSnoozed,
  reminderCompleted,
  reminderMissed,
  circleInvite,
  circleAccepted,
  circleCustomReminder,
  circleUrgentAlert,
  sosActive,
  sosResolved,
  safetyCheckin,
  securityWarning,
  voiceCheer,
  photoCheckin,
  general,
}

class NotificationItem {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isRead;
  final String? deepLinkDestination;
  final Map<String, dynamic>? dataPayload;

  const NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
    this.deepLinkDestination,
    this.dataPayload,
  });

  NotificationItem copyWith({
    String? id,
    NotificationType? type,
    String? title,
    String? body,
    DateTime? timestamp,
    bool? isRead,
    String? deepLinkDestination,
    Map<String, dynamic>? dataPayload,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      deepLinkDestination: deepLinkDestination ?? this.deepLinkDestination,
      dataPayload: dataPayload ?? this.dataPayload,
    );
  }

  factory NotificationItem.fromMap(Map<String, dynamic> map, {String? docId}) {
    NotificationType parseType(String? t) {
      switch (t) {
        case 'REMINDER_TRIGGERED':
        case 'reminder_triggered':
          return NotificationType.reminderTriggered;
        case 'REMINDER_SNOOZED':
        case 'reminder_snoozed':
          return NotificationType.reminderSnoozed;
        case 'REMINDER_COMPLETED':
        case 'reminder_completed':
          return NotificationType.reminderCompleted;
        case 'REMINDER_MISSED':
        case 'reminder_missed':
          return NotificationType.reminderMissed;
        case 'CIRCLE_INVITE':
        case 'circle_invite':
          return NotificationType.circleInvite;
        case 'CIRCLE_ACCEPTED':
        case 'circle_accepted':
          return NotificationType.circleAccepted;
        case 'CIRCLE_CUSTOM_REMINDER':
        case 'circle_custom_reminder':
          return NotificationType.circleCustomReminder;
        case 'CIRCLE_URGENT_ALERT':
        case 'circle_urgent_alert':
          return NotificationType.circleUrgentAlert;
        case 'SOS_ACTIVE':
        case 'sos_active':
          return NotificationType.sosActive;
        case 'SOS_RESOLVED':
        case 'sos_resolved':
          return NotificationType.sosResolved;
        case 'SAFETY_CHECKIN':
        case 'safety_checkin':
          return NotificationType.safetyCheckin;
        case 'SECURITY_WARNING':
        case 'security_warning':
          return NotificationType.securityWarning;
        case 'VOICE_CHEER':
        case 'voice_cheer':
          return NotificationType.voiceCheer;
        case 'PHOTO_CHECKIN':
        case 'photo_checkin':
          return NotificationType.photoCheckin;
        default:
          return NotificationType.general;
      }
    }

    DateTime parseTime(dynamic ts) {
      if (ts is Timestamp) return ts.toDate();
      if (ts is String) return DateTime.tryParse(ts) ?? DateTime.now();
      if (ts is int) return DateTime.fromMillisecondsSinceEpoch(ts);
      return DateTime.now();
    }

    return NotificationItem(
      id: docId ?? (map['id'] as String? ?? ''),
      type: parseType(map['type'] as String?),
      title: map['title'] as String? ?? 'Donkey Notification',
      body: map['body'] as String? ?? '',
      timestamp: parseTime(map['timestamp']),
      isRead: map['isRead'] as bool? ?? false,
      deepLinkDestination: map['deepLinkDestination'] as String?,
      dataPayload: map['dataPayload'] is Map ? Map<String, dynamic>.from(map['dataPayload']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    String typeToString(NotificationType t) {
      switch (t) {
        case NotificationType.reminderTriggered:
          return 'REMINDER_TRIGGERED';
        case NotificationType.reminderSnoozed:
          return 'REMINDER_SNOOZED';
        case NotificationType.reminderCompleted:
          return 'REMINDER_COMPLETED';
        case NotificationType.reminderMissed:
          return 'REMINDER_MISSED';
        case NotificationType.circleInvite:
          return 'CIRCLE_INVITE';
        case NotificationType.circleAccepted:
          return 'CIRCLE_ACCEPTED';
        case NotificationType.circleCustomReminder:
          return 'CIRCLE_CUSTOM_REMINDER';
        case NotificationType.circleUrgentAlert:
          return 'CIRCLE_URGENT_ALERT';
        case NotificationType.sosActive:
          return 'SOS_ACTIVE';
        case NotificationType.sosResolved:
          return 'SOS_RESOLVED';
        case NotificationType.safetyCheckin:
          return 'SAFETY_CHECKIN';
        case NotificationType.securityWarning:
          return 'SECURITY_WARNING';
        case NotificationType.voiceCheer:
          return 'VOICE_CHEER';
        case NotificationType.photoCheckin:
          return 'PHOTO_CHECKIN';
        case NotificationType.general:
          return 'GENERAL';
      }
    }

    return {
      'id': id,
      'type': typeToString(type),
      'title': title,
      'body': body,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'deepLinkDestination': deepLinkDestination,
      'dataPayload': dataPayload,
    };
  }

  String get iconEmoji {
    switch (type) {
      case NotificationType.sosActive:
        return '🚨';
      case NotificationType.sosResolved:
        return '✅';
      case NotificationType.circleInvite:
      case NotificationType.circleAccepted:
        return '💙';
      case NotificationType.circleCustomReminder:
        return '💌';
      case NotificationType.circleUrgentAlert:
        return '⚡';
      case NotificationType.safetyCheckin:
        return '🛡️';
      case NotificationType.voiceCheer:
        return '🎙️';
      case NotificationType.photoCheckin:
        return '📷';
      case NotificationType.reminderTriggered:
        return '⏰';
      case NotificationType.reminderSnoozed:
        return '⏳';
      case NotificationType.reminderCompleted:
        return '🎉';
      case NotificationType.reminderMissed:
        return '⚠️';
      case NotificationType.securityWarning:
        return '🔒';
      case NotificationType.general:
        return '🔔';
    }
  }
}
