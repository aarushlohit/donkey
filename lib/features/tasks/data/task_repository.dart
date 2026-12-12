import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/features/tasks/domain/models/task_event.dart';
import 'package:donkey/core/constants/app_constants.dart';
import 'package:donkey/core/services/notification_service.dart';
import 'package:donkey/core/services/native_alarm_service.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';

class TaskRepository extends ChangeNotifier {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  String _userId;
  final List<TaskModel> _tasks = [];
  final List<TaskEvent> _events = [];
  StreamSubscription? _firestoreSubscription;
  bool _isOnline = false;

  TaskRepository({String userId = "demo_user"}) : _userId = userId {
    _initLocalAndCloud();
  }

  void updateUserId(String newUserId) {
    if (_userId == newUserId) return;
    _firestoreSubscription?.cancel();
    _userId = newUserId;
    _tasks.clear();
    _initLocalAndCloud();
  }

  List<TaskModel> get tasks => List.unmodifiable(_tasks);
  List<TaskEvent> get events => List.unmodifiable(_events);
  bool get isOnline => _isOnline;

  List<TaskModel> get todaysTasks {
    final now = DateTime.now();
    return _tasks.where((t) => t.isDueOnDate(now)).toList()
      ..sort((a, b) {
        final aMin = a.scheduledTime.hour * 60 + a.scheduledTime.minute;
        final bMin = b.scheduledTime.hour * 60 + b.scheduledTime.minute;
        return aMin.compareTo(bMin);
      });
  }

  List<TaskModel> getDueTasksForDate(DateTime date) {
    return _tasks.where((t) => t.isDueOnDate(date)).toList()
      ..sort((a, b) {
        final aMin = a.scheduledTime.hour * 60 + a.scheduledTime.minute;
        final bMin = b.scheduledTime.hour * 60 + b.scheduledTime.minute;
        return aMin.compareTo(bMin);
      });
  }

  List<TaskModel> getUpcomingTasks() {
    final now = DateTime.now();
    return _tasks.where((t) => !t.isCompleted && t.date.isAfter(now)).toList();
  }

