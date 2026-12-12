import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

/// Takes a photo with the camera (the person must tap the shutter) and shares
/// it with the Circle. Nothing is captured silently.
class PhotoCheckInService {
  static final ImagePicker _picker = ImagePicker();

  /// Returns true when a photo was taken and sent.
  static Future<bool> captureAndSend({
    required String userId,
    required String userName,
    required List<String> recipientIds,
    String? requestRefId,
  }) async {
    try {
      final photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 55,
        maxWidth: 720,
      );
      if (photo == null) return false;
      final b64 = base64Encode(await File(photo.path).readAsBytes());
      final id = 'photo_${DateTime.now().millisecondsSinceEpoch}';
      final db = FirebaseFirestore.instance;
      final payload = {
        'type': 'PHOTO_CHECKIN',
        'id': id,
        'senderId': userId,
        'senderName': userName,
        'imageBase64': b64,
        'requestRef': requestRefId,
        'timestamp': FieldValue.serverTimestamp(),
        'message': '📷 $userName shared a photo check-in 🌸',
      };
      final targets = {userId, ...recipientIds}..removeWhere((e) => e.isEmpty);
      for (final t in targets) {
        await db.collection('users').doc(t).collection('circleActivities').doc(id).set(payload);
      }
      for (final r in recipientIds.where((e) => e.isNotEmpty && e != userId)) {
        await db.collection('users').doc(r).collection('notifications').add({
          'type': 'PHOTO_CHECKIN',
          'title': '📷 Photo from $userName',
          'body': '$userName sent you a photo check-in. Open Circle to see it.',
          'timestamp': DateTime.now().toIso8601String(),
          'isRead': false,
          'dataPayload': {'kind': 'photo', 'senderId': userId, 'senderName': userName, 'refId': id},
        });
      }
      return true;
    } catch (e) {
      debugPrint('Photo check-in error: $e');
      return false;
    }
  }
}
