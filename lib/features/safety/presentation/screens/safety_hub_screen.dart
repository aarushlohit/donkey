import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';
import 'package:donkey/features/safety/services/safety_location_service.dart';
import 'package:donkey/features/safety/services/voice_care_service.dart';
import 'package:donkey/features/safety/services/advanced_sos_service.dart';
import 'package:donkey/features/safety/services/device_status_service.dart';
import 'package:donkey/features/safety/presentation/screens/live_safety_map_screen.dart';
import 'package:donkey/features/safety/presentation/screens/safety_permissions_screen.dart';
import 'package:donkey/features/safety/presentation/screens/safety_history_screen.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class SafetyHubScreen extends StatefulWidget {
  const SafetyHubScreen({super.key});

  @override
  State<SafetyHubScreen> createState() => _SafetyHubScreenState();
}

class _SafetyHubScreenState extends State<SafetyHubScreen> {
  final ImagePicker _picker = ImagePicker();
  int _selectedDurationMinutes = 60;
  bool _isTakingPhoto = false;

  @override
  Widget build(BuildContext context) {
    final authRepo = context.watch<AuthRepository>();
    final pairingRepo = context.watch<PairingRepository>();
    final locationService = context.watch<SafetyLocationService>();
    final voiceService = context.watch<VoiceCareService>();
    final sosService = context.watch<AdvancedSosService>();
    final deviceService = context.watch<DeviceStatusService>();

    final user = authRepo.currentUser;
    final userId = user?.id ?? "demo_user";
    final userName = user?.displayName ?? "Donkey User";
    final liveConnections = pairingRepo.activePairings;

    final partnerUserId = liveConnections.isNotEmpty
        ? (liveConnections.first.companionUserId == userId
            ? liveConnections.first.controllerUserId
            : (liveConnections.first.companionUserId ?? liveConnections.first.controllerUserId))
        : null;
    final partnerName = liveConnections.isNotEmpty
        ? (liveConnections.first.controllerName.isNotEmpty ? liveConnections.first.controllerName : "Circle Partner")
        : "Partner";

    final isLocationSharing = locationService.isSharing;
    final isRecordingVoice = voiceService.isRecording;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: AppColors.warmBrown, size: 18),
          ),
        ),
        title: Text(
          "Safety & Care Hub 🛡️",
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.warmBrown,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded, color: AppColors.warmBrown),
            tooltip: "Safety History",
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SafetyHistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Top Summary Card ──
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE8F5E9), Color(0xFFF1F8E9)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: const Color(0xFFC8E6C9), width: 1.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A2E7D32),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Text("🏡", style: TextStyle(fontSize: 28)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Care, Safety & Check-ins",
                            style: GoogleFonts.fredoka(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1B5E20),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Share live GPS, voice walkie-talkie notes, safety photos, and emergency alerts with your Donkey Circle.",
                            style: GoogleFonts.quicksand(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF2E7D32),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Quick Action: "I'm Safe 💙" Check-in ──
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: const Color(0xFFD0E2F7), width: 1.3),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x084A3728),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFFEAF4FF),
                        shape: BoxShape.circle,
                      ),
                      child: const Text("💙", style: TextStyle(fontSize: 20)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Quick Safety Check-In",
                            style: GoogleFonts.fredoka(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textDark),
                          ),
                          Text(
                            "Let your Donkey Circle know you're okay",
                            style: GoogleFonts.quicksand(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.warmBrownLight),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.donkeyBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      onPressed: () async {
                        final payload = {
                          "type": "SAFETY_CHECKIN",
                          "senderId": userId,
                          "senderName": userName,
                          "timestamp": FieldValue.serverTimestamp(),
                          "message": "🌸 $userName checked in: \"I'm Safe & doing well! 💙\"",
                        };
                        try {
                          await FirebaseFirestore.instance.collection("users").doc(userId).collection("circleActivities").add(payload);
                          if (partnerUserId != null) {
                            await FirebaseFirestore.instance.collection("users").doc(partnerUserId).collection("circleActivities").add(payload);
                          }
                          await FirebaseFirestore.instance.collection("users").doc(userId).collection("safety_history").add({
                            "type": "CHECKIN",
                            "title": "I'm Safe Check-In Posted",
                            "timestamp": DateTime.now().toIso8601String(),
                          });
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Posted \"I'm Safe 💙\" check-in to your Circle!"), backgroundColor: Color(0xFF2E7D32)),
                            );
                          }
                        } catch (e) {
                          debugPrint("Safety check-in error: $e");
                        }
                      },
                      child: Text("I'm Safe 💙", style: GoogleFonts.fredoka(fontSize: 12.5, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── 1. LIVE LOCATION BEACON CARD ──
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(
                    color: isLocationSharing ? const Color(0xFF81C784) : AppColors.borderSoft,
                    width: 1.3,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x084A3728),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isLocationSharing ? const Color(0xFFE8F5E9) : const Color(0xFFF5F5F5),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            isLocationSharing ? "🛰️" : "📍",
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Live Location Sharing",
                                style: GoogleFonts.fredoka(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Text(
                                isLocationSharing ? "Active live GPS broadcast" : "Share real-time GPS with Circle",
                                style: GoogleFonts.quicksand(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isLocationSharing ? const Color(0xFF2E7D32) : AppColors.warmBrownLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: isLocationSharing,
                          activeThumbColor: const Color(0xFF2E7D32),
                          onChanged: (val) async {
                            if (val) {
                              final ok = await locationService.startLiveLocationSharing(
                                userId: userId,
                                userName: userName,
                                durationMinutes: _selectedDurationMinutes,
                              );
                              if (!ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Location permission is needed to share GPS beacon."),
                                  ),
                                );
                              }
                            } else {
                              await locationService.stopLiveLocationSharing(userId: userId);
                            }
                          },
                        ),
                      ],
                    ),
                    if (isLocationSharing) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(AppRadius.r16),
                          border: Border.all(color: const Color(0xFFC8E6C9)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.radar_rounded, color: Color(0xFF2E7D32), size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Sharing live GPS with $partnerName (${_selectedDurationMinutes}m)",
                                style: GoogleFonts.quicksand(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1B5E20),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 14),
                      Text(
                        "Duration preset:",
                        style: GoogleFonts.quicksand(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.warmBrownLight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [15, 60, 120, 240].map((mins) {
                          final isSel = _selectedDurationMinutes == mins;
                          final label = mins >= 60 ? "${mins ~/ 60}h" : "${mins}m";
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedDurationMinutes = mins),
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSel ? AppColors.donkeyBlueLight : Colors.white,
                                  borderRadius: BorderRadius.circular(AppRadius.pill),
                                  border: Border.all(
                                    color: isSel ? AppColors.donkeyBlue : AppColors.borderSoft,
                                    width: 1.2,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    label,
                                    style: GoogleFonts.quicksand(
                                      fontSize: 12.5,
                                      fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                                      color: isSel ? AppColors.donkeyBlueDark : AppColors.warmBrown,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── 2. PARTNER RADAR SHORTCUT ──
              if (partnerUserId != null) ...[
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => LiveSafetyMapScreen(
                          partnerUserId: partnerUserId,
                          partnerName: partnerName,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE3F2FD), Color(0xFFEDE7F6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.r24),
                      border: Border.all(color: const Color(0xFFBBDEFB), width: 1.2),
                    ),
                    child: Row(
                      children: [
                        const Text("🛰️", style: TextStyle(fontSize: 26)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Partner Live Radar",
                                style: GoogleFonts.fredoka(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1565C0),
                                ),
                              ),
                              Text(
                                "View $partnerName's live location on map",
                                style: GoogleFonts.quicksand(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1E88E5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF1565C0)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // ── 3. 3-SHAKE PHYSICAL SOS SETTINGS & TEST CARD ──
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.borderSoft, width: 1.3),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x084A3728),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFEBEE),
                            shape: BoxShape.circle,
                          ),
                          child: const Text("📳", style: TextStyle(fontSize: 20)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "3-Shake Physical SOS",
                                style: GoogleFonts.fredoka(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Text(
                                "Shake phone 3 times to trigger panic alert",
                                style: GoogleFonts.quicksand(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.warmBrownLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: sosService.isShakeSosEnabled,
                          activeThumbColor: const Color(0xFFC62828),
                          onChanged: (val) async {
                            await sosService.setShakeSosEnabled(val);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: Icon(
                              sosService.isTestingShake ? Icons.stop_circle_outlined : Icons.sensors_rounded,
                              size: 16,
                              color: AppColors.donkeyBlueDark,
                            ),
                            label: Text(
                              sosService.isTestingShake
                                  ? "Testing (${sosService.testShakeCount}/3 Shakes)"
                                  : "Test Shake Sensor",
                              style: GoogleFonts.fredoka(fontSize: 12.5, fontWeight: FontWeight.w700),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.donkeyBlueDark,
                              side: const BorderSide(color: AppColors.donkeyBlue),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                            onPressed: () {
                              if (sosService.isTestingShake) {
                                sosService.stopShakeTest();
                              } else {
                                sosService.startShakeTest();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Shake test active! Firmly shake phone 3 times 📳")),
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── 4. VOICE WALKIE-TALKIE CARE NOTE ──
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.borderSoft, width: 1.3),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x084A3728),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF3E5F5),
                            shape: BoxShape.circle,
                          ),
                          child: const Text("🎙️", style: TextStyle(fontSize: 20)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Voice Walkie-Talkie & Cheer",
                                style: GoogleFonts.fredoka(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Text(
                                isRecordingVoice ? "Recording audio clip... 🎤" : "Send quick voice notes to Circle",
                                style: GoogleFonts.quicksand(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isRecordingVoice ? const Color(0xFFC62828) : AppColors.warmBrownLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onLongPressStart: (_) async {
                        await voiceService.startRecording();
                      },
                      onLongPressEnd: (_) async {
                        final audioBase64 = await voiceService.stopRecording();
                        if (audioBase64 != null && partnerUserId != null) {
                          await voiceService.sendVoiceCheer(
                            senderId: userId,
                            senderName: userName,
                            partnerUserId: partnerUserId,
                            audioBase64: audioBase64,
                            durationSeconds: 5,
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Voice note sent to Donkey Circle! 🎙️🌸"),
                                backgroundColor: Color(0xFF2E7D32),
                              ),
                            );
                          }
                        } else if (context.mounted && partnerUserId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Connect with a friend in Circle first to send voice notes! 🌸"),
                            ),
                          );
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: isRecordingVoice ? const Color(0xFFFFCDD2) : AppColors.donkeyBlueLight,
                          borderRadius: BorderRadius.circular(AppRadius.r20),
                          border: Border.all(
                            color: isRecordingVoice ? const Color(0xFFEF5350) : AppColors.donkeyBlue,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isRecordingVoice ? Icons.mic : Icons.mic_none_rounded,
                              color: isRecordingVoice ? const Color(0xFFC62828) : AppColors.donkeyBlueDark,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isRecordingVoice ? "RELEASE TO SEND VOICE NOTE" : "HOLD TO SPEAK VOICE CHEER",
                              style: GoogleFonts.fredoka(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isRecordingVoice ? const Color(0xFFC62828) : AppColors.donkeyBlueDark,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── 5. CAMERA SAFETY CHECK-IN ──
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.borderSoft, width: 1.3),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x084A3728),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFF3E0),
                        shape: BoxShape.circle,
                      ),
                      child: const Text("📷", style: TextStyle(fontSize: 20)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Visual Safety Check-In",
                            style: GoogleFonts.fredoka(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            "Share 1-tap photo check-in with stamp",
                            style: GoogleFonts.quicksand(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.warmBrownLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _isTakingPhoto
                          ? null
                          : () async {
                              setState(() => _isTakingPhoto = true);
                              try {
                                final photo = await _picker.pickImage(
                                  source: ImageSource.camera,
                                  imageQuality: 65,
                                  maxWidth: 800,
                                );
                                if (photo != null) {
                                  final bytes = await File(photo.path).readAsBytes();
                                  final b64 = base64Encode(bytes);

                                  final payload = {
                                    "type": "PHOTO_CHECKIN",
                                    "senderId": userId,
                                    "senderName": userName,
                                    "imageBase64": b64,
                                    "timestamp": FieldValue.serverTimestamp(),
                                    "message": "📷 $userName posted a Visual Safety Check-in! 🌸",
                                  };

                                  try {
                                    await FirebaseFirestore.instance
                                        .collection("users")
                                        .doc(userId)
                                        .collection("circleActivities")
                                        .add(payload);

                                    if (partnerUserId != null) {
                                      await FirebaseFirestore.instance
                                          .collection("users")
                                          .doc(partnerUserId)
                                          .collection("circleActivities")
                                          .add(payload);
                                    }
                                  } catch (e) {
                                    debugPrint("Firestore photo check-in error: $e");
                                  }

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Safety Photo Check-in shared with Circle! 📷🌸"),
                                        backgroundColor: Color(0xFF2E7D32),
                                      ),
                                    );
                                  }
                                }
                              } catch (e) {
                                debugPrint("Photo check-in error: $e");
                              } finally {
                                if (mounted) setState(() => _isTakingPhoto = false);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF9800),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                      child: Text(
                        _isTakingPhoto ? "Snapping..." : "Take Photo",
                        style: GoogleFonts.fredoka(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── 6. DEVICE STATUS & EMERGENCY CONTACTS ROW ──
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.r20),
                        border: Border.all(color: AppColors.borderSoft, width: 1.2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                deviceService.isCharging ? Icons.battery_charging_full_rounded : Icons.battery_std_rounded,
                                color: const Color(0xFF2E7D32),
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text("Battery", style: GoogleFonts.fredoka(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.warmBrown)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text("${deviceService.batteryLevel}% ${deviceService.isCharging ? "(Charging)" : ""}", style: GoogleFonts.quicksand(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        await sosService.dialEmergencyServices(number: "112");
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4E5),
                          borderRadius: BorderRadius.circular(AppRadius.r20),
                          border: Border.all(color: const Color(0xFFFFCC80), width: 1.2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.call_rounded, color: Color(0xFFE65100), size: 18),
                                const SizedBox(width: 6),
                                Text("Call 112", style: GoogleFonts.fredoka(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFFE65100))),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text("Speed dial services", style: GoogleFonts.quicksand(fontSize: 11.5, fontWeight: FontWeight.w600, color: const Color(0xFFBF360C))),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── 7. PERMISSIONS & PRIVACY AUDIT SHORTCUT ──
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SafetyPermissionsScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.r20),
                    border: Border.all(color: AppColors.borderSoft, width: 1.2),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.privacy_tip_outlined, color: AppColors.donkeyBlueDark, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "Safety & Privacy Permissions Center",
                          style: GoogleFonts.quicksand(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.warmBrownLight),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── 8. EMERGENCY SOS BEACON BUTTON ──
              GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r24)),
                      backgroundColor: const Color(0xFFFFEBEE),
                      title: Text(
                        "🚨 Trigger Emergency SOS?",
                        style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: const Color(0xFFC62828)),
                      ),
                      content: Text(
                        "This will immediately broadcast an emergency alert with your live GPS beacon to all Circle members.",
                        style: GoogleFonts.quicksand(fontSize: 13, color: const Color(0xFFB71C1C), fontWeight: FontWeight.w600),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text("Cancel", style: GoogleFonts.quicksand(fontWeight: FontWeight.w700, color: AppColors.warmBrown)),
                        ),
                        DonkeyButton(
                          text: "🚨 SEND SOS NOW",
                          isFullWidth: false,
                          height: 42,
                          customColor: const Color(0xFFC62828),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          onPressed: () async {
                            Navigator.pop(ctx);
                            final partnerIds = liveConnections
                                .map((p) => p.companionUserId == userId ? p.controllerUserId : (p.companionUserId ?? p.controllerUserId))
                                .toList();

                            sosService.startSosCountdown(
                              userId: userId,
                              userName: userName,
                              partnerIds: partnerIds,
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD32F2F),
                    borderRadius: BorderRadius.circular(AppRadius.r24),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33D32F2F),
                        blurRadius: 14,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("🚨", style: TextStyle(fontSize: 22)),
                      const SizedBox(width: 10),
                      Text(
                        "EMERGENCY SOS BEACON",
                        style: GoogleFonts.fredoka(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
