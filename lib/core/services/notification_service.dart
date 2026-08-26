import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:donkey/core/services/desktop_notification_service.dart';
import 'package:donkey/core/constants/app_constants.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  Future<void> initialize({Function(String taskId, String action)? onActionSelected}) async {
    if (_isInitialized) return;

    try {
      tz.initializeTimeZones();
    } catch (_) {}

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
          final taskId = response.payload;
          final actionId = response.actionId;
          if (taskId != null && onActionSelected != null) {
            onActionSelected(taskId, actionId ?? "open");
          }
        },
      );

      // Create Android Notification Channel
      if (!kIsWeb && Platform.isAndroid) {
        final androidPlugin = _localNotifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.createNotificationChannel(
          const AndroidNotificationChannel(
            AppConstants.notificationChannelId,
            AppConstants.notificationChannelName,
            description: AppConstants.notificationChannelDesc,
            importance: Importance.max,
            playSound: true,
            enableVibration: true,
          ),
        );
        await androidPlugin?.requestNotificationsPermission();
      }

      _isInitialized = true;
      debugPrint("NotificationService initialized");
    } catch (e) {
      debugPrint("Notification initialization error: $e");
    }
  }

  Future<void> scheduleTaskReminder(TaskModel task) async {
    final mascot = MascotRegistry.getMascotById(task.mascotId);
    final title = "${mascot.emoji} ${task.title}";
    final body = task.resolvedMessage;

    final now = DateTime.now();
    var scheduledDateTime = DateTime(
      task.date.year,
      task.date.month,
      task.date.day,
      task.scheduledTime.hour,
      task.scheduledTime.minute,
    ).subtract(Duration(minutes: task.reminderMinutesBefore));

    if (scheduledDateTime.isBefore(now)) {
      if (task.scheduleType == ScheduleType.daily) {
        scheduledDateTime = scheduledDateTime.add(const Duration(days: 1));
      } else if (task.scheduleType == ScheduleType.weekly) {
        scheduledDateTime = scheduledDateTime.add(const Duration(days: 7));
      }
    }

    try {
      final androidDetails = AndroidNotificationDetails(
        AppConstants.notificationChannelId,
        AppConstants.notificationChannelName,
        channelDescription: AppConstants.notificationChannelDesc,
        importance: Importance.max,
        priority: Priority.high,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.alarm,
        actions: const <AndroidNotificationAction>[
          AndroidNotificationAction("done", "DONE ✅"),
          AndroidNotificationAction("snooze", "SNOOZE 10M ⏳"),
        ],
      );

      final linuxDetails = LinuxNotificationDetails(
        actions: [
          const LinuxNotificationAction(key: "done", label: "Mark Done"),
          const LinuxNotificationAction(key: "snooze", label: "Snooze 10m"),
        ],
      );

      final notifDetails = NotificationDetails(
        android: androidDetails,
        linux: linuxDetails,
      );

      final notifId = task.id.hashCode.abs() % 100000;

      await _localNotifications.zonedSchedule(
        notifId,
        title,
        body,
        tz.TZDateTime.from(scheduledDateTime, tz.local),
        notifDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: task.id,
        matchDateTimeComponents: task.scheduleType == ScheduleType.daily
            ? DateTimeComponents.time
            : task.scheduleType == ScheduleType.weekly
                ? DateTimeComponents.dayOfWeekAndTime
                : null,
      );
    } catch (e) {
      debugPrint("Schedule notification error: $e");
    }
  }

  Future<void> showInstantReminder({
    required String title,
    required String body,
    String? taskId,
    String mascotId = "donkey",
  }) async {
    final mascot = MascotRegistry.getMascotById(mascotId);
    final formattedTitle = "${mascot.emoji} $title";

    // Show desktop notification on Linux
    if (!kIsWeb && Platform.isLinux) {
      await DesktopNotificationService.showDesktopNotification(
        title: formattedTitle,
        body: body,
      );
    }

    try {
      final notifId = DateTime.now().millisecondsSinceEpoch % 100000;
      final androidDetails = AndroidNotificationDetails(
        AppConstants.notificationChannelId,
        AppConstants.notificationChannelName,
        channelDescription: AppConstants.notificationChannelDesc,
        importance: Importance.max,
        priority: Priority.high,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.alarm,
      );
      final notifDetails = NotificationDetails(
        android: androidDetails,
        linux: const LinuxNotificationDetails(),
      );

      await _localNotifications.show(
        notifId,
        formattedTitle,
        body,
        notifDetails,
        payload: taskId,
      );
    } catch (e) {
      debugPrint("Show instant notification error: $e");
    }
  }

  Future<void> cancelTaskReminder(String taskId) async {
    final notifId = taskId.hashCode.abs() % 100000;
    try {
      await _localNotifications.cancel(notifId);
    } catch (e) {
      debugPrint("Cancel notification error: $e");
    }
  }
}
