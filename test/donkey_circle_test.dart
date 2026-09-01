import 'package:flutter_test/flutter_test.dart';
import 'package:donkey/features/pairing/domain/models/pairing_session.dart';
import 'package:donkey/features/pairing/domain/models/remote_permissions.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';

void main() {
  group('Donkey Circle Feature Tests', () {
    test('PairingSession domain model and expiration logic', () {
      final now = DateTime.now();
      final session = PairingSession(
        sessionId: 'session_123',
        controllerUserId: 'user_controller',
        controllerName: 'Mom',
        token: '849201',
        createdAt: now,
        expiresAt: now.add(const Duration(minutes: 10)),
        status: 'PENDING',
      );

      expect(session.isExpired, isFalse);
      expect(session.isActive, isFalse);
      expect(session.token, equals('849201'));

      final expiredSession = session.copyWith(
        expiresAt: now.subtract(const Duration(minutes: 1)),
      );
      expect(expiredSession.isExpired, isTrue);

      final activeSession = session.copyWith(
        status: 'ACTIVE',
        companionUserId: 'user_companion',
      );
      expect(activeSession.isActive, isTrue);
      expect(activeSession.companionUserId, equals('user_companion'));
    });

    test('RemotePermissions serialization with Safety, Voice, Camera, and SOS', () {
      const perms = RemotePermissions(
        canCreateRemoteTasks: true,
        canSendReminders: true,
        canScheduleReminders: true,
        canSendCustomMessages: true,
        canSeeCompletionStatus: true,
        canSeeReminderHistory: false,
        canShareLiveLocation: true,
        canSendVoiceCheer: true,
        canSendCameraCheckIn: true,
        canReceiveSosAlerts: true,
      );

      final map = perms.toMap();
      expect(map['canSendReminders'], isTrue);
      expect(map['canSeeReminderHistory'], isFalse);
      expect(map['canShareLiveLocation'], isTrue);
      expect(map['canSendVoiceCheer'], isTrue);
      expect(map['canSendCameraCheckIn'], isTrue);
      expect(map['canReceiveSosAlerts'], isTrue);

      final roundTrip = RemotePermissions.fromMap(map);
      expect(roundTrip.canSendReminders, isTrue);
      expect(roundTrip.canShareLiveLocation, isTrue);
      expect(roundTrip.canSendVoiceCheer, isTrue);
      expect(roundTrip.canSendCameraCheckIn, isTrue);
      expect(roundTrip.canReceiveSosAlerts, isTrue);

      final updated = roundTrip.copyWith(canShareLiveLocation: false);
      expect(updated.canShareLiveLocation, isFalse);
    });

    test('Remote Task Creation from Circle Partner', () {
      final task = TaskModel(
        id: 'remote_task_999',
        title: 'Drink Water',
        cuteMessage: 'Stay hydrated! 💧🐰',
        date: DateTime(2026, 8, 26),
        scheduledTime: '15:30',
        mascotId: 'bunny',
        repeatRule: 'Every day',
        scheduleType: ScheduleType.daily,
        remoteCreated: true,
        createdBy: 'user_partner_1',
        circleSenderName: 'Bestie',
        messageSource: 'circle',
        reminderMinutesBefore: 0,
      );

      expect(task.remoteCreated, isTrue);
      expect(task.circleSenderName, equals('Bestie'));
      expect(task.cuteMessage, contains('hydrated'));
      expect(task.messageSource, equals('circle'));

      final map = task.toMap();
      expect(map['remoteCreated'], isTrue);
      expect(map['circleSenderName'], equals('Bestie'));

      final restored = TaskModel.fromMap(map);
      expect(restored.remoteCreated, isTrue);
      expect(restored.circleSenderName, equals('Bestie'));
      expect(restored.cuteMessage, equals('Stay hydrated! 💧🐰'));
    });

    test('Snooze and App Usage Detection Event format', () {
      final snoozeAlert = {
        'type': 'SNOOZE_ALERT',
        'senderId': 'user_a',
        'senderName': 'Lohit',
        'reminderTitle': 'Assignment',
        'currentApp': 'YouTube',
        'minutes': 5,
        'snoozeCount': 2,
        'message': "Lohit snoozed 'Assignment' (5 min) while using YouTube! 👀🐴",
      };

      expect(snoozeAlert['type'], equals('SNOOZE_ALERT'));
      expect(snoozeAlert['currentApp'], equals('YouTube'));
      expect(snoozeAlert['snoozeCount'], equals(2));
      expect(snoozeAlert['message'], contains('YouTube'));
    });

    test('Task Completion Circle Event format', () {
      final completionAlert = {
        'type': 'TASK_COMPLETED',
        'senderId': 'user_a',
        'senderName': 'Lohit',
        'reminderTitle': 'Drink Water',
        'message': "Lohit marked 'Drink Water' complete! 🎉✨",
      };

      expect(completionAlert['type'], equals('TASK_COMPLETED'));
      expect(completionAlert['reminderTitle'], equals('Drink Water'));
      expect(completionAlert['message'], contains('complete'));
    });

    test('Live Location Beacon Payload format', () {
      final locationPayload = {
        'userId': 'user_123',
        'userName': 'Aarush',
        'latitude': 12.9716,
        'longitude': 77.5946,
        'accuracy': 5.0,
        'speed': 1.2,
        'isLive': true,
      };

      expect(locationPayload['isLive'], isTrue);
      expect(locationPayload['latitude'], equals(12.9716));
      expect(locationPayload['longitude'], equals(77.5946));
    });

    test('Voice Cheer Note Payload format', () {
      final voicePayload = {
        'type': 'VOICE_CHEER',
        'id': 'voice_123',
        'senderId': 'user_1',
        'senderName': 'Aarush',
        'audioBase64': 'AAAAHGZ0eXBtcDQy...',
        'durationSeconds': 5,
        'message': '🎙️ Aarush sent you a Voice Cheer message! Tap to listen 🌸',
      };

      expect(voicePayload['type'], equals('VOICE_CHEER'));
      expect(voicePayload['durationSeconds'], equals(5));
      expect(voicePayload['audioBase64'], isNotEmpty);
    });

    test('Visual Camera Check-In Payload format', () {
      final photoPayload = {
        'type': 'PHOTO_CHECKIN',
        'senderId': 'user_1',
        'senderName': 'Aarush',
        'imageBase64': '/9j/4AAQSkZJRgABAQ...',
        'message': '📷 Aarush posted a Visual Safety Check-in! 🌸',
      };

      expect(photoPayload['type'], equals('PHOTO_CHECKIN'));
      expect(photoPayload['imageBase64'], isNotEmpty);
      expect(photoPayload['message'], contains('Visual Safety'));
    });

    test('Emergency SOS Beacon Payload format', () {
      final sosPayload = {
        'type': 'EMERGENCY_SOS',
        'senderId': 'user_1',
        'senderName': 'Aarush',
        'latitude': 12.9716,
        'longitude': 77.5946,
        'message': '🚨 EMERGENCY SOS: Aarush triggered a safety beacon! Check in immediately! 🛡️',
      };

      expect(sosPayload['type'], equals('EMERGENCY_SOS'));
      expect(sosPayload['latitude'], isNotNull);
      expect(sosPayload['message'], contains('EMERGENCY SOS'));
    });
  });
}
