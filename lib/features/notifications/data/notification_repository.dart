import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:donkey/features/notifications/domain/models/notification_item.dart';

class NotificationRepository extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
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

  void _startFirestoreSync() {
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
