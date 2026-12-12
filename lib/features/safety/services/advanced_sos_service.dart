import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:donkey/features/safety/services/safety_location_service.dart';

enum SosState { idle, countdown, active, resolved }

class AdvancedSosService extends ChangeNotifier {
  static final AdvancedSosService _instance = AdvancedSosService._internal();
  factory AdvancedSosService() => _instance;
  AdvancedSosService._internal() {
    _initShakeDetection();
  }

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  StreamSubscription<UserAccelerometerEvent>? _accelSubscription;

  SosState _state = SosState.idle;
  int _countdownSeconds = 5;
  Timer? _countdownTimer;
  String? _activeSosId;
  DateTime? _activeSosTimestamp;

  bool _isShakeSosEnabled = false;
  bool _isTestingShake = false;
  int _testShakeCount = 0;

  // Shake detection algorithm variables
  final List<DateTime> _shakeTimestamps = [];
  static const double _shakeThreshold = 14.0; // Acceleration magnitude threshold in m/s^2
  static const int _shakesRequired = 3;
  static const Duration _shakeWindow = Duration(milliseconds: 1800);
  DateTime? _lastSosTriggerTime;

  String _ctxUserId = "";
  String _ctxUserName = "Donkey User";
  List<String> _ctxPartnerIds = const [];

  /// Keeps the identity/partners used when SOS fires from the shake gesture.
  void updateContext({
    required String userId,
    required String userName,
    required List<String> partnerIds,
  }) {
    _ctxUserId = userId;
    _ctxUserName = userName;
    _ctxPartnerIds = partnerIds;
  }

  Future<void> resolveCurrent() => resolveSos(
        userId: _ctxUserId,
        userName: _ctxUserName,
        partnerIds: _ctxPartnerIds,
      );

  SosState get state => _state;
  int get countdownSeconds => _countdownSeconds;
  bool get isShakeSosEnabled => _isShakeSosEnabled;
  bool get isTestingShake => _isTestingShake;
  int get testShakeCount => _testShakeCount;
  String? get activeSosId => _activeSosId;
  DateTime? get activeSosTimestamp => _activeSosTimestamp;

