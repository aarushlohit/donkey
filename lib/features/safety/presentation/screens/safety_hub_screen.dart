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
import 'package:donkey/features/safety/presentation/screens/live_safety_map_screen.dart';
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
                          const SizedBox(height: 3),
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
              const SizedBox(height: 20),

              // ── 1. LIVE LOCATION BEACON CARD ──
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(
                    color: isLocationSharing ? const Color(0xFF81C784) : AppColors.borderSoft,
                    width: 1.5,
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
                            color: isLocationSharing ? const Color(0xFFE8F5E9) : AppColors.donkeyBlueLight,
                            shape: BoxShape.circle,
                          ),
                          child: Text(isLocationSharing ? "📍" : "🛰️", style: const TextStyle(fontSize: 20)),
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
                                isLocationSharing
                                    ? "Active · Broadcasting real-time GPS 📡"
                                    : "Share your live route with Circle",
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
                              final success = await locationService.startLiveLocationSharing(
                                userId: userId,
                                userName: userName,
                                durationMinutes: _selectedDurationMinutes,
                              );
                              if (!success && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Location permission required to share live location."),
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
                    if (!isLocationSharing) ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [30, 60, 120, 240].map((mins) {
                          final isSel = _selectedDurationMinutes == mins;
                          final label = mins >= 60 ? "${mins ~/ 60}h" : "${mins}m";
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedDurationMinutes = mins),
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSel ? AppColors.donkeyBlueLight : const Color(0xFFF9F6F0),
                                  borderRadius: BorderRadius.circular(AppRadius.r12),
                                  border: Border.all(
                                    color: isSel ? AppColors.donkeyBlue : AppColors.borderSoft,
                                    width: isSel ? 1.5 : 1,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  label,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: isSel ? AppColors.donkeyBlueDark : AppColors.warmBrownLight,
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

              // ── 2. PARTNER LOCATION RADAR ACCESS ──
              if (partnerUserId != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.r20),
                    border: Border.all(color: AppColors.donkeyBlue, width: 1.3),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x06000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Text("🛰️", style: TextStyle(fontSize: 22)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "$partnerName's Location Radar",
                              style: GoogleFonts.fredoka(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.donkeyBlueDark,
                              ),
                            ),
                            Text(
                              "View your partner's live GPS beacon",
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
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => LiveSafetyMapScreen(
                                partnerUserId: partnerUserId,
                                partnerName: partnerName,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.donkeyBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                        child: Text(
                          "View Radar",
                          style: GoogleFonts.fredoka(fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // ── 3. VOICE CHEER & WALKIE-TALKIE CARD ──
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(
                    color: isRecordingVoice ? const Color(0xFFEF5350) : AppColors.borderSoft,
                    width: 1.5,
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
                            color: isRecordingVoice ? const Color(0xFFFFEBEE) : const Color(0xFFF3E5F5),
                            shape: BoxShape.circle,
                          ),
                          child: Text(isRecordingVoice ? "🔴" : "🎙️", style: const TextStyle(fontSize: 20)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Voice Cheer & Walkie-Talkie",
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

              // ── 4. CAMERA SAFETY CHECK-IN ──
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.borderSoft, width: 1.5),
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
              const SizedBox(height: 24),

              // ── 5. EMERGENCY SOS BEACON ──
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
                        "This will immediately sound an alarm on your Donkey Circle partner's phone and share your exact GPS beacon.",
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

                            await locationService.sendEmergencySos(
                              userId: userId,
                              userName: userName,
                              partnerIds: partnerIds,
                            );

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("🚨 Emergency SOS Beacon Broadcasted to Donkey Circle!"),
                                  backgroundColor: Color(0xFFC62828),
                                  duration: Duration(seconds: 5),
                                ),
                              );
                            }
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
