import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:donkey/core/services/native_alarm_service.dart';

class AlarmPermissionStatus {
  final bool isNotificationGranted;
  final bool isExactAlarmGranted;
  final bool isFullScreenIntentAllowed;
  final bool isOverlayGranted;
  final bool isUsageAccessGranted;

  const AlarmPermissionStatus({
    required this.isNotificationGranted,
    required this.isExactAlarmGranted,
    required this.isFullScreenIntentAllowed,
    required this.isOverlayGranted,
    required this.isUsageAccessGranted,
  });

  bool get isFullyConfigured =>
      isNotificationGranted &&
      isExactAlarmGranted &&
      isFullScreenIntentAllowed &&
      isOverlayGranted;
}

class AlarmPermissionService {
  static final AlarmPermissionService _instance = AlarmPermissionService._internal();
  factory AlarmPermissionService() => _instance;
  AlarmPermissionService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<AlarmPermissionStatus> checkAllPermissions() async {
    if (kIsWeb || !Platform.isAndroid) {
      return const AlarmPermissionStatus(
        isNotificationGranted: true,
        isExactAlarmGranted: true,
        isFullScreenIntentAllowed: true,
        isOverlayGranted: true,
        isUsageAccessGranted: true,
      );
    }

    bool notifGranted = false;
    bool exactAlarmGranted = true;
    bool fullScreenAllowed = true;
    bool overlayGranted = true;
    bool usageGranted = true;

    try {
      final androidPlugin = _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

      // 1. Check Notification Permission
      final notifStatus = await Permission.notification.status;
      notifGranted = notifStatus.isGranted;
      if (!notifGranted && androidPlugin != null) {
        final pluginNotifGranted = await androidPlugin.areNotificationsEnabled();
        notifGranted = pluginNotifGranted ?? false;
      }

      // 2. Check Exact Alarm Permission (Android 12+)
      final exactStatus = await Permission.scheduleExactAlarm.status;
      exactAlarmGranted = exactStatus.isGranted || exactStatus.isLimited;

      // 3. Full Screen Intent status
      fullScreenAllowed = true;

      // 4. Check Display Over Other Apps (Overlay)
      overlayGranted = await NativeAlarmService().hasOverlayPermission();

      // 5. Check Usage Access (Donkey Circle Live App Detection)
      usageGranted = await NativeAlarmService().hasUsageStatsPermission();
    } catch (e) {
      debugPrint("Check permissions error: $e");
    }

    debugPrint(
        "ALARM & OVERLAY PERMISSION CHECK: notif=$notifGranted, exactAlarm=$exactAlarmGranted, overlay=$overlayGranted, usage=$usageGranted");

    return AlarmPermissionStatus(
      isNotificationGranted: notifGranted,
      isExactAlarmGranted: exactAlarmGranted,
      isFullScreenIntentAllowed: fullScreenAllowed,
      isOverlayGranted: overlayGranted,
      isUsageAccessGranted: usageGranted,
    );
  }

  Future<bool> requestNotificationPermission() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    try {
      final androidPlugin = _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidPlugin?.requestNotificationsPermission();
      if (granted == true) return true;

      final status = await Permission.notification.request();
      return status.isGranted;
    } catch (e) {
      debugPrint("Request notification error: $e");
      return false;
    }
  }

  Future<bool> requestExactAlarmPermission() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    try {
      final androidPlugin = _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidPlugin?.requestExactAlarmsPermission();
      if (granted == true) return true;

      final status = await Permission.scheduleExactAlarm.request();
      return status.isGranted;
    } catch (e) {
      debugPrint("Request exact alarm error: $e");
      return false;
    }
  }

  Future<void> requestOverlayPermission() async {
    await NativeAlarmService().requestOverlayPermission();
  }

  Future<void> requestUsageStatsPermission() async {
    await NativeAlarmService().requestUsageStatsPermission();
  }

  Future<void> openAppNotificationSettings() async {
    try {
      await openAppSettings();
    } catch (e) {
      debugPrint("Open settings error: $e");
    }
  }

  Future<void> openExactAlarmSettings() async {
    try {
      await openAppSettings();
    } catch (e) {
      debugPrint("Open exact alarm settings error: $e");
    }
  }
}
