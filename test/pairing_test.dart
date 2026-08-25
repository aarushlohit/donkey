import 'package:flutter_test/flutter_test.dart';
import 'package:donkey/features/pairing/domain/models/remote_permissions.dart';
import 'package:donkey/features/pairing/domain/models/pairing_session.dart';

void main() {
  group("Pairing & Permissions Tests", () {
    test("Default permissions are all FALSE for privacy safety", () {
      const perms = RemotePermissions();
      expect(perms.canCreateRemoteTasks, isFalse);
      expect(perms.canSendReminders, isFalse);
      expect(perms.canSendSupportMessages, isFalse);
      expect(perms.canViewTaskStatus, isFalse);
      expect(perms.canViewDeviceStatus, isFalse);
    });

    test("Granular permission updates work correctly", () {
      const perms = RemotePermissions();
      final updated = perms.copyWith(
        canCreateRemoteTasks: true,
        canSendSupportMessages: true,
      );

      expect(updated.canCreateRemoteTasks, isTrue);
      expect(updated.canSendSupportMessages, isTrue);
      expect(updated.canSendReminders, isFalse);
      expect(updated.canViewTaskStatus, isFalse);
    });

    test("Pairing session expiry is detected", () {
      final expiredSession = PairingSession(
        sessionId: "sess_1",
        controllerUserId: "c_1",
        controllerName: "Controller",
        token: "123456",
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
        expiresAt: DateTime.now().subtract(const Duration(minutes: 15)),
      );

      expect(expiredSession.isExpired, isTrue);
      expect(expiredSession.isActive, isFalse);
    });
  });
}
