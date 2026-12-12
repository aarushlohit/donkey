import 'dart:convert';
import 'dart:io';
import 'dart:ui' show DartPluginRegistrant;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:donkey/core/services/desktop_notification_service.dart';
import 'package:donkey/core/services/native_alarm_service.dart';
import 'package:donkey/core/services/notification_actions.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  debugPrint("NOTIFICATION ACTION (BACKGROUND): payload=${response.payload} action=${response.actionId}");
  await NotificationActionHandler.handle(response.payload, response.actionId);
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;
  Function(String taskId, String action)? _onActionCallback;

  /// Shows a high-priority full-screen message (urgent alert, popup, photo request).
  void Function(Map<String, dynamic> data)? onShowPopup;

  static const String alarmChannelId = "donkey_alarm_channel";
  static const String alarmChannelName = "Donkey Alarms & Reminders";
  static const String alarmChannelDesc = "High priority alarms and full-screen companion reminders";

  static const String normalChannelId = "donkey_normal_channel";
  static const String normalChannelName = "Donkey System Notifications";
  static const String normalChannelDesc = "General donkey companion updates and reminders";

  Future<void> initialize({Function(String taskId, String action)? onActionSelected}) async {
    if (_isInitialized) return;
    _onActionCallback = onActionSelected;

    try {
      tz.initializeTimeZones();
      try {
        final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(currentTimeZone));
        debugPrint("Local TimeZone initialized cleanly: $currentTimeZone");
      } catch (tzError) {
        debugPrint("FlutterTimezone init error: $tzError, fallback to system local offset");
      }
    } catch (e) {
      debugPrint("Timezone initialization error: $e");
    }

    const androidSettings = AndroidInitializationSettings("@mipmap/ic_launcher");
    const linuxSettings = LinuxInitializationSettings(defaultActionName: "Open DONKEY");
    const initSettings = InitializationSettings(
      android: androidSettings,
      linux: linuxSettings,
    );

    try {
      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          final payload = response.payload;
          final actionId = response.actionId;
          debugPrint("NOTIFICATION RESPONSE (FOREGROUND): payload=$payload action=$actionId");
          final data = NotificationActionHandler.decode(payload);

          if (NotificationActionHandler.isCompleteAction(actionId) ||
              NotificationActionHandler.isSnoozeAction(actionId)) {
            NotificationActionHandler.handle(payload, actionId);
            return;
          }

          final kind = data?['kind'] as String?;
          if (data != null && kind != null && kind != NotificationKind.reminder) {
            // Alert / popup / photo request: open the full-screen message.
            onShowPopup?.call(data);
            return;
          }
          if (payload != null && payload != 'instant_reminder' && _onActionCallback != null) {
            _onActionCallback!(data?['refId'] as String? ?? payload, actionId ?? "open");
          }
        },
        onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
      );

      // Create Android High Priority Alarm Channel
      if (!kIsWeb && Platform.isAndroid) {
        final androidPlugin = _localNotifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

        await androidPlugin?.createNotificationChannel(
          AndroidNotificationChannel(
            alarmChannelId,
            alarmChannelName,
            description: alarmChannelDesc,
            importance: Importance.max,
            playSound: true,
            enableVibration: true,
            vibrationPattern: Int64List.fromList([0, 1000, 500, 1000, 500, 1000]),
          ),
        );

        await androidPlugin?.createNotificationChannel(
          const AndroidNotificationChannel(
            normalChannelId,
            normalChannelName,
            description: normalChannelDesc,
            importance: Importance.defaultImportance,
            playSound: true,
          ),
        );

        await androidPlugin?.requestNotificationsPermission();
      }

      _isInitialized = true;
      debugPrint("NotificationService initialized cleanly with alarm channels.");
    } catch (e) {
      debugPrint("Notification initialization error: $e");
    }
  }

  DateTime calculateNextOccurrence(TaskModel task, DateTime fromDate) {
    if (task.status == TaskStatus.snoozed && task.snoozedUntil != null) {
      return task.snoozedUntil!;
    }

    DateTime scheduledDateTime = DateTime(
      task.date.year,
      task.date.month,
      task.date.day,
      task.scheduledTime.hour,
      task.scheduledTime.minute,
    ).subtract(Duration(minutes: task.reminderMinutesBefore));

    if (scheduledDateTime.isBefore(fromDate)) {
      if (task.scheduleType == ScheduleType.daily) {
        while (scheduledDateTime.isBefore(fromDate)) {
          scheduledDateTime = scheduledDateTime.add(const Duration(days: 1));
        }
      } else if (task.scheduleType == ScheduleType.weekly) {
        while (scheduledDateTime.isBefore(fromDate)) {
          scheduledDateTime = scheduledDateTime.add(const Duration(days: 7));
        }
      } else if (task.repeatRule.toLowerCase().contains("weekday")) {
        while (scheduledDateTime.isBefore(fromDate) ||
            scheduledDateTime.weekday == DateTime.saturday ||
            scheduledDateTime.weekday == DateTime.sunday) {
          scheduledDateTime = scheduledDateTime.add(const Duration(days: 1));
        }
      } else if (task.repeatRule.toLowerCase().contains("monthly")) {
        while (scheduledDateTime.isBefore(fromDate)) {
          scheduledDateTime = DateTime(
            scheduledDateTime.year,
            scheduledDateTime.month + 1,
            scheduledDateTime.day,
            scheduledDateTime.hour,
            scheduledDateTime.minute,
          );
        }
      }
    }
    return scheduledDateTime;
  }

  Future<void> scheduleTaskReminder(TaskModel task) async {
    final mascot = MascotRegistry.getMascotById(task.mascotId);
    final title = "${mascot.emoji} ${task.title}";
    final body = task.resolvedMessage;

    final now = DateTime.now();
    final scheduledDateTime = calculateNextOccurrence(task, now);

    // If single task time is strictly in the past, do not schedule past alarm
    if (task.scheduleType == ScheduleType.once && scheduledDateTime.isBefore(now)) {
      debugPrint("SKIPPING PAST ONCE ALARM: id=${task.id}, scheduledAt=$scheduledDateTime");
      return;
    }

    debugPrint("REMINDER CREATED / SCHEDULED: id=${task.id}, title=${task.title}, scheduledAt=$scheduledDateTime");

    try {
      final androidDetails = AndroidNotificationDetails(
        alarmChannelId,
        alarmChannelName,
        channelDescription: alarmChannelDesc,
        importance: Importance.max,
        priority: Priority.high,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.alarm,
        ongoing: true,
        autoCancel: false,
        vibrationPattern: Int64List.fromList([0, 1000, 500, 1000, 500, 1000]),
        actions: const <AndroidNotificationAction>[
          AndroidNotificationAction("done", "MARK COMPLETE ✅", showsUserInterface: true),
          AndroidNotificationAction("snooze_5", "SNOOZE 5M ⏳", showsUserInterface: true),
          AndroidNotificationAction("snooze_10", "SNOOZE 10M ⏳", showsUserInterface: true),
        ],
      );

      final linuxDetails = LinuxNotificationDetails(
        actions: [
          const LinuxNotificationAction(key: "done", label: "Mark Done"),
          const LinuxNotificationAction(key: "snooze_10", label: "Snooze 10m"),
        ],
      );

      final notifDetails = NotificationDetails(
        android: androidDetails,
        linux: linuxDetails,
      );

      final notifId = task.id.hashCode.abs() % 100000;
      final tzDateTime = tz.TZDateTime.from(scheduledDateTime, tz.local);

      try {
        await _localNotifications.zonedSchedule(
          notifId,
          title,
          body,
          tzDateTime,
          notifDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: task.id,
        );
        debugPrint("EXACT ALARM SCHEDULED: timestamp=$tzDateTime, notifId=$notifId");
      } catch (exactErr) {
        debugPrint("Exact alarm scheduling fallback: $exactErr");
        await _localNotifications.zonedSchedule(
          notifId,
          title,
          body,
          tzDateTime,
          notifDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: task.id,
        );
        debugPrint("INEXACT ALARM SCHEDULED (FALLBACK): timestamp=$tzDateTime, notifId=$notifId");
      }
      // Also schedule via native Android AlarmManager for direct app overlapping
      await NativeAlarmService().scheduleExactAlarm(
        taskId: task.id,
        triggerAt: scheduledDateTime,
        title: task.title,
        message: task.resolvedMessage,
      );
    } catch (e) {
      debugPrint("Schedule notification error: $e");
    }
  }

  Future<void> testAlarmIn10Seconds() async {
    final now = DateTime.now().add(const Duration(seconds: 10));
    const testTaskId = "test_alarm_10s";

    final testTask = TaskModel(
      id: testTaskId,
      title: "NPTEL Assignment / Test Reminder",
      cuteMessage: "Hey... you promised you'd do this! 👀💙",
      date: now,
      time: "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}",
      scheduleType: ScheduleType.once,
      repeatRule: "Once",
      reminderMinutesBefore: 0,
    );

    await scheduleTaskReminder(testTask);
    debugPrint("TEST ALARM SCHEDULED FOR 10 SECONDS FROM NOW ($now)");
  }

  Future<void> showInstantReminder({
    required String title,
    required String body,
    String? taskId,
    String mascotId = "donkey",
    String kind = NotificationKind.reminder,
    Map<String, dynamic>? data,
  }) async {
    final mascot = MascotRegistry.getMascotById(mascotId);
    final formattedTitle = "${mascot.emoji} $title";

    if (!kIsWeb && Platform.isLinux) {
      await DesktopNotificationService.showDesktopNotification(
        title: formattedTitle,
        body: body,
      );
    }

    try {
      final notifId = DateTime.now().millisecondsSinceEpoch % 100000;

      // Buttons depend on what the message is. Photo requests open the app so
      // the person can take the picture themselves.
      final List<AndroidNotificationAction> actions;
      if (kind == NotificationKind.photoRequest) {
        actions = const [
          AndroidNotificationAction("take_photo", "TAKE PHOTO 📷", showsUserInterface: true),
          AndroidNotificationAction("snooze_10", "LATER ⏳"),
        ];
      } else if (kind == NotificationKind.reminder || kind == NotificationKind.urgent || kind == NotificationKind.popup) {
        actions = const [
          AndroidNotificationAction("done", "MARK COMPLETE ✅"),
          AndroidNotificationAction("snooze_10", "SNOOZE 10M ⏳"),
        ];
      } else {
        actions = const [];
      }

      final androidDetails = AndroidNotificationDetails(
        alarmChannelId,
        alarmChannelName,
        channelDescription: alarmChannelDesc,
        importance: Importance.max,
        priority: Priority.high,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.alarm,
        actions: actions,
      );
      final notifDetails = NotificationDetails(
        android: androidDetails,
        linux: const LinuxNotificationDetails(),
      );

      final payload = jsonEncode({
        ...?data,
        'kind': kind,
        'notifId': notifId,
        'notifTitle': formattedTitle,
        'notifBody': body,
        'refId': ?taskId,
      });

      await _localNotifications.show(
        notifId,
        formattedTitle,
        body,
        notifDetails,
        payload: payload,
      );

      debugPrint("NOTIFICATION POSTED: timestamp=${DateTime.now()} kind=$kind");
    } catch (e) {
      debugPrint("Show instant notification error: $e");
    }
  }

  /// Payload of the notification that cold-started the app, if any.
  Future<NotificationResponse?> launchResponse() async {
    try {
      final details = await _localNotifications.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp ?? false) return details!.notificationResponse;
    } catch (_) {}
    return null;
  }

  Future<void> cancelById(int id) async {
    try {
      await _localNotifications.cancel(id);
    } catch (_) {}
  }

  Future<void> cancelTaskReminder(String taskId) async {
    final notifId = taskId.hashCode.abs() % 100000;
    try {
      await _localNotifications.cancel(notifId);
      await NativeAlarmService().cancelAlarm(taskId);
      debugPrint("ALARM CANCELLED: notifId=$notifId, taskId=$taskId");
    } catch (e) {
      debugPrint("Cancel notification error: $e");
    }
  }
}
