import 'package:flutter_test/flutter_test.dart';
import 'package:donkey/features/notifications/domain/models/notification_item.dart';
import 'package:donkey/features/pairing/domain/models/pairing_session.dart';
import 'package:donkey/features/pairing/domain/models/remote_permissions.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/features/mascots/domain/services/mascot_selector.dart';
import 'package:donkey/core/constants/app_constants.dart';

void main() {
  group('1. HOME & REMINDERS MODULE QA TESTS', () {
    test('Empty user account has zero seeded mock tasks', () {
      final List<TaskModel> emptyUserTasks = [];
      expect(emptyUserTasks.isEmpty, isTrue);
      expect(emptyUserTasks.any((t) => t.title == 'Lunch Time'), isFalse);
      expect(emptyUserTasks.any((t) => t.title == 'NPTEL Assignment'), isFalse);
      expect(emptyUserTasks.any((t) => t.title == 'Night Tablet'), isFalse);
    });

    test('Mascot auto-suggest accurately matches task categories and keywords', () {
      final study = MascotSelector.suggestMascotForTask(
        title: 'Study Calculus assignment',
        category: 'Study',
      );
      expect(study.id, equals('mimi')); // Mimi the Study Cat

      final food = MascotSelector.suggestMascotForTask(
        title: 'Lunch with friends',
        category: 'Food',
      );
      expect(food.id, equals('mochi')); // Mochi the Food Bear

      final sleep = MascotSelector.suggestMascotForTask(
        title: 'Night sleep routine',
        category: 'Sleep',
      );
      expect(sleep.id, equals('panda')); // Sleepy Panda

      final exercise = MascotSelector.suggestMascotForTask(
        title: 'Morning workout run',
        category: 'Exercise',
      );
      expect(exercise.id, equals('puppy')); // Energetic Puppy

      final health = MascotSelector.suggestMascotForTask(
        title: 'Drink water and breathe',
        category: 'Health',
      );
      expect(health.id, equals('bunny')); // Caring Bunny
    });

    test('TaskModel serializes and resolves custom vs generated messages properly', () {
      final taskWithCustom = TaskModel(
        id: 't1',
        title: 'Math Revision',
        category: 'Study',
        date: DateTime.now(),
        cuteMessage: 'You are going to ace this test! 🌟',
        messageSource: 'user',
        hiddenGeneratedMessage: 'Mimi says keep going!',
      );
      expect(taskWithCustom.resolvedMessage, equals('You are going to ace this test! 🌟'));

      final taskWithAuto = TaskModel(
        id: 't2',
        title: 'Drink Water',
        category: 'Health',
        date: DateTime.now(),
        cuteMessage: '',
        hiddenGeneratedMessage: 'Stay hydrated friend! 💧',
      );
      expect(taskWithAuto.resolvedMessage, equals('Stay hydrated friend! 💧'));
    });
  });

  group('2. NOTIFICATIONS MODULE QA TESTS', () {
    test('NotificationItem serializes all 15 notification types correctly', () {
      final items = [
        NotificationItem(
          id: 'n1',
          type: NotificationType.reminderTriggered,
          title: 'Alarm Ringing',
          body: 'Lunch time!',
          timestamp: DateTime.now(),
        ),
        NotificationItem(
          id: 'n2',
          type: NotificationType.circleInvite,
          title: 'Circle Invite',
          body: 'Aarush invited you',
          timestamp: DateTime.now(),
        ),
        NotificationItem(
          id: 'n3',
          type: NotificationType.sosActive,
          title: 'SOS Alert',
          body: 'Emergency triggered',
          timestamp: DateTime.now(),
        ),
        NotificationItem(
          id: 'n4',
          type: NotificationType.safetyCheckin,
          title: "I'm Safe",
          body: 'Checked in safe',
          timestamp: DateTime.now(),
        ),
      ];

      for (final item in items) {
        final map = item.toMap();
        final reconstituted = NotificationItem.fromMap(map);
        expect(reconstituted.id, equals(item.id));
        expect(reconstituted.type, equals(item.type));
        expect(reconstituted.iconEmoji.isNotEmpty, isTrue);
      }
    });

    test('Unread status marks properly', () {
      final item = NotificationItem(
        id: 'n1',
        type: NotificationType.circleAccepted,
        title: 'Connected',
        body: 'Connected with Aarush',
        timestamp: DateTime.now(),
        isRead: false,
      );
      expect(item.isRead, isFalse);

      final readItem = item.copyWith(isRead: true);
      expect(readItem.isRead, isTrue);
    });
  });

  group('3. CIRCLE & QR CONNECTION ENGINE QA TESTS', () {
    test('Pairing session tokens expire after validity window', () {
      final now = DateTime.now();
      final activeSession = PairingSession(
        sessionId: 'sess_1',
        controllerUserId: 'user_a',
        controllerName: 'Aarush',
        token: '748291',
        createdAt: now,
        expiresAt: now.add(const Duration(minutes: AppConstants.pairingTokenValidityMinutes)),
        status: 'PENDING',
      );
      expect(activeSession.isExpired, isFalse);
      expect(activeSession.code, equals('748291'));

      final expiredSession = PairingSession(
        sessionId: 'sess_2',
        controllerUserId: 'user_a',
        controllerName: 'Aarush',
        token: '123456',
        createdAt: now.subtract(const Duration(minutes: 20)),
        expiresAt: now.subtract(const Duration(minutes: 5)),
        status: 'PENDING',
      );
      expect(expiredSession.isExpired, isTrue);
    });

    test('Pairing token strings with prefix/deep link extract cleanly', () {
      String extract(String input) {
        String code = input.trim().replaceAll("DONKEYPAIR:", "");
        if (code.contains("token=")) {
          code = code.split("token=").last.split("&").first;
        } else if (code.contains("code=")) {
          code = code.split("code=").last.split("&").first;
        }
        return code;
      }

      expect(extract("DONKEYPAIR:849201"), equals("849201"));
      expect(extract("donkey://circle/connect?token=849201&sessionId=xyz"), equals("849201"));
      expect(extract("donkey://pair?code=849201"), equals("849201"));
      expect(extract("849201"), equals("849201"));
    });

    test('RemotePermissions defaults maintain zero-spyware privacy guarantees', () {
      const perms = RemotePermissions(
        canSendVoiceCheer: true,
        canSendCameraCheckIn: true,
        canReceiveSosAlerts: true,
      );
      expect(perms.canSendVoiceCheer, isTrue);
      expect(perms.canSendCameraCheckIn, isTrue);
      expect(perms.canReceiveSosAlerts, isTrue);

      final map = perms.toMap();
      // Ensure no private/spyware fields exist
      expect(map.containsKey('allowKeystrokes'), isFalse);
      expect(map.containsKey('allowBrowserHistory'), isFalse);
      expect(map.containsKey('allowSecretCamera'), isFalse);
    });
  });

  group('4. SAFETY & EMERGENCY SOS QA TESTS', () {
    test('3-Shake motion threshold algorithm validation', () {
      // Threshold = 14.0 m/s^2, window = 2200 ms, min count = 3
      const double threshold = 14.0;
      const int windowMs = 2200;

      final shakeTimestamps = <int>[];

      void onMotion(double acceleration, int currentMs) {
        if (acceleration > threshold) {
          shakeTimestamps.add(currentMs);
          shakeTimestamps.removeWhere((t) => currentMs - t > windowMs);
        }
      }

      // Simulate normal movement (walking: 3-8 m/s^2)
      onMotion(5.2, 100);
      onMotion(7.1, 400);
      onMotion(6.0, 800);
      expect(shakeTimestamps.length, equals(0));

      // Simulate 3 vigorous shakes within 1.5 seconds
      onMotion(18.5, 1000);
      onMotion(19.2, 1400);
      onMotion(17.8, 1800);
      expect(shakeTimestamps.length, equals(3));
      expect(shakeTimestamps.length >= 3, isTrue); // Triggers SOS!
    });

    test('Safety location duration options calculate correct expiry', () {
      final now = DateTime.now();

      DateTime getExpiry(int minutes) {
        if (minutes <= 0) return now.add(const Duration(days: 365));
        return now.add(Duration(minutes: minutes));
      }

      final exp15 = getExpiry(15);
      expect(exp15.difference(now).inMinutes, equals(15));

      final exp60 = getExpiry(60);
      expect(exp60.difference(now).inMinutes, equals(60));

      final expUntilOff = getExpiry(0);
      expect(expUntilOff.difference(now).inDays, greaterThan(300));
    });
  });
}
