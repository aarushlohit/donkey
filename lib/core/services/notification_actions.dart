import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:donkey/firebase_options.dart';

/// Kinds of incoming circle notifications that carry actions.
class NotificationKind {
  static const reminder = 'reminder';
  static const urgent = 'urgent';
  static const popup = 'popup';
  static const photoRequest = 'photo_request';
  static const voice = 'voice';
  static const photo = 'photo';
  static const sos = 'sos';
}

const String kPrefUserId = 'current_user_id';
const String kPrefUserName = 'current_user_name';

class NotificationActionHandlerPayload {
  static String encode(Map<String, dynamic> data) => jsonEncode(data);
}

/// Runs the "Mark complete" / "Snooze" notification buttons.
///
/// It must work from the background isolate (no providers, no UI), so it talks
/// to Firestore directly and reads the signed-in user from SharedPreferences.
class NotificationActionHandler {
  static Map<String, dynamic>? decode(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    // Legacy payload: a bare task id.
    if (payload == 'instant_reminder') return null;
    return {'kind': NotificationKind.reminder, 'refId': payload};
  }

  static Future<void> _ensureFirebase() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    }
  }

  static int? _snoozeMinutes(String? actionId) {
    switch (actionId) {
      case 'snooze_5':
        return 5;
      case 'snooze':
      case 'snooze_10':
        return 10;
    }
    return null;
  }

  static bool isCompleteAction(String? a) => a == 'done' || a == 'complete' || a == 'dismiss';
  static bool isSnoozeAction(String? a) => _snoozeMinutes(a) != null;

  static Future<void> handle(String? payload, String? actionId) async {
    final data = decode(payload);
    if (data == null) return;
    final complete = isCompleteAction(actionId);
    final snoozeMinutes = _snoozeMinutes(actionId);
    if (!complete && snoozeMinutes == null) return;

    try {
      await _ensureFirebase();
      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString(kPrefUserId) ?? '';
      final myName = prefs.getString(kPrefUserName) ?? 'Your friend';
      if (uid.isEmpty) return;

      final kind = data['kind'] as String? ?? NotificationKind.reminder;
      final refId = data['refId'] as String? ?? '';
      final senderId = data['senderId'] as String? ?? '';
      final title = data['title'] as String? ?? 'your reminder';
      final notifId = data['notifId'] as int?;

      final plugin = FlutterLocalNotificationsPlugin();
      if (notifId != null) await plugin.cancel(notifId);

      final db = FirebaseFirestore.instance;
      final nowIso = DateTime.now().toIso8601String();

      // 1. Update the reminder itself so every device sees the new state.
      if (kind == NotificationKind.reminder && refId.isNotEmpty) {
        final ref = db.collection('users').doc(uid).collection('reminders').doc(refId);
        final snap = await ref.get();
        if (snap.exists) {
          final current = snap.data() ?? {};
          if (complete) {
            await ref.update({'status': 'completed', 'completedAt': nowIso, 'updatedAt': nowIso});
          } else {
            await ref.update({
              'status': 'snoozed',
              'snoozedUntil': DateTime.now().add(Duration(minutes: snoozeMinutes!)).toIso8601String(),
              'snoozeCount': ((current['snoozeCount'] as int?) ?? 0) + 1,
              'updatedAt': nowIso,
            });
          }
        }
      } else if (snoozeMinutes != null) {
        // Alerts have no reminder doc: show the same alert again later.
        await _scheduleAgain(plugin, data, snoozeMinutes);
      }

      // 2. Tell the sender what happened.
      if (senderId.isNotEmpty && senderId != uid) {
        final String verb;
        final String emoji;
        final String type;
        if (complete) {
          verb = 'completed';
          emoji = '✅';
          type = 'REMINDER_COMPLETED';
        } else {
          verb = 'snoozed for $snoozeMinutes min';
          emoji = '⏳';
          type = 'REMINDER_SNOOZED';
        }
        final text = kind == NotificationKind.reminder
            ? '$emoji $myName $verb "$title"'
            : (complete ? '✅ $myName saw your message "$title"' : '⏳ $myName will look at "$title" in $snoozeMinutes min');
        await db.collection('users').doc(senderId).collection('notifications').add({
          'type': type,
          'title': kind == NotificationKind.reminder ? '$emoji Reminder $verb' : text,
          'body': text,
          'timestamp': nowIso,
          'isRead': false,
          'dataPayload': {'kind': 'ack', 'senderId': uid, 'senderName': myName},
        });
        await db.collection('users').doc(senderId).collection('circleActivities').add({
          'type': type,
          'senderId': uid,
          'senderName': myName,
          'message': text,
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
      debugPrint('NOTIFICATION ACTION OK: action=$actionId kind=$kind ref=$refId');
    } catch (e) {
      debugPrint('Notification action error: $e');
    }
  }

  static Future<void> _scheduleAgain(
    FlutterLocalNotificationsPlugin plugin,
    Map<String, dynamic> data,
    int minutes,
  ) async {
    try {
      tz.initializeTimeZones();
      final when = tz.TZDateTime.now(tz.UTC).add(Duration(minutes: minutes));
      final newId = DateTime.now().millisecondsSinceEpoch % 100000;
      final payload = jsonEncode({...data, 'notifId': newId});
      await plugin.zonedSchedule(
        newId,
        data['notifTitle'] as String? ?? '⏰ Reminder',
        data['notifBody'] as String? ?? data['title'] as String? ?? '',
        when,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'donkey_alarm_channel',
            'Donkey Alarms & Reminders',
            importance: Importance.max,
            priority: Priority.high,
            fullScreenIntent: true,
            category: AndroidNotificationCategory.alarm,
            actions: <AndroidNotificationAction>[
              AndroidNotificationAction('done', 'MARK COMPLETE ✅'),
              AndroidNotificationAction('snooze_10', 'SNOOZE 10M ⏳'),
            ],
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
    } catch (e) {
      debugPrint('Snooze reschedule error: $e');
    }
  }
}