  void toggleTaskComplete(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final t = _tasks[index];
      if (t.isCompleted) {
        markPending(id);
      } else {
        markCompleted(id);
      }
    }
  }

  double get completionRate {
    final today = todaysTasks;
    if (today.isEmpty) return 1.0;
    final done = today.where((t) => t.isCompleted).length;
    return done / today.length;
  }

  Future<void> _initLocalAndCloud() async {
    await _loadFromLocalStorage();
    _startFirestoreSync();
  }

  Future<void> _loadFromLocalStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString("${AppConstants.keyTasksCache}_$_userId");
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final List list = jsonDecode(jsonStr);
        _tasks.clear();
        _tasks.addAll(list.map((m) => TaskModel.fromMap(m)).toList());
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Local storage load error: $e");
    }
  }

  Future<void> _saveToLocalStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = _tasks.map((t) => t.toMap()).toList();
      await prefs.setString("${AppConstants.keyTasksCache}_$_userId", jsonEncode(list));
    } catch (e) {
      debugPrint("Local storage save error: $e");
    }
  }

  void _startFirestoreSync() {
    if (_userId.isEmpty || _userId == "demo_user" || _userId.startsWith("local_user_") || _userId == "offline_user") {
      return;
    }
    try {
      _firestoreSubscription = _firestore
          .collection("users")
          .doc(_userId)
          .collection("reminders")
          .snapshots()
          .listen((snapshot) {
        _isOnline = true;
        bool hasChanges = false;

        for (final doc in snapshot.docs) {
          final data = doc.data();
          final cloudTask = TaskModel.fromMap(data);
          final index = _tasks.indexWhere((t) => t.id == cloudTask.id);

          if (index == -1) {
            _tasks.add(cloudTask);
            NotificationService().scheduleTaskReminder(cloudTask);
            hasChanges = true;
          } else {
            // Conflict resolution: prefer the newest updatedAt
            if (cloudTask.updatedAt.isAfter(_tasks[index].updatedAt)) {
              _tasks[index] = cloudTask;
              NotificationService().scheduleTaskReminder(cloudTask);
              hasChanges = true;
            }
          }
        }

        // Handle deletions in cloud
        final cloudIds = snapshot.docs.map((d) => d.id).toSet();
        _tasks.removeWhere((t) {
          if (t.id.isNotEmpty && !cloudIds.contains(t.id) && _isOnline) {
            NotificationService().cancelTaskReminder(t.id);
            hasChanges = true;
            return true;
          }
          return false;
        });

        if (hasChanges) {
          _saveToLocalStorage();
          notifyListeners();
        }
      }, onError: (err) {
        _isOnline = false;
        notifyListeners();
      });
    } catch (e) {
      _isOnline = false;
    }
  }

  Future<void> addTask(TaskModel task) async => createTask(task);

  Future<void> createTask(TaskModel task) async {
    _tasks.add(task);
    _saveToLocalStorage();
    notifyListeners();

    // Schedule local notification alarm
    NotificationService().scheduleTaskReminder(task);

    // Log event
    _logEvent("TASK_CREATED", task.id, {"title": task.title});

    // Cloud push
    try {
      await _firestore
          .collection("users")
          .doc(_userId)
          .collection("reminders")
          .doc(task.id)
          .set(task.toMap());
    } catch (e) {
      debugPrint("Failed to sync created task to cloud: $e");
    }
  }

  Future<void> updateTask(TaskModel task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      _saveToLocalStorage();
      notifyListeners();

      // Update scheduled alarm
      NotificationService().scheduleTaskReminder(task);

      _logEvent("TASK_UPDATED", task.id, {"title": task.title});

      try {
        await _firestore
            .collection("users")
            .doc(_userId)
            .collection("reminders")
            .doc(task.id)
            .set(task.toMap());
      } catch (e) {
        debugPrint("Failed to sync update to cloud: $e");
      }
    }
  }

  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((t) => t.id == taskId);
    _saveToLocalStorage();
    notifyListeners();

    // Cancel alarm
    NotificationService().cancelTaskReminder(taskId);

    _logEvent("TASK_DELETED", taskId, {});

    try {
      await _firestore
          .collection("users")
          .doc(_userId)
          .collection("reminders")
          .doc(taskId)
          .delete();
    } catch (e) {
      debugPrint("Failed to delete task in cloud: $e");
    }
  }

  Future<void> markTaskCompleted(String taskId, {PairingRepository? pairingRepo}) async => markCompleted(taskId, pairingRepo: pairingRepo);
  Future<void> markTaskDone(String taskId, {PairingRepository? pairingRepo}) async => markCompleted(taskId, pairingRepo: pairingRepo);

  Future<void> markPending(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final updated = _tasks[index].copyWith(
        status: TaskStatus.pending,
      );
      _tasks[index] = updated;
      _saveToLocalStorage();
      notifyListeners();

      NotificationService().scheduleTaskReminder(updated);
      _logEvent("TASK_PENDING", taskId, {"title": updated.title});

      try {
        await _firestore
            .collection("users")
            .doc(_userId)
            .collection("reminders")
            .doc(taskId)
            .set(updated.toMap());
      } catch (e) {
        debugPrint("Cloud sync error: $e");
      }
    }
  }

  Future<void> markCompleted(String taskId, {PairingRepository? pairingRepo}) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final updated = _tasks[index].copyWith(
        status: TaskStatus.completed,
        completedAt: DateTime.now(),
      );
      _tasks[index] = updated;
      _saveToLocalStorage();
      notifyListeners();

      // Cancel ongoing alarm and stop native sound
      await NotificationService().cancelTaskReminder(taskId);
      await NativeAlarmService().stopAlarmSound();
      if (updated.scheduleType != ScheduleType.once) {
        // Recurring reminders must ring again at their next occurrence.
        await NotificationService().scheduleTaskReminder(updated);
      }
      _logEvent("TASK_COMPLETED", taskId, {"title": updated.title});

      if (pairingRepo != null) {
        await pairingRepo.broadcastTaskCompletedActivity(
          reminderTitle: updated.title,
        );
      }

      try {
        await _firestore
            .collection("users")
            .doc(_userId)
            .collection("reminders")
            .doc(taskId)
            .set(updated.toMap());
      } catch (e) {
        debugPrint("Cloud sync error: $e");
      }
    }
  }

  Future<void> snoozeTask(String taskId, {int minutes = AppConstants.defaultSnoozeMinutes, PairingRepository? pairingRepo}) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final current = _tasks[index];
      final snoozeTime = DateTime.now().add(Duration(minutes: minutes));
      final updated = current.copyWith(
        status: TaskStatus.snoozed,
        snoozedUntil: snoozeTime,
        snoozeCount: current.snoozeCount + 1,
      );
      _tasks[index] = updated;
      _saveToLocalStorage();
      notifyListeners();

      // Stop ringing native sound immediately
      await NativeAlarmService().stopAlarmSound();

      // Schedule next snoozed alarm
      NotificationService().scheduleTaskReminder(updated);
      _logEvent("TASK_SNOOZED", taskId, {"snoozedUntil": snoozeTime.toIso8601String(), "minutes": minutes});

      // Detect current foreground app and broadcast to Donkey Circle!
      try {
        final currentApp = await NativeAlarmService().getForegroundApp();
        if (pairingRepo != null) {
          await pairingRepo.broadcastSnoozeActivity(
            reminderTitle: updated.title,
            minutes: minutes,
            currentApp: currentApp,
            snoozeCount: updated.snoozeCount,
          );
        }
      } catch (e) {
        debugPrint("Error broadcasting snooze to circle: $e");
      }

      try {
        await _firestore
            .collection("users")
            .doc(_userId)
            .collection("reminders")
            .doc(taskId)
            .set(updated.toMap());
      } catch (e) {
        debugPrint("Cloud sync error: $e");
      }
    }
  }

  Future<void> skipTask(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final updated = _tasks[index].copyWith(status: TaskStatus.skipped);
      _tasks[index] = updated;
      _saveToLocalStorage();
      notifyListeners();

      _logEvent("TASK_SKIPPED", taskId, {});

      try {
        await _firestore
            .collection("users")
            .doc(_userId)
            .collection("tasks")
            .doc(taskId)
            .set(updated.toMap());
      } catch (e) {
        debugPrint("Cloud sync error: $e");
      }
    }
  }

  void _logEvent(String type, String taskId, Map<String, dynamic> meta) {
    final event = TaskEvent(
      id: const Uuid().v4(),
      taskId: taskId,
      ownerId: _userId,
      type: type,
      timestamp: DateTime.now(),
      metadata: meta,
    );
    _events.insert(0, event);

    if (_userId.isNotEmpty) {
      _firestore
          .collection("users")
          .doc(_userId)
          .collection("taskEvents")
          .doc(event.id)
          .set(event.toMap())
          .catchError((_) {});
    }
  }

  @override
  void dispose() {
    _firestoreSubscription?.cancel();
    super.dispose();
  }
}
