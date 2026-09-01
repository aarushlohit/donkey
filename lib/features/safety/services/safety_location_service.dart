import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

import 'package:url_launcher/url_launcher.dart';

class SafetyLocationService extends ChangeNotifier {
  static final SafetyLocationService _instance = SafetyLocationService._internal();
  factory SafetyLocationService() => _instance;
  SafetyLocationService._internal();

  static Future<void> openInGoogleMaps(double latitude, double longitude) async {
    final uri = Uri.parse("https://www.google.com/maps/search/?api=1&query=$latitude,$longitude");
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint("Open google maps error: $e");
    }
  }

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  StreamSubscription<Position>? _positionSubscription;
  Timer? _sharingTimer;

  bool _isSharing = false;
  Position? _lastKnownPosition;
  DateTime? _sharingExpiresAt;
  DateTime? _lastUpdatedTime;

  bool get isSharing => _isSharing;
  Position? get lastKnownPosition => _lastKnownPosition;
  DateTime? get sharingExpiresAt => _sharingExpiresAt;
  DateTime? get lastUpdatedTime => _lastUpdatedTime;

  Future<bool> checkAndRequestLocationPermission() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return false;
      }

      return true;
    } catch (e) {
      debugPrint("Location permission check error: $e");
      return false;
    }
  }

  Future<bool> startLiveLocationSharing({
    required String userId,
    required String userName,
    int? durationMinutes = 60,
  }) async {
    if (userId.isEmpty || userId == "demo_user") return false;

    final hasPerm = await checkAndRequestLocationPermission();
    if (!hasPerm) return false;

    _isSharing = true;
    if (durationMinutes != null && durationMinutes > 0) {
      _sharingExpiresAt = DateTime.now().add(Duration(minutes: durationMinutes));
      _sharingTimer?.cancel();
      _sharingTimer = Timer(Duration(minutes: durationMinutes), () {
        stopLiveLocationSharing(userId: userId);
      });
    } else {
      _sharingExpiresAt = null;
      _sharingTimer?.cancel();
    }
    notifyListeners();

    try {
      final initialPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      _lastKnownPosition = initialPosition;
      _lastUpdatedTime = DateTime.now();
      await _updateFirestoreLocation(userId, userName, initialPosition, isLive: true);
    } catch (e) {
      debugPrint("Error getting initial position: $e");
    }

    _positionSubscription?.cancel();
    try {
      _positionSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      ).listen((Position position) {
        _lastKnownPosition = position;
        _lastUpdatedTime = DateTime.now();
        _updateFirestoreLocation(userId, userName, position, isLive: true);
        notifyListeners();
      }, onError: (err) {
        debugPrint("Location stream error: $err");
      });
    } catch (e) {
      debugPrint("Failed to start position stream: $e");
    }

    // Log to safety history
    try {
      await _firestore
          .collection("users")
          .doc(userId)
          .collection("safety_history")
          .add({
        "type": "LOCATION_SHARING_STARTED",
        "title": "Live GPS Beacon Started",
        "durationMinutes": durationMinutes ?? -1,
        "timestamp": DateTime.now().toIso8601String(),
      });
    } catch (_) {}

    return true;
  }

  Future<void> stopLiveLocationSharing({required String userId}) async {
    _positionSubscription?.cancel();
    _sharingTimer?.cancel();
    _isSharing = false;
    _sharingExpiresAt = null;
    notifyListeners();

    if (userId.isEmpty || userId == "demo_user") return;

    try {
      await _firestore
          .collection("users")
          .doc(userId)
          .collection("liveLocation")
          .doc("current")
          .set({
        "isLive": false,
        "stoppedAt": FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await _firestore
          .collection("users")
          .doc(userId)
          .collection("safety_history")
          .add({
        "type": "LOCATION_SHARING_STOPPED",
        "title": "Live GPS Beacon Stopped",
        "timestamp": DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint("Error stopping live location: $e");
    }
  }

  Future<void> _updateFirestoreLocation(
    String userId,
    String userName,
    Position position, {
    required bool isLive,
  }) async {
    if (userId.isEmpty || userId == "demo_user") return;

    try {
      await _firestore
          .collection("users")
          .doc(userId)
          .collection("liveLocation")
          .doc("current")
          .set({
        "userId": userId,
        "userName": userName,
        "latitude": position.latitude,
        "longitude": position.longitude,
        "accuracy": position.accuracy,
        "altitude": position.altitude,
        "speed": position.speed,
        "isLive": isLive,
        "updatedAt": FieldValue.serverTimestamp(),
        "expiresAt": _sharingExpiresAt?.toIso8601String(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error updating firestore location: $e");
    }
  }

  Future<bool> sendEmergencySos({
    required String userId,
    required String userName,
    required List<String> partnerIds,
  }) async {
    if (userId.isEmpty || userId == "demo_user") return false;

    Position? pos = _lastKnownPosition;
    if (pos == null) {
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        );
      } catch (_) {}
    }

    final lat = pos?.latitude;
    final lng = pos?.longitude;

    final sosPayload = {
      "type": "EMERGENCY_SOS",
      "senderId": userId,
      "senderName": userName,
      "latitude": lat,
      "longitude": lng,
      "timestamp": FieldValue.serverTimestamp(),
      "message": "🚨 EMERGENCY SOS: $userName triggered a safety beacon! Check in immediately! 🛡️",
    };

    try {
      await _firestore.collection("users").doc(userId).collection("circleActivities").add(sosPayload);

      for (final partnerId in partnerIds) {
        if (partnerId.isNotEmpty && partnerId != userId) {
          await _firestore.collection("users").doc(partnerId).collection("circleActivities").add(sosPayload);
        }
      }

      if (pos != null) {
        await _updateFirestoreLocation(userId, userName, pos, isLive: true);
      }
      return true;
    } catch (e) {
      debugPrint("Error broadcasting Emergency SOS: $e");
      return false;
    }
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _sharingTimer?.cancel();
    super.dispose();
  }
}
