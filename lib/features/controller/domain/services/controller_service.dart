import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:donkey/features/controller/domain/models/support_message.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/features/pairing/domain/models/paired_device.dart';
import 'package:donkey/features/pairing/domain/models/pairing_session.dart';

class ControllerService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _controllerUserId;
  final String _controllerName;
  final dynamic pairingRepo;

  String? _selectedCompanionId;
  List<TaskModel> _companionTasks = [];
  List<PairedDevice> _companionDevices = [];
  List<SupportMessage> _supportMessages = [];
  PairingSession? _currentPairing;
  bool _isLoading = false;

  StreamSubscription? _tasksSub;
  StreamSubscription? _devicesSub;
  StreamSubscription? _pairingSub;
  StreamSubscription? _messagesSub;

  ControllerService({
    this.pairingRepo,
    String controllerUserId = "demo_user",
    String controllerName = "Companion Controller",
  })  : _controllerUserId = controllerUserId,
        _controllerName = controllerName;

  String? get selectedCompanionId => _selectedCompanionId;
  List<TaskModel> get companionTasks => List.unmodifiable(_companionTasks);
  List<PairedDevice> get companionDevices => List.unmodifiable(_companionDevices);
  List<SupportMessage> get supportMessages => List.unmodifiable(_supportMessages);
  PairingSession? get currentPairing => _currentPairing;
  bool get isLoading => _isLoading;

  bool get canCreateRemoteTasks => _currentPairing?.permissions.canCreateRemoteTasks ?? false;
  bool get canSendReminders => _currentPairing?.permissions.canSendReminders ?? false;
  bool get canSendSupportMessages => _currentPairing?.permissions.canSendSupportMessages ?? false;
  bool get canViewTaskStatus => _currentPairing?.permissions.canViewTaskStatus ?? false;
  bool get canViewDeviceStatus => _currentPairing?.permissions.canViewDeviceStatus ?? false;

  void selectCompanion(String companionUserId) {
    _selectedCompanionId = companionUserId;
    _cancelSubs();
    _startWatchingCompanion(companionUserId);
  }

  void _startWatchingCompanion(String companionUserId) {
    _isLoading = true;
    notifyListeners();

    // 1. Watch Pairing doc to enforce live permissions
    _pairingSub = _firestore
        .collection("users")
        .doc(companionUserId)
        .collection("pairings")
        .doc(_controllerUserId)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        _currentPairing = PairingSession.fromMap(snapshot.data()!);
      } else {
        _currentPairing = null;
      }
      notifyListeners();
    }, onError: (_) {});

    // 2. Watch Companion Tasks
    _tasksSub = _firestore
        .collection("users")
        .doc(companionUserId)
        .collection("tasks")
        .snapshots()
        .listen((snapshot) {
      _companionTasks = snapshot.docs
          .map((d) => TaskModel.fromMap(d.data()))
          .toList();
      _isLoading = false;
      notifyListeners();
    }, onError: (err) {
      debugPrint("Error watching companion tasks: $err");
      _isLoading = false;
      notifyListeners();
    });

    // 3. Watch Companion Devices
    _devicesSub = _firestore
        .collection("users")
        .doc(companionUserId)
        .collection("devices")
        .snapshots()
        .listen((snapshot) {
      _companionDevices = snapshot.docs
          .map((d) => PairedDevice.fromMap(d.data()))
          .toList();
      notifyListeners();
    }, onError: (_) {});

    // 4. Watch Support Messages
    _messagesSub = _firestore
        .collection("users")
        .doc(companionUserId)
        .collection("supportMessages")
        .orderBy("timestamp", descending: true)
        .snapshots()
        .listen((snapshot) {
      _supportMessages = snapshot.docs
          .map((d) => SupportMessage.fromMap(d.data()))
          .toList();
      notifyListeners();
    }, onError: (_) {});
  }

  // Create task remotely (only if permission is granted)
  Future<bool> createRemoteTask(TaskModel task) async {
    if (_selectedCompanionId == null || !canCreateRemoteTasks) {
      return false;
    }

    try {
      final remoteTask = task.copyWith(
        remoteCreated: true,
        createdBy: _controllerUserId,
      );

      await _firestore
          .collection("users")
          .doc(_selectedCompanionId)
          .collection("tasks")
          .doc(remoteTask.id)
          .set(remoteTask.toMap());

      return true;
    } catch (e) {
      debugPrint("Create remote task error: $e");
      return false;
    }
  }

  // Send a reminder nudge (only if permission is granted)
  Future<bool> sendReminderNudge(TaskModel task) async {
    if (_selectedCompanionId == null || !canSendReminders) {
      return false;
    }

    try {
      await _firestore
          .collection("users")
          .doc(_selectedCompanionId)
          .collection("tasks")
          .doc(task.id)
          .update({
        "status": TaskStatus.reminderSent.toDbString(),
        "updatedAt": DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      debugPrint("Send reminder error: $e");
      return false;
    }
  }

  // Send support message
  Future<bool> sendSupportMessage({
    required String message,
    String mascotId = "donkey",
  }) async {
    if (_selectedCompanionId == null || !canSendSupportMessages) {
      return false;
    }

    try {
      final msg = SupportMessage(
        id: const Uuid().v4(),
        companionUserId: _selectedCompanionId!,
        senderId: _controllerUserId,
        senderName: _controllerName,
        message: message,
        mascotId: mascotId,
      );

      await _firestore
          .collection("users")
          .doc(_selectedCompanionId)
          .collection("supportMessages")
          .doc(msg.id)
          .set(msg.toMap());

      return true;
    } catch (e) {
      debugPrint("Send support message error: $e");
      return false;
    }
  }

  void _cancelSubs() {
    _tasksSub?.cancel();
    _devicesSub?.cancel();
    _pairingSub?.cancel();
    _messagesSub?.cancel();
  }

  @override
  void dispose() {
    _cancelSubs();
    super.dispose();
  }
}

extension TaskStatusExt on TaskStatus {
  String toDbString() => name;
}
