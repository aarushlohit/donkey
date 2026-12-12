import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';

class VoiceCareService extends ChangeNotifier {
  static final VoiceCareService _instance = VoiceCareService._internal();
  factory VoiceCareService() => _instance;
  VoiceCareService._internal();

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  AudioRecorder? _audioRecorder;
  AudioPlayer? _audioPlayer;

  bool _isRecording = false;
  bool _isPlaying = false;
  String? _currentPlayingId;

  bool get isRecording => _isRecording;
  bool get isPlaying => _isPlaying;
  String? get currentPlayingId => _currentPlayingId;

  AudioRecorder _getRecorder() {
    _audioRecorder ??= AudioRecorder();
    return _audioRecorder!;
  }

  AudioPlayer _getPlayer() {
    if (_audioPlayer == null) {
      _audioPlayer = AudioPlayer();
      _audioPlayer!.onPlayerComplete.listen((_) {
        _isPlaying = false;
        _currentPlayingId = null;
        notifyListeners();
      });
    }
    return _audioPlayer!;
  }

  Future<bool> startRecording() async {
    try {
      final recorder = _getRecorder();
      if (await recorder.hasPermission()) {
        final dir = await getTemporaryDirectory();
        final filePath = '${dir.path}/voice_cheer_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await recorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: filePath,
        );
        _isRecording = true;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Voice recording start error: $e");
      _isRecording = false;
      notifyListeners();
      return false;
    }
  }

  Future<String?> stopRecording() async {
    try {
      final recorder = _getRecorder();
      final path = await recorder.stop();
      _isRecording = false;
      notifyListeners();

      if (path != null && File(path).existsSync()) {
        final bytes = await File(path).readAsBytes();
        return base64Encode(bytes);
      }
      return null;
    } catch (e) {
      debugPrint("Voice recording stop error: $e");
      _isRecording = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> sendVoiceCheer({
    required String senderId,
    required String senderName,
    required String partnerUserId,
    required String audioBase64,
    required int durationSeconds,
    String? cheerTitle,
  }) async {
    if (senderId.isEmpty || partnerUserId.isEmpty) return false;

    final noteId = "voice_${DateTime.now().millisecondsSinceEpoch}";
    final payload = {
      "type": "VOICE_CHEER",
      "id": noteId,
      "senderId": senderId,
      "senderName": senderName,
      "audioBase64": audioBase64,
      "durationSeconds": durationSeconds,
      "timestamp": FieldValue.serverTimestamp(),
      "message": "🎙️ $senderName sent you a Voice Cheer message! Tap to listen 🌸",
    };

    try {
      await _firestore.collection("users").doc(partnerUserId).collection("circleActivities").doc(noteId).set(payload);
      await _firestore.collection("users").doc(senderId).collection("circleActivities").doc(noteId).set(payload);
      await _firestore.collection("users").doc(partnerUserId).collection("notifications").doc(noteId).set({
        "id": noteId,
        "type": "VOICE_CHEER",
        "title": "🎙️ Voice Note: $senderName",
        "body": "$senderName sent you a Voice Cheer message! 🌸",
        "timestamp": DateTime.now().toIso8601String(),
        "isRead": false,
      });
      return true;
    } catch (e) {
      debugPrint("Error sending voice cheer: $e");
      return false;
    }
  }

  Future<void> playAudioBase64(String id, String audioBase64) async {
    try {
      final player = _getPlayer();
      await player.stop();
      final bytes = base64Decode(audioBase64);
      final dir = await getTemporaryDirectory();
      final tempFile = File('${dir.path}/temp_play_$id.m4a');
      await tempFile.writeAsBytes(bytes);

      _currentPlayingId = id;
      _isPlaying = true;
      notifyListeners();

      await player.play(DeviceFileSource(tempFile.path));
    } catch (e) {
      debugPrint("Play audio error: $e");
      _isPlaying = false;
      _currentPlayingId = null;
      notifyListeners();
    }
  }

  Future<void> stopPlayback() async {
    try {
      await _audioPlayer?.stop();
    } catch (_) {}
    _isPlaying = false;
    _currentPlayingId = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _audioRecorder?.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }
}
