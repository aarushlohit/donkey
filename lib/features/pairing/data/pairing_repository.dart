import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:donkey/features/pairing/domain/models/pairing_session.dart';
import 'package:donkey/features/pairing/domain/models/remote_permissions.dart';
import 'package:donkey/core/constants/app_constants.dart';

enum PairingValidationResult {
  valid,
  notFound,
  expired,
  alreadyUsed,
  alreadyConnected,
  selfConnection,
  error,
}

class PairingRepository extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _currentUserId;
  String _currentUserName;

  PairingSession? _activeSession;
  List<PairingSession> _activePairings = [];
  RemotePermissions _myPermissions = const RemotePermissions();
  StreamSubscription? _pairingsSubscription;
  StreamSubscription? _activitiesSubscription;
  List<Map<String, dynamic>> _circleActivities = [];

  PairingRepository({
    String currentUserId = "demo_user",
    String currentUserName = "Donkey User",
  })  : _currentUserId = currentUserId,
        _currentUserName = currentUserName {
    _listenToPairings();
  }

  void updateUser({required String userId, required String userName}) {
    if (_currentUserId == userId && _currentUserName == userName) return;
    _pairingsSubscription?.cancel();
    _activitiesSubscription?.cancel();
    _currentUserId = userId;
    _currentUserName = userName;
    _activePairings = [];
    _circleActivities = [];
    _listenToPairings();
  }

  PairingSession? get activeSession => _activeSession;
  List<PairingSession> get activePairings => List.unmodifiable(_activePairings);
  List<Map<String, dynamic>> get circleActivities => List.unmodifiable(_circleActivities);
  RemotePermissions get myPermissions => _myPermissions;
  String get currentUserId => _currentUserId;
  String get currentUserName => _currentUserName;

  void _listenToPairings() {
    if (_currentUserId.isEmpty || _currentUserId == "demo_user" || _currentUserId.startsWith("local_user_")) return;

    // Listen to active circle pairings
    _pairingsSubscription = _firestore
        .collection("users")
        .doc(_currentUserId)
        .collection("pairings")
        .snapshots()
        .listen((snapshot) {
      _activePairings = snapshot.docs
          .map((doc) => PairingSession.fromMap(doc.data()))
          .where((p) => p.status == "ACTIVE" || p.status == "ACCEPTED")
          .toList();
      notifyListeners();
    }, onError: (err) {
      debugPrint("Error listening to pairings: $err");
    });

    // Listen to real-time circle activities
    _activitiesSubscription = _firestore
        .collection("users")
        .doc(_currentUserId)
        .collection("circleActivities")
        .orderBy("timestamp", descending: true)
        .limit(30)
        .snapshots()
        .listen((snapshot) {
      _circleActivities = snapshot.docs.map((doc) => doc.data()).toList();
      notifyListeners();
    }, onError: (err) {
      debugPrint("Error listening to circle activities: $err");
    });
  }

  // Create a new single-use 10-min pairing session
  Future<PairingSession> createPairingSession() async {
    final sessionId = const Uuid().v4();
    final random = Random();
    // 6-digit verification code
    final code = (100000 + random.nextInt(900000)).toString();
    final now = DateTime.now();
    final expiresAt = now.add(const Duration(minutes: AppConstants.pairingTokenValidityMinutes));

    final session = PairingSession(
      sessionId: sessionId,
      controllerUserId: _currentUserId,
      controllerName: _currentUserName.isNotEmpty ? _currentUserName : "Donkey Friend",
      token: code,
      createdAt: now,
      expiresAt: expiresAt,
      status: "PENDING",
    );

    _activeSession = session;
    notifyListeners();

    try {
      await _firestore
          .collection("pairingSessions")
          .doc(sessionId)
          .set(session.toMap());

      // Also index by token for fast lookup
      await _firestore
          .collection("pairingSessions")
          .doc("token_$code")
          .set(session.toMap());
    } catch (e) {
      debugPrint("Create pairing session error: $e");
    }

    return session;
  }

  // Validate a pairing token / code before connecting
  Future<Map<String, dynamic>> validatePairingToken(String tokenOrSessionId) async {
    final cleanInput = tokenOrSessionId.trim().replaceAll("DONKEYPAIR:", "").replaceAll("donkey://circle/connect?token=", "").replaceAll("donkey://pair?code=", "");
    String code = cleanInput;
    if (code.contains("token=")) {
      code = code.split("token=").last.split("&").first;
    } else if (code.contains("code=")) {
      code = code.split("code=").last.split("&").first;
    }

    try {
      DocumentSnapshot doc = await _firestore.collection("pairingSessions").doc("token_$code").get();
      if (!doc.exists) {
        doc = await _firestore.collection("pairingSessions").doc(code).get();
      }

      if (!doc.exists) {
        // Query by token field fallback
        final query = await _firestore.collection("pairingSessions").where("token", isEqualTo: code).limit(1).get();
        if (query.docs.isEmpty) {
          return {"result": PairingValidationResult.notFound, "message": "That code was not found."};
        }
        doc = query.docs.first;
      }

      final data = doc.data() as Map<String, dynamic>;
      final session = PairingSession.fromMap(data);

      if (session.controllerUserId == _currentUserId) {
        return {"result": PairingValidationResult.selfConnection, "message": "You cannot connect with your own QR code.", "session": session};
      }

      // Check if already connected
      final alreadyConnected = _activePairings.any((p) => p.controllerUserId == session.controllerUserId || p.companionUserId == session.controllerUserId);
      if (alreadyConnected) {
        return {"result": PairingValidationResult.alreadyConnected, "message": "You're already in each other's Donkey Circle.", "session": session};
      }

      if (session.status == "ACTIVE" || session.status == "ACCEPTED") {
        return {"result": PairingValidationResult.alreadyUsed, "message": "This connection code has already been used.", "session": session};
      }

      if (session.isExpired) {
        return {"result": PairingValidationResult.expired, "message": "That code has expired. Please ask for a new code.", "session": session};
      }

      return {"result": PairingValidationResult.valid, "session": session};
    } catch (e) {
      debugPrint("Validate pairing error: $e");
      return {"result": PairingValidationResult.error, "message": "Connection validation error: $e"};
    }
  }

  // Accept a pairing session with backend confirmation & mutual notifications
  Future<bool> acceptPairingSession({
    required PairingSession session,
    RemotePermissions permissions = const RemotePermissions(),
  }) async {
    try {
      final updatedSession = PairingSession(
        sessionId: session.sessionId,
        controllerUserId: session.controllerUserId,
        controllerName: session.controllerName,
        token: session.token,
        createdAt: session.createdAt,
        expiresAt: session.expiresAt,
        status: "ACTIVE",
        companionUserId: _currentUserId,
        permissions: permissions,
      );

      final companionSession = PairingSession(
        sessionId: session.sessionId,
        controllerUserId: _currentUserId,
        controllerName: _currentUserName.isNotEmpty ? _currentUserName : "Donkey Friend",
        token: session.token,
        createdAt: session.createdAt,
        expiresAt: session.expiresAt,
        status: "ACTIVE",
        companionUserId: session.controllerUserId,
        permissions: permissions,
      );

      // Save on Companion document
      await _firestore
          .collection("users")
          .doc(_currentUserId)
          .collection("pairings")
          .doc(session.controllerUserId)
          .set(updatedSession.toMap());

      // Save on Controller document for bidirectional sync
      await _firestore
          .collection("users")
          .doc(session.controllerUserId)
          .collection("pairings")
          .doc(_currentUserId)
          .set(companionSession.toMap());

      // Mark session as ACTIVE (single-use consumed)
      await _firestore
          .collection("pairingSessions")
          .doc(session.sessionId)
          .update({
        "status": "ACTIVE",
        "companionUserId": _currentUserId,
        "acceptedAt": FieldValue.serverTimestamp(),
      });

      try {
        await _firestore
            .collection("pairingSessions")
            .doc("token_${session.token}")
            .update({
          "status": "ACTIVE",
          "companionUserId": _currentUserId,
        });
      } catch (_) {}

      // Mutual Notifications
      // 1. Notify Initiator / Controller
      await _firestore
          .collection("users")
          .doc(session.controllerUserId)
          .collection("notifications")
          .add({
        "id": "pair_${DateTime.now().millisecondsSinceEpoch}",
        "type": "CIRCLE_ACCEPTED",
        "title": "💙 Circle Connected!",
        "body": "💙 $_currentUserName joined your Donkey Circle!",
        "timestamp": DateTime.now().toIso8601String(),
        "isRead": false,
      });

      // 2. Notify Current User / Companion
      await _firestore
          .collection("users")
          .doc(_currentUserId)
          .collection("notifications")
          .add({
        "id": "pair_self_${DateTime.now().millisecondsSinceEpoch}",
        "type": "CIRCLE_ACCEPTED",
        "title": "💙 Circle Connected!",
        "body": "💙 You're connected with ${session.controllerName}!",
        "timestamp": DateTime.now().toIso8601String(),
        "isRead": false,
      });

      // Add to circle activities
      final activityPayload = {
        "type": "CIRCLE_JOINED",
        "senderId": _currentUserId,
        "senderName": _currentUserName,
        "partnerName": session.controllerName,
        "timestamp": FieldValue.serverTimestamp(),
        "message": "🌸 $_currentUserName and ${session.controllerName} joined each other's Donkey Circle! 💙",
      };

      await _firestore.collection("users").doc(_currentUserId).collection("circleActivities").add(activityPayload);
      await _firestore.collection("users").doc(session.controllerUserId).collection("circleActivities").add(activityPayload);

      _myPermissions = permissions;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Accept pairing error: $e");
      return false;
    }
  }

  // Send a custom reminder to a Circle member
  Future<bool> sendCustomCircleReminder({
    required String targetUserId,
    required String title,
    required String message,
    required DateTime scheduledDate,
    required String mascotId,
  }) async {
    if (targetUserId.isEmpty) return false;

    final reminderId = "rem_${DateTime.now().millisecondsSinceEpoch}";
    final payload = {
      "id": reminderId,
      "title": title,
      "category": "Circle",
      "date": scheduledDate.toIso8601String(),
      "scheduledTime": "${scheduledDate.hour.toString().padLeft(2, '0')}:${scheduledDate.minute.toString().padLeft(2, '0')}",
      "repeatRule": "Once",
      "mascotId": mascotId,
      "cuteMessage": message,
      "isCompleted": false,
      "circleSenderId": _currentUserId,
      "circleSenderName": _currentUserName,
      "createdAt": FieldValue.serverTimestamp(),
      "status": "SENT",
    };

    try {
      // Add to partner's reminders
      await _firestore
          .collection("users")
          .doc(targetUserId)
          .collection("reminders")
          .doc(reminderId)
          .set(payload);

      // Add notification to partner
      await _firestore
          .collection("users")
          .doc(targetUserId)
          .collection("notifications")
          .add({
        "id": reminderId,
        "type": "CIRCLE_CUSTOM_REMINDER",
        "title": "💌 Reminder from $_currentUserName",
        "body": "$title: \"$message\"",
        "timestamp": DateTime.now().toIso8601String(),
        "isRead": false,
      });

      // Log in circle activities
      await _firestore
          .collection("users")
          .doc(targetUserId)
          .collection("circleActivities")
          .add({
        "type": "CUSTOM_REMINDER_SENT",
        "senderId": _currentUserId,
        "senderName": _currentUserName,
        "reminderTitle": title,
        "message": "💌 $_currentUserName sent a custom reminder: \"$title\" 🌸",
        "timestamp": FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      debugPrint("Send custom reminder error: $e");
      return false;
    }
  }

  // Send high-priority urgent alert without creating future reminder
  Future<bool> sendUrgentCircleAlert({
    required String targetUserId,
    required String urgentMessage,
  }) async {
    if (targetUserId.isEmpty) return false;
    final alertId = "alert_${DateTime.now().millisecondsSinceEpoch}";

    try {
      await _firestore
          .collection("users")
          .doc(targetUserId)
          .collection("notifications")
          .add({
        "id": alertId,
        "type": "CIRCLE_URGENT_ALERT",
        "title": "⚡ URGENT ALERT from $_currentUserName",
        "body": urgentMessage,
        "timestamp": DateTime.now().toIso8601String(),
        "isRead": false,
      });

      await _firestore
          .collection("users")
          .doc(targetUserId)
          .collection("circleActivities")
          .add({
        "type": "URGENT_ALERT",
        "senderId": _currentUserId,
        "senderName": _currentUserName,
        "message": "⚡ Urgent Alert: \"$urgentMessage\"",
        "timestamp": FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      debugPrint("Send urgent alert error: $e");
      return false;
    }
  }

  Future<void> updatePermissions(String partnerUserId, RemotePermissions newPermissions) async {
    _myPermissions = newPermissions;
    notifyListeners();

    try {
      await _firestore
          .collection("users")
          .doc(_currentUserId)
          .collection("pairings")
          .doc(partnerUserId)
          .update({"permissions": newPermissions.toMap()});
    } catch (e) {
      debugPrint("Update permissions error: $e");
    }
  }

  Future<void> revokePairing(String partnerUserId) async {
    _activePairings.removeWhere((p) => p.controllerUserId == partnerUserId || p.companionUserId == partnerUserId);
    notifyListeners();

    try {
      await _firestore
          .collection("users")
          .doc(_currentUserId)
          .collection("pairings")
          .doc(partnerUserId)
          .delete();

      await _firestore
          .collection("users")
          .doc(partnerUserId)
          .collection("pairings")
          .doc(_currentUserId)
          .delete();
    } catch (e) {
      debugPrint("Revoke pairing error: $e");
    }
  }

  // Broadcast task completed activity to all connected circle partners
  Future<void> broadcastTaskCompletedActivity({required String reminderTitle}) async {
    final payload = {
      "type": "TASK_COMPLETED",
      "senderId": _currentUserId,
      "senderName": _currentUserName,
      "reminderTitle": reminderTitle,
      "message": "🎉 $_currentUserName completed: \"$reminderTitle\"! 🌸",
      "timestamp": FieldValue.serverTimestamp(),
    };

    try {
      await _firestore.collection("users").doc(_currentUserId).collection("circleActivities").add(payload);
      for (final p in _activePairings) {
        final partnerId = p.companionUserId == _currentUserId ? p.controllerUserId : (p.companionUserId ?? p.controllerUserId);
        if (partnerId.isNotEmpty) {
          await _firestore.collection("users").doc(partnerId).collection("circleActivities").add(payload);
        }
      }
    } catch (e) {
      debugPrint("Error broadcasting task complete: $e");
    }
  }

  // Broadcast snooze activity to all connected circle partners
  Future<void> broadcastSnoozeActivity({
    required String reminderTitle,
    required int minutes,
    String? currentApp,
    int snoozeCount = 1,
  }) async {
    final appInfo = (currentApp != null && currentApp.isNotEmpty) ? " (currently using $currentApp)" : "";
    final payload = {
      "type": "TASK_SNOOZED",
      "senderId": _currentUserId,
      "senderName": _currentUserName,
      "reminderTitle": reminderTitle,
      "minutes": minutes,
      "snoozeCount": snoozeCount,
      "currentApp": currentApp,
      "message": "⏳ $_currentUserName snoozed \"$reminderTitle\" for $minutes min$appInfo 💤",
      "timestamp": FieldValue.serverTimestamp(),
    };

    try {
      await _firestore.collection("users").doc(_currentUserId).collection("circleActivities").add(payload);
      for (final p in _activePairings) {
        final partnerId = p.companionUserId == _currentUserId ? p.controllerUserId : (p.companionUserId ?? p.controllerUserId);
        if (partnerId.isNotEmpty) {
          await _firestore.collection("users").doc(partnerId).collection("circleActivities").add(payload);
        }
      }
    } catch (e) {
      debugPrint("Error broadcasting snooze: $e");
    }
  }

  // Backwards compatible alias for controller screen
  Future<bool> sendRemoteReminderToPartner({
    required String partnerUserId,
    Map<String, dynamic>? taskMap,
    String? reminderTitle,
    String? customMessage,
    String? title,
    String? message,
    DateTime? scheduledTime,
    String? mascotId,
  }) async {
    final finalTitle = reminderTitle ?? title ?? taskMap?['title'] as String? ?? 'Reminder';
    final finalMsg = customMessage ?? message ?? taskMap?['cuteMessage'] as String? ?? 'Cheering for you! 💙';
    final finalDate = scheduledTime ?? (taskMap?['date'] != null ? DateTime.tryParse(taskMap!['date'].toString()) : null) ?? DateTime.now();
    final finalMascot = mascotId ?? taskMap?['mascotId'] as String? ?? 'donkey';

    return sendCustomCircleReminder(
      targetUserId: partnerUserId,
      title: finalTitle,
      message: finalMsg,
      scheduledDate: finalDate,
      mascotId: finalMascot,
    );
  }

  @override
  void dispose() {
    _pairingsSubscription?.cancel();
    _activitiesSubscription?.cancel();
    super.dispose();
  }
}
