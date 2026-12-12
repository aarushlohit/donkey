import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:donkey/features/notifications/domain/models/notification_item.dart';
import 'package:flutter/widgets.dart';
import 'package:donkey/core/services/notification_actions.dart';
import 'package:donkey/core/services/notification_service.dart';

class NotificationRepository extends ChangeNotifier {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  String _userId;
  final List<NotificationItem> _notifications = [];
  StreamSubscription? _subscription;
  bool _isOnline = false;

  NotificationRepository({String userId = "demo_user"}) : _userId = userId {
    _initLocalAndCloud();
  }

  void updateUserId(String newUserId) {
    if (_userId == newUserId) return;
    _subscription?.cancel();
    _userId = newUserId;
    _notifications.clear();
    _initLocalAndCloud();
  }

  List<NotificationItem> get notifications => List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  bool get isOnline => _isOnline;

  Future<void> _initLocalAndCloud() async {
    await _loadFromLocal();
    _startFirestoreSync();
  }

  Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString("notifications_cache_$_userId");
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final List list = jsonDecode(jsonStr);
        _notifications.clear();
        _notifications.addAll(list.map((m) => NotificationItem.fromMap(m)).toList());
        _sortNotifications();
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Local notifications load error: $e");
    }
  }

  Future<void> _saveToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = _notifications.map((n) => n.toMap()).toList();
      await prefs.setString("notifications_cache_$_userId", jsonEncode(list));
    } catch (e) {
      debugPrint("Local notifications save error: $e");
    }
  }

  void _sortNotifications() {
    _notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  static String _kindOf(NotificationItem item) {
    final k = item.dataPayload?['kind'] as String?;
    if (k != null) return k;
    switch (item.type) {
      case NotificationType.sosActive:
        return NotificationKind.sos;
      case NotificationType.circleCustomReminder:
        return NotificationKind.reminder;
      case NotificationType.circleUrgentAlert:
        return NotificationKind.urgent;
      case NotificationType.voiceCheer:
        return NotificationKind.voice;
      case NotificationType.photoCheckin:
        return NotificationKind.photo;
      default:
        return 'info';
    }
  }

  /// High-priority messages take over the screen when the app is open and
  /// become full-screen notifications otherwise.
  void _announce(NotificationItem item, String docId) {
    final kind = _kindOf(item);
    final data = <String, dynamic>{
      ...?item.dataPayload,
      'kind': kind,
      'refId': item.dataPayload?['refId'] ?? docId,
      'notifTitle': item.title,
      'notifBody': item.body,
      'title': item.dataPayload?['title'] ?? item.body,
    };
    final state = WidgetsBinding.instance.lifecycleState;
    final inForeground = state == null || state == AppLifecycleState.resumed || state == AppLifecycleState.inactive;
    debugPrint("ANNOUNCE kind=$kind lifecycle=$state foreground=$inForeground");
    const overlayKinds = {
      NotificationKind.urgent,
      NotificationKind.popup,
      NotificationKind.photoRequest,
      NotificationKind.sos,
    };
    if (inForeground && overlayKinds.contains(kind) && NotificationService().onShowPopup != null) {
      NotificationService().onShowPopup!(data);
      return;
    }
    NotificationService().showInstantReminder(
      title: item.title,
      body: item.body,
      kind: kind,
      taskId: kind == NotificationKind.reminder ? data['refId'] as String? : null,
      data: data,
    );
  }

  bool _firstSnapshotHandled = false;
  final Set<String> _alreadyAnnounced = {};
  DateTime _listenStartedAt = DateTime.now();

  void _startFirestoreSync() {
    _firstSnapshotHandled = false;
    _alreadyAnnounced.clear();
    _listenStartedAt = DateTime.now();
    if (_userId.isEmpty || _userId == "demo_user" || _userId.startsWith("local_user_") || _userId == "offline_user") {
      return;
    }

    try {
      _subscription = _firestore
          .collection("users")
          .doc(_userId)
          .collection("notifications")
          .snapshots()
          .listen((snapshot) {
        _isOnline = true;
        // Show a system notification for items that arrive while the app runs
        // (not for the backlog loaded on the first snapshot).
        if (_firstSnapshotHandled) {
          for (final change in snapshot.docChanges) {
            if (change.type != DocumentChangeType.added) continue;
            final item = NotificationItem.fromMap(change.doc.data() ?? {}, docId: change.doc.id);
            if (item.isRead) continue;
            // Backlog delivered late (cache/server sync) is not "new".
            if (item.timestamp.isBefore(_listenStartedAt.subtract(const Duration(seconds: 30)))) continue;
            if (!_alreadyAnnounced.add(change.doc.id)) continue;
            _announce(item, change.doc.id);
          }
        }
        _firstSnapshotHandled = true;
        _notifications.clear();
        for (final doc in snapshot.docs) {
          final data = doc.data();
          _notifications.add(NotificationItem.fromMap(data, docId: doc.id));
        }
        _sortNotifications();
        _saveToLocal();
        notifyListeners();
      }, onError: (err) {
        debugPrint("Firestore notifications listen error: $err");
        _isOnline = false;
        notifyListeners();
      });
    } catch (e) {
      _isOnline = false;
    }
  }

  Future<void> postNotification(NotificationItem item) async {
    final newItem = item.id.isEmpty
        ? item.copyWith(id: const Uuid().v4())
        : item;

    _notifications.removeWhere((n) => n.id == newItem.id);
    _notifications.insert(0, newItem);
    _sortNotifications();
    _saveToLocal();
    notifyListeners();

    if (_userId.isNotEmpty && _userId != "demo_user" && !_userId.startsWith("local_user_")) {
      try {
        await _firestore
            .collection("users")
            .doc(_userId)
            .collection("notifications")
            .doc(newItem.id)
            .set(newItem.toMap(), SetOptions(merge: true));
      } catch (e) {
        debugPrint("Post notification error: $e");
      }
    }
  }

  Future<void> postNotificationToUser({
    required String targetUserId,
    required NotificationItem item,
  }) async {
    if (targetUserId.isEmpty) return;
    final noteId = item.id.isEmpty ? const Uuid().v4() : item.id;
    final itemToSend = item.copyWith(id: noteId);

    try {
      await _firestore
          .collection("users")
          .doc(targetUserId)
          .collection("notifications")
          .doc(noteId)
          .set(itemToSend.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint("Post notification to user error: $e");
    }
  }

  Future<void> markAsRead(String id) async {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      _saveToLocal();
      notifyListeners();

      if (_userId.isNotEmpty && _userId != "demo_user") {
        try {
          await _firestore
              .collection("users")
              .doc(_userId)
              .collection("notifications")
              .doc(id)
              .update({'isRead': true});
        } catch (e) {
          debugPrint("Mark read error: $e");
        }
      }
    }
  }

  Future<void> markAllAsRead() async {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    _saveToLocal();
    notifyListeners();

    if (_userId.isNotEmpty && _userId != "demo_user") {
      try {
        final batch = _firestore.batch();
        final docs = await _firestore
            .collection("users")
            .doc(_userId)
            .collection("notifications")
            .where('isRead', isEqualTo: false)
            .get();

        for (final doc in docs.docs) {
          batch.update(doc.reference, {'isRead': true});
        }
        await batch.commit();
      } catch (e) {
        debugPrint("Mark all read error: $e");
      }
    }
  }

  Future<void> deleteNotification(String id) async {
    _notifications.removeWhere((n) => n.id == id);
    _saveToLocal();
    notifyListeners();

    if (_userId.isNotEmpty && _userId != "demo_user") {
      try {
        await _firestore
            .collection("users")
            .doc(_userId)
            .collection("notifications")
            .doc(id)
            .delete();
      } catch (e) {
        debugPrint("Delete notification error: $e");
      }
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
