import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DeviceStatusService extends ChangeNotifier {
  static final DeviceStatusService _instance = DeviceStatusService._internal();
  factory DeviceStatusService() => _instance;
  DeviceStatusService._internal() {
    _initBattery();
  }

  final Battery _battery = Battery();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int _batteryLevel = 100;
  BatteryState _batteryState = BatteryState.unknown;
  StreamSubscription<BatteryState>? _batterySubscription;
  Timer? _statusSyncTimer;
  String? _currentUserId;

  int get batteryLevel => _batteryLevel;
  BatteryState get batteryState => _batteryState;
  bool get isCharging => _batteryState == BatteryState.charging || _batteryState == BatteryState.full;

  Future<void> _initBattery() async {
    try {
      _batteryLevel = await _battery.batteryLevel;
      _batteryState = await _battery.batteryState;
      _batterySubscription = _battery.onBatteryStateChanged.listen((state) async {
        _batteryState = state;
        try {
          _batteryLevel = await _battery.batteryLevel;
        } catch (_) {}
        notifyListeners();
        _syncToFirestore();
      });
    } catch (e) {
      debugPrint("Device status battery init error: $e");
    }
  }

  void startSyncing(String userId) {
    if (_currentUserId == userId) return;
    _currentUserId = userId;
    _statusSyncTimer?.cancel();
    _syncToFirestore();

    // Sync every 5 minutes
    _statusSyncTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      _syncToFirestore();
    });
  }

  void stopSyncing() {
    _statusSyncTimer?.cancel();
    _currentUserId = null;
  }

  Future<void> _syncToFirestore() async {
    if (_currentUserId == null || _currentUserId!.isEmpty || _currentUserId == "demo_user") return;

    try {
      _batteryLevel = await _battery.batteryLevel;
    } catch (_) {}

    try {
      await _firestore
          .collection("users")
          .doc(_currentUserId)
          .collection("deviceStatus")
          .doc("current")
          .set({
        "batteryLevel": _batteryLevel,
        "isCharging": isCharging,
        "isOnline": true,
        "lastActive": FieldValue.serverTimestamp(),
        "updatedAt": DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Device status sync error: $e");
    }
  }

  @override
  void dispose() {
    _batterySubscription?.cancel();
    _statusSyncTimer?.cancel();
    super.dispose();
  }
}
