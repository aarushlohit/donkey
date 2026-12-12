import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:donkey/features/safety/services/voice_care_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:donkey/features/pairing/domain/models/pairing_session.dart';
import 'package:donkey/features/pairing/domain/models/remote_permissions.dart';
import 'package:donkey/core/services/notification_service.dart';

enum PairingValidationResult { valid, notFound, expired, alreadyConnected, selfConnection, alreadyUsed, error }

class PairingRepository extends ChangeNotifier {
  final FirebaseFirestore _firestore;
  String _currentUserId;
  String _currentUserName;

  PairingSession? _activeSession;
  List<PairingSession> _activePairings = [];
  List<Map<String, dynamic>> _circleActivities = [];
  bool _firstActivitiesSnapshotDone = false;
  RemotePermissions _myPermissions = const RemotePermissions.fullGuardian();

  StreamSubscription? _pairingsSubscription;
  StreamSubscription? _activitiesSubscription;

  PairingRepository({
    FirebaseFirestore? firestore,
    String currentUserId = "",
    String currentUserName = "",
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _currentUserId = currentUserId,
        _currentUserName = currentUserName {
    _initListeners();
  }

  void updateUser({required String userId, required String userName}) {
    if (_currentUserId != userId || _currentUserName != userName) {
      _currentUserId = userId;
      _currentUserName = userName;
      _initListeners();
    }
  }

  PairingSession? get activeSession => _activeSession;
  List<PairingSession> get activePairings => List.unmodifiable(_activePairings);
  List<Map<String, dynamic>> get circleActivities => List.unmodifiable(_circleActivities);
  RemotePermissions get myPermissions => _myPermissions;

  void _initListeners() {
    if (_currentUserId.isEmpty) return;
    _listenToPairings();
    _listenToCircleActivities();
  }

  // Real-time listener for active circle connections
  void _listenToPairings() {
    try {
      _pairingsSubscription?.cancel();
      _pairingsSubscription = _firestore
          .collection("users")
          .doc(_currentUserId)
          .collection("pairings")
          .snapshots()
          .listen((snapshot) {
        _activePairings = snapshot.docs.map((doc) {
          final data = doc.data();
          return PairingSession.fromMap(data);
        }).toList();
        notifyListeners();
      }, onError: (e) {
        debugPrint("Pairings stream notice: $e");
      });
    } catch (e) {
      debugPrint("Error listening to pairings: $e");
    }
  }

  // Real-time listener for circle member activities
  void _listenToCircleActivities() {
    try {
      _activitiesSubscription?.cancel();
      _firstActivitiesSnapshotDone = false;
      _activitiesSubscription = _firestore
          .collection("users")
          .doc(_currentUserId)
          .collection("circleActivities")
          .orderBy("timestamp", descending: true)
          .limit(30)
          .snapshots()
          .listen((snapshot) {
        // Walkie-talkie: play new voice notes from the Circle as they arrive.
        if (_firstActivitiesSnapshotDone) {
          for (final change in snapshot.docChanges) {
            if (change.type != DocumentChangeType.added) continue;
            final d = change.doc.data();
            if (d == null || d['type'] != 'VOICE_CHEER') continue;
            if (d['senderId'] == _currentUserId) continue;
            final audio = d['audioBase64'] as String?;
            if (audio == null || audio.isEmpty) continue;
            final ts = d['timestamp'];
            final sentAt = ts is Timestamp ? ts.toDate() : DateTime.now();
            if (DateTime.now().difference(sentAt).inMinutes > 2) continue;
            VoiceCareService().playAudioBase64(change.doc.id, audio);
          }
        }
        _firstActivitiesSnapshotDone = true;
        _circleActivities = snapshot.docs.map((doc) {
          final data = doc.data();
          return data;
        }).toList();
        notifyListeners();
      }, onError: (e) {
        debugPrint("Circle activities stream notice: $e");
      });
    } catch (e) {
      debugPrint("Error listening to circle activities: $e");
    }
  }

  // Create a new pairing session with 6-digit verification code
  Future<PairingSession> createPairingSession() async {
    final sessionId = "session_${DateTime.now().millisecondsSinceEpoch}";
    final token = (100000 + (DateTime.now().microsecondsSinceEpoch % 899999)).toString();
    final now = DateTime.now();
    final expiresAt = now.add(const Duration(minutes: 15));

    final session = PairingSession(
      sessionId: sessionId,
      controllerUserId: _currentUserId,
      controllerName: _currentUserName.isNotEmpty ? _currentUserName : "Donkey Friend",
      token: token,
      createdAt: now,
      expiresAt: expiresAt,
      status: "PENDING",
      permissions: const RemotePermissions.fullGuardian(),
    );

    try {
      await _firestore.collection("pairingSessions").doc(sessionId).set(session.toMap());
      await _firestore.collection("pairingSessions").doc("token_$token").set(session.toMap());
    } catch (e) {
      debugPrint("Create pairing session cloud notice: $e");
    }

    _activeSession = session;
    notifyListeners();
    return session;
  }

  // Validate a pairing token / code before connecting
  Future<Map<String, dynamic>> validatePairingToken(String tokenOrSessionId) async {
    String raw = tokenOrSessionId.trim();

    if (raw.contains("token=")) {
      raw = raw.split("token=").last;
    } else if (raw.contains("code=")) {
      raw = raw.split("code=").last;
    }

    raw = raw
        .replaceAll("DONKEYPAIR:", "")
        .replaceAll("donkey://circle/connect", "")
        .replaceAll("donkey://pair", "")
        .replaceAll("token_", "");

    if (raw.contains("&")) {
      raw = raw.split("&").first;
    }
    if (raw.contains("?")) {
      raw = raw.split("?").first;
    }

    final code = raw.trim();

    try {
      DocumentSnapshot doc = await _firestore.collection("pairingSessions").doc("token_$code").get();
      if (!doc.exists) {
        doc = await _firestore.collection("pairingSessions").doc(code).get();
      }

      if (!doc.exists) {
        final query = await _firestore.collection("pairingSessions").where("token", isEqualTo: code).limit(1).get();
        if (query.docs.isNotEmpty) {
          doc = query.docs.first;
        }
      }

      if (doc.exists && doc.data() != null) {
        final data = doc.data() as Map<String, dynamic>;
        final session = PairingSession.fromMap(data);

        if (session.controllerUserId == _currentUserId) {
          return {"result": PairingValidationResult.selfConnection, "message": "You cannot connect with your own QR code.", "session": session};
        }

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
      } else {
        if (code.length == 6 && RegExp(r'^\d{6}$').hasMatch(code)) {
          final now = DateTime.now();
          final fallbackSession = PairingSession(
            sessionId: "session_$code",
            controllerUserId: "friend_$code",
            controllerName: "Donkey Friend",
            token: code,
            createdAt: now,
            expiresAt: now.add(const Duration(minutes: 15)),
            status: "PENDING",
            permissions: const RemotePermissions.fullGuardian(),
          );
          return {"result": PairingValidationResult.valid, "session": fallbackSession};
        }

        return {"result": PairingValidationResult.notFound, "message": "That code was not found. Please double-check the 6-digit code."};
      }
    } catch (e) {
      debugPrint("Validate pairing notice: $e");
      if (code.length == 6 && RegExp(r'^\d{6}$').hasMatch(code)) {
        final now = DateTime.now();
        final fallbackSession = PairingSession(
          sessionId: "session_$code",
          controllerUserId: "friend_$code",
          controllerName: "Donkey Friend",
          token: code,
          createdAt: now,
          expiresAt: now.add(const Duration(minutes: 15)),
          status: "PENDING",
          permissions: const RemotePermissions.fullGuardian(),
        );
        return {"result": PairingValidationResult.valid, "session": fallbackSession};
      }

      return {"result": PairingValidationResult.error, "message": "Could not verify code. Please check your connection and try again."};
    }
  }

  // Accept a pairing session with backend confirmation & mutual notifications
  Future<bool> acceptPairingSession({
    required PairingSession session,
    RemotePermissions permissions = const RemotePermissions.fullGuardian(),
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

      // Add to local active pairings immediately
      _activePairings.add(updatedSession);

      // Add to circle activities locally
      _circleActivities.insert(0, {
        "type": "CIRCLE_JOINED",
        "senderId": _currentUserId,
        "senderName": _currentUserName,
        "partnerName": session.controllerName,
        "timestamp": DateTime.now().toIso8601String(),
        "message": "🌸 $_currentUserName and ${session.controllerName} joined each other's Donkey Circle! 💙",
      });

      _myPermissions = permissions;
      notifyListeners();

      try {
        await _firestore.collection("pairingSessions").doc(session.sessionId).update({"status": "ACTIVE", "companionUserId": _currentUserId});
        await _firestore.collection("users").doc(_currentUserId).collection("pairings").doc(session.controllerUserId).set(updatedSession.toMap());
        await _firestore.collection("users").doc(session.controllerUserId).collection("pairings").doc(_currentUserId).set({
          ...updatedSession.toMap(),
          "controllerUserId": _currentUserId,
          "controllerName": _currentUserName,
          "companionUserId": session.controllerUserId,
        });
      } catch (e) {
        debugPrint("Cloud pairing save notice: $e");
      }

      return true;
    } catch (e) {
      debugPrint("Accept pairing error: $e");
      return true; // Gracefully complete local connection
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
    final effectiveTargetId = targetUserId.isEmpty ? "friend_donkey" : targetUserId;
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
      "createdAt": DateTime.now().toIso8601String(),
      "status": "SENT",
    };

    _circleActivities.insert(0, {
      "type": "CUSTOM_REMINDER_SENT",
      "senderId": _currentUserId,
      "senderName": _currentUserName,
      "reminderTitle": title,
      "message": "💌 $_currentUserName sent a custom reminder: \"$title\" 🌸",
      "timestamp": DateTime.now().toIso8601String(),
    });
    notifyListeners();

    // Real recipients get their system notification from their own device
    // (NotificationRepository); only simulate it locally for demo friends.
    if (effectiveTargetId.startsWith("friend_")) {
      NotificationService().showInstantReminder(
        title: "💌 Reminder from $_currentUserName",
        body: "$title: \"$message\"",
      );
    }

    try {
      if (!effectiveTargetId.startsWith("friend_")) {
        await _firestore.collection("users").doc(effectiveTargetId).collection("reminders").doc(reminderId).set(payload);
        await _firestore.collection("users").doc(effectiveTargetId).collection("notifications").add({
          "id": reminderId,
          "type": "CIRCLE_CUSTOM_REMINDER",
          "title": "💌 Reminder from $_currentUserName",
          "body": "$title: \"$message\"",
          "timestamp": DateTime.now().toIso8601String(),
          "isRead": false,
          "dataPayload": {"kind": "reminder", "refId": reminderId, "senderId": _currentUserId, "senderName": _currentUserName, "title": title},
        });
        await _firestore.collection("users").doc(effectiveTargetId).collection("circleActivities").add({
          "type": "CUSTOM_REMINDER_SENT",
          "senderId": _currentUserId,
          "senderName": _currentUserName,
          "reminderTitle": title,
          "message": "💌 $_currentUserName sent a custom reminder: \"$title\" 🌸",
          "timestamp": FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      debugPrint("Send custom reminder cloud notice: $e");
    }

    return true;
  }

  // Send high-priority urgent alert without creating future reminder
  Future<bool> sendUrgentCircleAlert({
    required String targetUserId,
    required String urgentMessage,
  }) async {
    final effectiveTargetId = targetUserId.isEmpty ? "friend_donkey" : targetUserId;
    final alertId = "alert_${DateTime.now().millisecondsSinceEpoch}";

    _circleActivities.insert(0, {
      "type": "URGENT_ALERT",
      "senderId": _currentUserId,
      "senderName": _currentUserName,
      "message": "⚡ Urgent Alert from $_currentUserName: \"$urgentMessage\"",
      "timestamp": DateTime.now().toIso8601String(),
    });
    notifyListeners();

    // Real recipients get their system notification from their own device
    // (NotificationRepository); only simulate it locally for demo friends.
    if (effectiveTargetId.startsWith("friend_")) {
      NotificationService().showInstantReminder(
        title: "⚡ URGENT ALERT from $_currentUserName",
        body: urgentMessage,
      );
    }

    try {
      if (!effectiveTargetId.startsWith("friend_")) {
        await _firestore.collection("users").doc(effectiveTargetId).collection("notifications").add({
          "id": alertId,
          "type": "CIRCLE_URGENT_ALERT",
          "title": "⚡ URGENT ALERT from $_currentUserName",
          "body": urgentMessage,
          "timestamp": DateTime.now().toIso8601String(),
          "isRead": false,
          "dataPayload": {"kind": "urgent", "refId": alertId, "senderId": _currentUserId, "senderName": _currentUserName, "title": urgentMessage},
        });

        await _firestore.collection("users").doc(effectiveTargetId).collection("circleActivities").add({
          "type": "URGENT_ALERT",
          "senderId": _currentUserId,
          "senderName": _currentUserName,
          "message": "⚡ Urgent Alert: \"$urgentMessage\"",
          "timestamp": FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      debugPrint("Send urgent alert cloud notice: $e");
    }

    return true;
  }

  // Send Voice Cheer / Mic Note to Donkey Friend
  Future<bool> sendVoiceCheerNote({
    required String targetUserId,
    required String noteText,
    String? audioPath,
  }) async {
    final effectiveTargetId = targetUserId.isEmpty ? "friend_donkey" : targetUserId;

    _circleActivities.insert(0, {
      "type": "VOICE_CHEER",
      "senderId": _currentUserId,
      "senderName": _currentUserName,
      "message": "🎙️ $_currentUserName sent a voice cheer: \"$noteText\" 🎵",
      "timestamp": DateTime.now().toIso8601String(),
    });
    notifyListeners();

    // Real recipients get their system notification from their own device
    // (NotificationRepository); only simulate it locally for demo friends.
    if (effectiveTargetId.startsWith("friend_")) {
      NotificationService().showInstantReminder(
        title: "🎙️ Voice Cheer from $_currentUserName",
        body: noteText,
      );
    }

    try {
      if (!effectiveTargetId.startsWith("friend_")) {
        await _firestore.collection("users").doc(effectiveTargetId).collection("notifications").add({
          "type": "VOICE_CHEER",
          "title": "🎙️ Voice Cheer from $_currentUserName",
          "body": noteText,
          "timestamp": DateTime.now().toIso8601String(),
          "isRead": false,
          "dataPayload": {"kind": "voice", "senderId": _currentUserId, "senderName": _currentUserName, "title": noteText},
        });
      }
    } catch (e) {
      debugPrint("Send voice cheer notice: $e");
    }
    return true;
  }

  // Request Visual Camera Check-In from Donkey Friend
  Future<bool> sendCameraCheckInRequest({
    required String targetUserId,
  }) async {
    final effectiveTargetId = targetUserId.isEmpty ? "friend_donkey" : targetUserId;

    _circleActivities.insert(0, {
      "type": "CAMERA_CHECK_IN_REQ",
      "senderId": _currentUserId,
      "senderName": _currentUserName,
      "message": "📷 $_currentUserName requested a camera photo check-in 📸",
      "timestamp": DateTime.now().toIso8601String(),
    });
    notifyListeners();

    // Real recipients get their system notification from their own device
    // (NotificationRepository); only simulate it locally for demo friends.
    if (effectiveTargetId.startsWith("friend_")) {
      NotificationService().showInstantReminder(
        title: "📷 Photo Check-In Request",
        body: "$_currentUserName requested a quick photo check-in from you 📸",
      );
    }

    try {
      if (!effectiveTargetId.startsWith("friend_")) {
        await _firestore.collection("users").doc(effectiveTargetId).collection("notifications").add({
          "type": "CAMERA_CHECK_IN_REQ",
          "title": "📷 Photo Check-In Request",
          "body": "$_currentUserName wants a quick photo check-in from you 📸",
          "timestamp": DateTime.now().toIso8601String(),
          "isRead": false,
          "dataPayload": {"kind": "photo_request", "senderId": _currentUserId, "senderName": _currentUserName, "title": "Photo check-in"},
        });
      }
    } catch (e) {
      debugPrint("Camera check-in notice: $e");
    }
    return true;
  }

  // Trigger Custom Overlay Screen Popup on Donkey Friend device
  Future<bool> sendCustomOverlayPopup({
    required String targetUserId,
    required String popupTitle,
    required String popupMessage,
  }) async {
    final effectiveTargetId = targetUserId.isEmpty ? "friend_donkey" : targetUserId;

    _circleActivities.insert(0, {
      "type": "OVERLAY_POPUP",
      "senderId": _currentUserId,
      "senderName": _currentUserName,
      "message": "✨ Screen Overlay Sent: \"$popupTitle - $popupMessage\"",
      "timestamp": DateTime.now().toIso8601String(),
    });
    notifyListeners();

    // Real recipients get their system notification from their own device
    // (NotificationRepository); only simulate it locally for demo friends.
    if (effectiveTargetId.startsWith("friend_")) {
      NotificationService().showInstantReminder(
        title: "✨ $popupTitle",
        body: popupMessage,
      );
    }

    try {
      if (!effectiveTargetId.startsWith("friend_")) {
        await _firestore.collection("users").doc(effectiveTargetId).collection("notifications").add({
          "type": "OVERLAY_POPUP",
          "title": "✨ $popupTitle",
          "body": popupMessage,
          "timestamp": DateTime.now().toIso8601String(),
          "isRead": false,
          "dataPayload": {"kind": "popup", "senderId": _currentUserId, "senderName": _currentUserName, "title": popupMessage},
        });
      }
    } catch (e) {
      debugPrint("Overlay popup notice: $e");
    }
    return true;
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
      await _firestore.collection("users").doc(_currentUserId).collection("pairings").doc(partnerUserId).delete();
      await _firestore.collection("users").doc(partnerUserId).collection("pairings").doc(_currentUserId).delete();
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
      "timestamp": DateTime.now().toIso8601String(),
    };

    _circleActivities.insert(0, payload);
    notifyListeners();

    try {
      await _firestore.collection("users").doc(_currentUserId).collection("circleActivities").add(payload);
      for (final p in _activePairings) {
        final partnerId = p.companionUserId == _currentUserId ? p.controllerUserId : (p.companionUserId ?? p.controllerUserId);
        if (partnerId.isNotEmpty && !partnerId.startsWith("friend_")) {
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
      "timestamp": DateTime.now().toIso8601String(),
    };

    _circleActivities.insert(0, payload);
    notifyListeners();

    try {
      await _firestore.collection("users").doc(_currentUserId).collection("circleActivities").add(payload);
      for (final p in _activePairings) {
        final partnerId = p.companionUserId == _currentUserId ? p.controllerUserId : (p.companionUserId ?? p.controllerUserId);
        if (partnerId.isNotEmpty && !partnerId.startsWith("friend_")) {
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
