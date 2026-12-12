import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NativeAlarmService {
  static final NativeAlarmService _instance = NativeAlarmService._internal();
  factory NativeAlarmService() => _instance;
  NativeAlarmService._internal() {
    _channel.setMethodCallHandler(_handleNativeMethodCall);
  }

  static const MethodChannel _channel = MethodChannel('com.example.donkey/alarm_engine');
  final StreamController<String> _alarmTriggerController = StreamController<String>.broadcast();

  Stream<String> get onAlarmTriggered => _alarmTriggerController.stream;

  Future<void> _handleNativeMethodCall(MethodCall call) async {
    if (call.method == 'onAlarmTriggered') {
      final taskId = call.arguments['taskId'] as String?;
      if (taskId != null && taskId.isNotEmpty) {
        _alarmTriggerController.add(taskId);
      }
    }
  }

  /// Starts the foreground service that keeps the app alive in the background.
  Future<void> startKeepAlive() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('startKeepAlive');
      // Ask once to be exempt from battery optimisation so Android doesn't
      // kill the background service.
      final prefs = await SharedPreferences.getInstance();
      if (!(prefs.getBool('asked_battery_opt') ?? false)) {
        await prefs.setBool('asked_battery_opt', true);
        if (!await Permission.ignoreBatteryOptimizations.isGranted) {
          await Permission.ignoreBatteryOptimizations.request();
        }
      }
    } catch (e) {
      debugPrint("Start keep-alive error: $e");
    }
  }

  Future<void> stopKeepAlive() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('stopKeepAlive');
    } catch (e) {
      debugPrint("Stop keep-alive error: $e");
    }
  }

  Future<String?> getInitialAlarmPayload() async {
    if (kIsWeb || !Platform.isAndroid) return null;
    try {
      return await _channel.invokeMethod<String>('getInitialAlarmPayload');
    } catch (e) {
      debugPrint("Get initial alarm payload error: $e");
      return null;
    }
  }

  Future<void> scheduleExactAlarm({
    required String taskId,
    required DateTime triggerAt,
    required String title,
    required String message,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('scheduleExactAlarm', {
        'taskId': taskId,
        'triggerAtMillis': triggerAt.millisecondsSinceEpoch,
        'title': title,
        'message': message,
      });
      debugPrint("NATIVE EXACT ALARM SCHEDULED: taskId=$taskId at $triggerAt");
    } catch (e) {
      debugPrint("Native schedule alarm error: $e");
    }
  }

  Future<void> cancelAlarm(String taskId) async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('cancelAlarm', {'taskId': taskId});
      debugPrint("NATIVE ALARM CANCELLED: taskId=$taskId");
    } catch (e) {
      debugPrint("Native cancel alarm error: $e");
    }
  }

  Future<void> stopAlarmSound() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('stopAlarmSound');
      debugPrint("NATIVE ALARM SOUND STOPPED");
    } catch (e) {
      debugPrint("Native stop alarm sound error: $e");
    }
  }

  Future<bool> hasOverlayPermission() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    try {
      return await _channel.invokeMethod<bool>('hasOverlayPermission') ?? true;
    } catch (e) {
      debugPrint("Check overlay permission error: $e");
      return true;
    }
  }

  Future<void> requestOverlayPermission() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('requestOverlayPermission');
    } catch (e) {
      debugPrint("Request overlay permission error: $e");
    }
  }

  Future<bool> hasUsageStatsPermission() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    try {
      return await _channel.invokeMethod<bool>('hasUsageStatsPermission') ?? true;
    } catch (e) {
      debugPrint("Check usage stats permission error: $e");
      return true;
    }
  }

  Future<void> requestUsageStatsPermission() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('requestUsageStatsPermission');
    } catch (e) {
      debugPrint("Request usage stats permission error: $e");
    }
  }

  Future<String> getForegroundApp() async {
    if (kIsWeb || !Platform.isAndroid) return "Active on phone";
    try {
      final appName = await _channel.invokeMethod<String>('getForegroundApp');
      return appName ?? "Active on phone";
    } catch (e) {
      debugPrint("Get foreground app error: $e");
      return "Active on phone";
    }
  }
}
