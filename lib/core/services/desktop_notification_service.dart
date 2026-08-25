import 'dart:io';
import 'package:flutter/foundation.dart';

class DesktopNotificationService {
  static Future<void> showDesktopNotification({
    required String title,
    required String body,
    String? iconPath,
    String? soundName,
  }) async {
    if (!kIsWeb && Platform.isLinux) {
      try {
        final args = <String>[title, body, "-a", "DONKEY", "-u", "normal"];
        if (iconPath != null && iconPath.isNotEmpty) {
          args.addAll(["-i", iconPath]);
        }
        await Process.run("notify-send", args);
      } catch (e) {
        debugPrint("Desktop notify-send fallback failed: $e");
      }
    }
  }
}