  Future<void> _initShakeDetection() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isShakeSosEnabled = prefs.getBool('shake_sos_enabled') ?? false;
      if (_isShakeSosEnabled) {
        _startListeningToSensors();
      }
    } catch (e) {
      debugPrint("Shake SOS init error: $e");
    }
  }

  void _startListeningToSensors() {
    _accelSubscription?.cancel();
    try {
      _accelSubscription = userAccelerometerEventStream().listen((UserAccelerometerEvent event) {
        final double acceleration = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
        if (acceleration > _shakeThreshold) {
          _registerShake();
        }
      }, onError: (e) {
        debugPrint("Accelerometer stream error: $e");
      });
    } catch (e) {
      debugPrint("Failed to listen to accelerometer: $e");
    }
  }

  void _registerShake() {
    final now = DateTime.now();

    if (_lastSosTriggerTime != null && now.difference(_lastSosTriggerTime!) < const Duration(seconds: 10)) {
      return; // Lockout cooldown
    }

    _shakeTimestamps.removeWhere((ts) => now.difference(ts) > _shakeWindow);
    _shakeTimestamps.add(now);

    if (_isTestingShake) {
      _testShakeCount = _shakeTimestamps.length;
      notifyListeners();
      if (_testShakeCount >= _shakesRequired) {
        _shakeTimestamps.clear();
      }
      return;
    }

    if (_isShakeSosEnabled && _shakeTimestamps.length >= _shakesRequired && _state == SosState.idle) {
      _shakeTimestamps.clear();
      _lastSosTriggerTime = now;
      startSosCountdown();
    }
  }

  Future<void> setShakeSosEnabled(bool enabled) async {
    _isShakeSosEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('shake_sos_enabled', enabled);

    if (enabled) {
      _startListeningToSensors();
    } else {
      _accelSubscription?.cancel();
    }
    notifyListeners();
  }

  void startShakeTest() {
    _isTestingShake = true;
    _testShakeCount = 0;
    _shakeTimestamps.clear();
    _startListeningToSensors();
    notifyListeners();
  }

  void stopShakeTest() {
    _isTestingShake = false;
    _testShakeCount = 0;
    if (!_isShakeSosEnabled) {
      _accelSubscription?.cancel();
    }
    notifyListeners();
  }

  void startSosCountdown({
    String? userId,
    String? userName,
    List<String> partnerIds = const [],
  }) {
    if (_state != SosState.idle) return;

    _state = SosState.countdown;
    _countdownSeconds = 5;
    notifyListeners();

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdownSeconds > 1) {
        _countdownSeconds--;
        notifyListeners();
      } else {
        timer.cancel();
        triggerSos(
          userId: userId ?? _ctxUserId,
          userName: userName ?? _ctxUserName,
          partnerIds: partnerIds.isNotEmpty ? partnerIds : _ctxPartnerIds,
        );
      }
    });
  }

  void cancelCountdown() {
    _countdownTimer?.cancel();
    _state = SosState.idle;
    notifyListeners();
  }

  Future<void> triggerSos({
    required String userId,
    required String userName,
    List<String> partnerIds = const [],
  }) async {
    _countdownTimer?.cancel();
    if (userId.isEmpty || userId == "demo_user") {
      _state = SosState.idle;
      notifyListeners();
      return;
    }
    _state = SosState.active;
    final sosId = "sos_${DateTime.now().millisecondsSinceEpoch}";
    _activeSosId = sosId;
    _activeSosTimestamp = DateTime.now();
    notifyListeners();

    try {
      final locService = SafetyLocationService();
      await locService.checkAndRequestLocationPermission();
      final position = await locService.startLiveLocationSharing(
        userId: userId,
        userName: userName,
        durationMinutes: 120, // 2 hours emergency beacon
      );

      final payload = {
        "id": sosId,
        "type": "SOS_ACTIVE",
        "senderId": userId,
        "senderName": userName,
        "status": "ACTIVE",
        "timestamp": FieldValue.serverTimestamp(),
        "hasLocation": position,
        "message": "🚨 EMERGENCY SOS ACTIVATED by $userName! Immediate attention required.",
      };

      // Broadcast to self
      await _firestore
          .collection("users")
          .doc(userId)
          .collection("circleActivities")
          .doc(sosId)
          .set(payload);

      // Broadcast to all Circle members
      for (final partnerId in partnerIds) {
        if (partnerId.isNotEmpty) {
          await _firestore
              .collection("users")
              .doc(partnerId)
              .collection("circleActivities")
              .doc(sosId)
              .set(payload);

          await _firestore
              .collection("users")
              .doc(partnerId)
              .collection("notifications")
              .doc(sosId)
              .set({
            "id": sosId,
            "type": "SOS_ACTIVE",
            "title": "🚨 EMERGENCY SOS: $userName",
            "body": "$userName activated an Emergency SOS Beacon! Tap to view live location.",
            "timestamp": DateTime.now().toIso8601String(),
            "isRead": false,
            "dataPayload": {"kind": "sos", "senderId": userId, "senderName": userName, "refId": sosId, "title": "SOS from $userName"},
            "deepLinkDestination": "donkey://safety/sos?id=$sosId",
          });
        }
      }

      // Log into safety history
      await _firestore
          .collection("users")
          .doc(userId)
          .collection("safety_history")
          .doc(sosId)
          .set({
        "id": sosId,
        "type": "SOS_TRIGGERED",
        "title": "Emergency SOS Triggered",
        "timestamp": DateTime.now().toIso8601String(),
        "resolved": false,
      });
    } catch (e) {
      debugPrint("Trigger SOS error: $e");
    }
  }

  Future<void> resolveSos({
    required String userId,
    required String userName,
    List<String> partnerIds = const [],
  }) async {
    final sosId = _activeSosId ?? "sos_current";
    _state = SosState.resolved;
    unawaited(SafetyLocationService().stopLiveLocationSharing(userId: userId));
    _activeSosId = null;
    notifyListeners();

    try {
      final payload = {
        "status": "RESOLVED",
        "resolvedAt": FieldValue.serverTimestamp(),
        "resolvedBy": userName,
        "message": "✅ SOS resolved by $userName. All is safe now 💙",
      };

      await _firestore
          .collection("users")
          .doc(userId)
          .collection("circleActivities")
          .doc(sosId)
          .update(payload);

      for (final partnerId in partnerIds) {
        if (partnerId.isNotEmpty) {
          await _firestore
              .collection("users")
              .doc(partnerId)
              .collection("circleActivities")
              .doc(sosId)
              .update(payload);

          await _firestore
              .collection("users")
              .doc(partnerId)
              .collection("notifications")
              .add({
            "id": "resolved_${DateTime.now().millisecondsSinceEpoch}",
            "type": "SOS_RESOLVED",
            "title": "✅ SOS Resolved: $userName",
            "body": "$userName has marked the Emergency SOS as resolved and safe.",
            "timestamp": DateTime.now().toIso8601String(),
            "isRead": false,
          });
        }
      }

      // Update safety history
      await _firestore
          .collection("users")
          .doc(userId)
          .collection("safety_history")
          .doc(sosId)
          .update({
        "resolved": true,
        "resolvedAt": DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint("Resolve SOS error: $e");
    } finally {
      Future.delayed(const Duration(seconds: 2), () {
        _state = SosState.idle;
        notifyListeners();
      });
    }
  }

  Future<void> dialEmergencyServices({String number = "112"}) async {
    final uri = Uri.parse("tel:$number");
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (e) {
      debugPrint("Dial emergency error: $e");
    }
  }

  Future<void> dialTrustedContact(String phoneNumber) async {
    if (phoneNumber.isEmpty) return;
    final uri = Uri.parse("tel:$phoneNumber");
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (e) {
      debugPrint("Dial contact error: $e");
    }
  }

  @override
  void dispose() {
    _accelSubscription?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }
}
