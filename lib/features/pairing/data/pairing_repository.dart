import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:donkey/features/pairing/domain/models/pairing_session.dart';
import 'package:donkey/features/pairing/domain/models/remote_permissions.dart';
import 'package:donkey/core/constants/app_constants.dart';

class PairingRepository extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _currentUserId;
  String _currentUserName;
  
  PairingSession? _activeSession;
  List<PairingSession> _activePairings = [];
  RemotePermissions _myPermissions = const RemotePermissions();
  StreamSubscription? _pairingsSubscription;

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
    _currentUserId = userId;
    _currentUserName = userName;
    _activePairings = [];
    _listenToPairings();
  }

  PairingSession? get activeSession => _activeSession;
  List<PairingSession> get activePairings => List.unmodifiable(_activePairings);
  RemotePermissions get myPermissions => _myPermissions;

  void _listenToPairings() {
    if (_currentUserId.isEmpty || _currentUserId == "demo_user") return;
    _pairingsSubscription = _firestore
        .collection("users")
        .doc(_currentUserId)
        .collection("pairings")
        .snapshots()
        .listen((snapshot) {
      _activePairings = snapshot.docs
          .map((doc) => PairingSession.fromMap(doc.data()))
          .toList();
      notifyListeners();
    }, onError: (err) {
      debugPrint("Error listening to pairings: $err");
    });
  }

  // Create a new pairing session (as Controller)
  Future<PairingSession> createPairingSession() async {
    final sessionId = const Uuid().v4();
    final random = Random();
    // 6-digit human-friendly verification code
    final code = (100000 + random.nextInt(900000)).toString();
    final now = DateTime.now();
    final expiresAt = now.add(const Duration(minutes: AppConstants.pairingTokenValidityMinutes));

    final session = PairingSession(
      sessionId: sessionId,
      controllerUserId: _currentUserId,
      controllerName: _currentUserName,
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
    } catch (e) {
      debugPrint("Create pairing session error: $e");
    }

    return session;
  }

  // Accept a pairing session (as Companion)
  Future<bool> acceptPairingSession({
    required String tokenOrSessionId,
    required RemotePermissions permissions,
  }) async {
    try {
      // Find session by sessionId or 6-digit token
      QuerySnapshot query;
      if (tokenOrSessionId.length == 6) {
        query = await _firestore
            .collection("pairingSessions")
            .where("token", isEqualTo: tokenOrSessionId)
            .where("status", isEqualTo: "PENDING")
            .limit(1)
            .get();
      } else {
        query = await _firestore
            .collection("pairingSessions")
            .where("sessionId", isEqualTo: tokenOrSessionId)
            .where("status", isEqualTo: "PENDING")
            .limit(1)
            .get();
      }

      if (query.docs.isEmpty) return false;

      final doc = query.docs.first;
      final sessionData = doc.data() as Map<String, dynamic>;
      final session = PairingSession.fromMap(sessionData);

      if (session.isExpired) return false;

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

      // Save pairing on Companion document
      await _firestore
          .collection("users")
          .doc(_currentUserId)
          .collection("pairings")
          .doc(session.controllerUserId)
          .set(updatedSession.toMap());

      // Save pairing on Controller document as well for bidirectional sync
      await _firestore
          .collection("users")
          .doc(session.controllerUserId)
          .collection("pairings")
          .doc(_currentUserId)
          .set(updatedSession.toMap());

      // Update session document
      await _firestore
          .collection("pairingSessions")
          .doc(session.sessionId)
          .update({
        "status": "ACTIVE",
        "companionUserId": _currentUserId,
        "permissions": permissions.toMap(),
      });

      _myPermissions = permissions;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Accept pairing session error: $e");
      return false;
    }
  }

  Future<void> updatePermissions(String controllerUserId, RemotePermissions newPermissions) async {
    _myPermissions = newPermissions;
    notifyListeners();

    try {
      await _firestore
          .collection("users")
          .doc(_currentUserId)
          .collection("pairings")
          .doc(controllerUserId)
          .update({"permissions": newPermissions.toMap()});
    } catch (e) {
      debugPrint("Update permissions error: $e");
    }
  }

  Future<void> revokePairing(String controllerUserId) async {
    _activePairings.removeWhere((p) => p.controllerUserId == controllerUserId);
    notifyListeners();

    try {
      await _firestore
          .collection("users")
          .doc(_currentUserId)
          .collection("pairings")
          .doc(controllerUserId)
          .delete();
    } catch (e) {
      debugPrint("Revoke pairing error: $e");
    }
  }

  Future<void> broadcastSnoozeActivity({
    required String reminderTitle,
    required int minutes,
    required String currentApp,
    int snoozeCount = 1,
  }) async {
    if (_currentUserId.isEmpty || _currentUserId == "demo_user") return;

    final payload = {
      "type": "SNOOZE_ALERT",
      "senderId": _currentUserId,
      "senderName": _currentUserName,
      "reminderTitle": reminderTitle,
      "currentApp": currentApp,
      "minutes": minutes,
      "snoozeCount": snoozeCount,
      "timestamp": FieldValue.serverTimestamp(),
      "message": "$_currentUserName snoozed '$reminderTitle' ($minutes min) while using $currentApp! 👀🐴",
    };

    try {
      // 1. Post to sender's circle activities
      await _firestore
          .collection("users")
          .doc(_currentUserId)
          .collection("circleActivities")
          .add(payload);

      // 2. Broadcast live event to all active paired partners in circle
      for (final pairing in _activePairings) {
        final partnerId = pairing.controllerUserId == _currentUserId
            ? pairing.companionUserId
            : pairing.controllerUserId;
        if (partnerId != null && partnerId.isNotEmpty && partnerId != _currentUserId) {
          await _firestore
              .collection("users")
              .doc(partnerId)
              .collection("circleActivities")
              .add(payload);
        }
      }
      debugPrint("BROADCASTED SNOOZE ACTIVITY TO DONKEY CIRCLE: app=$currentApp");
    } catch (e) {
      debugPrint("Error broadcasting snooze activity: $e");
    }
  }

  Future<void> broadcastTaskCompletedActivity({
    required String reminderTitle,
  }) async {
    if (_currentUserId.isEmpty || _currentUserId == "demo_user") return;

    final payload = {
      "type": "TASK_COMPLETED",
      "senderId": _currentUserId,
      "senderName": _currentUserName,
      "reminderTitle": reminderTitle,
      "timestamp": FieldValue.serverTimestamp(),
      "message": "$_currentUserName marked '$reminderTitle' complete! 🎉✨",
    };

    try {
      await _firestore
          .collection("users")
          .doc(_currentUserId)
          .collection("circleActivities")
          .add(payload);

      for (final pairing in _activePairings) {
        final partnerId = pairing.controllerUserId == _currentUserId
            ? pairing.companionUserId
            : pairing.controllerUserId;
        if (partnerId != null && partnerId.isNotEmpty && partnerId != _currentUserId) {
          await _firestore
              .collection("users")
              .doc(partnerId)
              .collection("circleActivities")
              .add(payload);
        }
      }
    } catch (e) {
      debugPrint("Error broadcasting completion activity: $e");
    }
  }

  Future<bool> sendRemoteReminderToPartner({
    required String partnerUserId,
    required Map<String, dynamic> taskMap,
    required String reminderTitle,
    required String customMessage,
  }) async {
    try {
      final taskId = taskMap['id'] ?? "remote_${DateTime.now().millisecondsSinceEpoch}";
      // 1. Write task to partner's reminders collection
      await _firestore
          .collection("users")
          .doc(partnerUserId)
          .collection("reminders")
          .doc(taskId)
          .set(taskMap);

      // 2. Post an activity alert to partner's circle feed
      final payload = {
        "type": "REMOTE_REMINDER_SENT",
        "senderId": _currentUserId,
        "senderName": _currentUserName,
        "reminderTitle": reminderTitle,
        "customMessage": customMessage,
        "timestamp": FieldValue.serverTimestamp(),
        "message": "$_currentUserName sent you a new reminder: '$reminderTitle'! 💌🌸",
      };

      await _firestore
          .collection("users")
          .doc(partnerUserId)
          .collection("circleActivities")
          .add(payload);

      await _firestore
          .collection("users")
          .doc(_currentUserId)
          .collection("circleActivities")
          .add({
        "type": "REMOTE_REMINDER_SENT",
        "senderId": _currentUserId,
        "senderName": _currentUserName,
        "reminderTitle": reminderTitle,
        "timestamp": FieldValue.serverTimestamp(),
        "message": "You sent a reminder '$reminderTitle' to your partner! 🚀",
      });

      return true;
    } catch (e) {
      debugPrint("Error sending remote reminder to partner: $e");
      return false;
    }
  }
}
