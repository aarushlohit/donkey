import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';
import 'package:donkey/features/pairing/domain/models/pairing_session.dart';
import 'package:donkey/features/safety/presentation/screens/live_safety_map_screen.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';
import 'package:donkey/features/safety/services/voice_care_service.dart';

class CircleMemberDashboardScreen extends StatefulWidget {
  final PairingSession member;

  const CircleMemberDashboardScreen({super.key, required this.member});

  @override
  State<CircleMemberDashboardScreen> createState() => _CircleMemberDashboardScreenState();
}

class _CircleMemberDashboardScreenState extends State<CircleMemberDashboardScreen> {

  void _showSendReminderDialog(String memberUserId, String memberName) {
    final titleCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    DateTime scheduledDate = DateTime.now().add(const Duration(hours: 1));
    bool isSending = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r24)),
          backgroundColor: AppColors.warmCream,
          title: Text(
            "Send Reminder to $memberName 💌",
            style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: AppColors.warmBrown),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("What should Donkey remind $memberName?", style: GoogleFonts.quicksand(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.warmBrownLight)),
                const SizedBox(height: 8),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    hintText: "e.g. Drink some water 💙",
                    fillColor: Colors.white,
                    filled: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.r16)),
                  ),
                ),
                const SizedBox(height: 12),
                Text("Companion message (optional):", style: GoogleFonts.quicksand(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.warmBrownLight)),
                const SizedBox(height: 6),
                TextField(
                  controller: msgCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: "e.g. Stay hydrated and have a wonderful day! 🌸",
                    fillColor: Colors.white,
                    filled: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.r16)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancel", style: GoogleFonts.quicksand(color: AppColors.warmBrownLight, fontWeight: FontWeight.w700)),
            ),
            DonkeyButton(
              text: isSending ? "Sending..." : "Send Reminder 🌸",
              isLoading: isSending,
              isFullWidth: false,
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              onPressed: isSending
                  ? null
                  : () async {
                      final title = titleCtrl.text.trim();
                      if (title.isEmpty) return;

                      setDialogState(() => isSending = true);
                      final repo = context.read<PairingRepository>();
                      await repo.sendCustomCircleReminder(
                        targetUserId: memberUserId,
                        title: title,
                        message: msgCtrl.text.trim().isNotEmpty ? msgCtrl.text.trim() : "Cheering for you! 💙",
                        scheduledDate: scheduledDate,
                        mascotId: "donkey",
                      );

                      if (context.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("💌 Reminder sent to $memberName! 🌸"),
                            backgroundColor: const Color(0xFF2E7D32),
                          ),
                        );
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

  void _showSendUrgentAlertDialog(String memberUserId, String memberName) {
    final alertCtrl = TextEditingController(text: "Call me when you see this.");
    bool isSending = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r24)),
          backgroundColor: const Color(0xFFFFF8E1),
          title: Text(
            "Send Urgent Alert to $memberName ⚡",
            style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: const Color(0xFFE65100)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "This sends an instant high-priority alert to $memberName's screen.",
                style: GoogleFonts.quicksand(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.warmBrownLight),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: alertCtrl,
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.r16)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancel", style: GoogleFonts.quicksand(color: AppColors.warmBrownLight, fontWeight: FontWeight.w700)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE65100),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
              ),
              onPressed: isSending
                  ? null
                  : () async {
                      setDialogState(() => isSending = true);
                      final repo = context.read<PairingRepository>();
                      await repo.sendUrgentCircleAlert(
                        targetUserId: memberUserId,
                        urgentMessage: alertCtrl.text.trim(),
                      );
                      if (context.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("⚡ Urgent alert sent to $memberName!"),
                            backgroundColor: const Color(0xFFE65100),
                          ),
                        );
                      }
                    },
              child: Text("Send Alert ⚡", style: GoogleFonts.fredoka(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  void _showVoiceCheerDialog(String memberUserId, String memberName) {
    final voice = VoiceCareService();
    final auth = context.read<AuthRepository>();
    final me = auth.currentUser;
    const maxSeconds = 20;
    bool recording = false;
    bool sending = false;
    int seconds = 0;
    Timer? ticker;
    String status = "Hold the button and speak";

    Future<void> finish(BuildContext ctx, StateSetter setDialogState) async {
      ticker?.cancel();
      if (!recording) return;
      recording = false;
      final audio = await voice.stopRecording();
      if (audio == null || seconds < 1) {
        setDialogState(() => status = "Too short — hold a little longer");
        return;
      }
      setDialogState(() {
        sending = true;
        status = "Sending...";
      });
      final ok = me != null &&
          await voice.sendVoiceCheer(
            senderId: me.id,
            senderName: me.displayName,
            partnerUserId: memberUserId,
            audioBase64: audio,
            durationSeconds: seconds,
          );
      if (ctx.mounted) Navigator.pop(ctx);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ok ? "🎙️ Voice note sent to $memberName — it plays on their phone 🎵" : "Could not send the voice note"),
            backgroundColor: ok ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
          ),
        );
      }
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r24)),
          backgroundColor: AppColors.warmCream,
          title: Text(
            "Voice note to $memberName 🎙️",
            style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: AppColors.warmBrown),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "$memberName hears it automatically while the app is running.",
                textAlign: TextAlign.center,
                style: GoogleFonts.quicksand(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.warmBrownLight),
              ),
              const SizedBox(height: 18),
              GestureDetector(
                onLongPressStart: sending
                    ? null
                    : (_) async {
                        final started = await voice.startRecording();
                        if (!started) {
                          setDialogState(() => status = "Microphone permission is needed");
                          return;
                        }
                        recording = true;
                        seconds = 0;
                        setDialogState(() => status = "Recording... release to send");
                        ticker = Timer.periodic(const Duration(seconds: 1), (t) {
                          seconds++;
                          if (seconds >= maxSeconds) {
                            finish(ctx, setDialogState);
                          } else {
                            setDialogState(() {});
                          }
                        });
                      },
                onLongPressEnd: sending ? null : (_) => finish(ctx, setDialogState),
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: recording ? const Color(0xFFD32F2F) : AppColors.donkeyBlue,
                  ),
                  child: Icon(recording ? Icons.mic : Icons.mic_none_rounded, color: Colors.white, size: 52),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                recording ? "$seconds s / $maxSeconds s" : status,
                style: GoogleFonts.quicksand(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.warmBrown),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: sending
                  ? null
                  : () async {
                      ticker?.cancel();
                      if (recording) await voice.stopRecording();
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
              child: Text("Close", style: GoogleFonts.quicksand(color: AppColors.warmBrownLight, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  void _showCameraCheckInDialog(String memberUserId, String memberName) {
    bool isSending = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r24)),
          backgroundColor: AppColors.warmCream,
          title: Text(
            "Request Photo Check-In 📷",
            style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: AppColors.warmBrown),
          ),
          content: Text(
            "Sends a camera check-in request to $memberName to share a quick photo update 📸",
            style: GoogleFonts.quicksand(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.warmBrownLight),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancel", style: GoogleFonts.quicksand(color: AppColors.warmBrownLight, fontWeight: FontWeight.w700)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF009688),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
              ),
              onPressed: isSending
                  ? null
                  : () async {
                      setDialogState(() => isSending = true);
                      final repo = context.read<PairingRepository>();
                      await repo.sendCameraCheckInRequest(targetUserId: memberUserId);
                      if (context.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("📷 Photo check-in request sent to $memberName!"),
                            backgroundColor: const Color(0xFF009688),
                          ),
                        );
                      }
                    },
              child: Text("Request Photo 📸", style: GoogleFonts.fredoka(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  void _showCustomPopupDialog(String memberUserId, String memberName) {
    final titleCtrl = TextEditingController(text: "Donkey Friend Message ✨");
    final msgCtrl = TextEditingController(text: "Don't forget you are amazing!");
    bool isSending = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r24)),
          backgroundColor: const Color(0xFFF3E5F5),
          title: Text(
            "Send Custom Screen Overlay ✨",
            style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: const Color(0xFF7B1FA2)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Displays a custom popup banner message over $memberName's screen.",
                style: GoogleFonts.quicksand(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.warmBrownLight),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  hintText: "Popup Title",
                  fillColor: Colors.white,
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.r16)),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: msgCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: "Popup Banner Content...",
                  fillColor: Colors.white,
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.r16)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancel", style: GoogleFonts.quicksand(color: AppColors.warmBrownLight, fontWeight: FontWeight.w700)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7B1FA2),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
              ),
              onPressed: isSending
                  ? null
                  : () async {
                      setDialogState(() => isSending = true);
                      final repo = context.read<PairingRepository>();
                      await repo.sendCustomOverlayPopup(
                        targetUserId: memberUserId,
                        popupTitle: titleCtrl.text.trim(),
                        popupMessage: msgCtrl.text.trim(),
                      );
                      if (context.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("✨ Custom screen popup sent to $memberName!"),
                            backgroundColor: const Color(0xFF7B1FA2),
                          ),
                        );
                      }
                    },
              child: Text("Send Screen Popup ✨", style: GoogleFonts.fredoka(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.watch<AuthRepository>().currentUser?.id ?? "";
    final pairingRepo = context.watch<PairingRepository>();

    final memberUserId = widget.member.companionUserId == currentUserId
        ? widget.member.controllerUserId
        : (widget.member.companionUserId ?? widget.member.controllerUserId);

    final rawName = widget.member.controllerName.isNotEmpty ? widget.member.controllerName : "Donkey Friend";
    final memberName = rawName.replaceAll("Guardian", "Friend");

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
          "Donkey Friend",
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.warmBrown,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_remove_outlined, color: AppColors.danger),
            tooltip: "Revoke Connection",
            onPressed: () {
              _showRevokeConfirmDialog(context, pairingRepo, memberUserId, memberName);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Member Profile Card ──
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.borderSoft, width: 1.2),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.donkeyBlueLight,
                      child: Text(
                        memberName.isNotEmpty ? memberName[0].toUpperCase() : "D",
                        style: GoogleFonts.fredoka(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.donkeyBlueDark),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "🐴 $memberName",
                            style: GoogleFonts.fredoka(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.warmBrown),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF2E7D32), shape: BoxShape.circle)),
                              const SizedBox(width: 6),
                              Text("Online · Active just now", style: GoogleFonts.quicksand(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF2E7D32))),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Safety & Device Metrics ──
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance.collection("users").doc(memberUserId).collection("deviceStatus").doc("current").snapshots(),
                builder: (context, snapshot) {
                  final data = snapshot.data?.data() as Map<String, dynamic>?;
                  final batteryValue = data?['batteryLevel'] as int?;
                  final battery = batteryValue?.toString() ?? '—';
                  final isCharging = data?['isCharging'] as bool? ?? false;

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.r20),
                      border: Border.all(color: AppColors.borderSoft, width: 1.2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Safety & Device Metrics", style: GoogleFonts.fredoka(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.warmBrown)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _statusChip("🔋 Battery", "${batteryValue == null ? '—' : '$battery%'} ${isCharging ? '⚡' : ''}", const Color(0xFFE8F5E9), const Color(0xFF2E7D32)),
                            const SizedBox(width: 8),
                            _statusChip("📍 Location", "Shared", const Color(0xFFE1F5FE), AppColors.donkeyBlueDark),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // ── Quick Actions ──
              Text("INTERACT WITH $memberName", style: GoogleFonts.fredoka(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.1, color: AppColors.warmBrown)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DonkeyButton(
                      text: "💌 Send Reminder",
                      height: 48,
                      fontSize: 12.5,
                      onPressed: () => _showSendReminderDialog(memberUserId, memberName),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFF3E0),
                        foregroundColor: const Color(0xFFE65100),
                        elevation: 0,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          side: const BorderSide(color: Color(0xFFFFB74D)),
                        ),
                      ),
                      onPressed: () => _showSendUrgentAlertDialog(memberUserId, memberName),
                      child: Text("⚡ Urgent Alert", style: GoogleFonts.fredoka(fontSize: 12.5, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // ── Mic, Camera, Popup Override Controls ──
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showVoiceCheerDialog(memberUserId, memberName),
                      icon: const Icon(Icons.mic_rounded, size: 16, color: Color(0xFF1976D2)),
                      label: Text("Voice Note 🎙️", style: GoogleFonts.fredoka(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF1976D2))),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        side: const BorderSide(color: Color(0xFF90CAF9)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showCameraCheckInDialog(memberUserId, memberName),
                      icon: const Icon(Icons.camera_alt_rounded, size: 16, color: Color(0xFF00796B)),
                      label: Text("Photo Check 📸", style: GoogleFonts.fredoka(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF00796B))),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        side: const BorderSide(color: Color(0xFF80CBC4)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _showCustomPopupDialog(memberUserId, memberName),
                icon: const Icon(Icons.open_in_new_rounded, size: 16, color: Color(0xFF7B1FA2)),
                label: Text("Send Screen Popup Banner ✨", style: GoogleFonts.fredoka(fontSize: 12.5, fontWeight: FontWeight.w700, color: const Color(0xFF7B1FA2))),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  side: const BorderSide(color: Color(0xFFCE93D8)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                ),
              ),
              const SizedBox(height: 10),

              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LiveSafetyMapScreen(
                        partnerUserId: memberUserId,
                        partnerName: memberName,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.map_rounded, size: 18, color: AppColors.donkeyBlue),
                label: Text("View $memberName's Live GPS Radar 📍", style: GoogleFonts.fredoka(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.donkeyBlueDark)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  side: const BorderSide(color: AppColors.donkeyBlue),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                ),
              ),
              const SizedBox(height: 20),

              // ── Privacy Transparency Section ──
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.borderSoft, width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text("🔒", style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 8),
                        Text(
                          "What $memberName Can Access",
                          style: GoogleFonts.fredoka(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.warmBrown),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _privacyRow(true, "Live 24/7 GPS location radar & beacon"),
                    _privacyRow(true, "Voice cheer notes & microphone audio messages"),
                    _privacyRow(true, "Visual camera photo check-ins"),
                    _privacyRow(true, "Screen popup message overlays & notifications"),
                    _privacyRow(true, "Reminders you explicitly share & battery status"),
                    const Divider(height: 20, color: Color(0xFFF0EAE4)),
                    Text(
                      "What $memberName CANNOT Access",
                      style: GoogleFonts.fredoka(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFFC62828)),
                    ),
                    const SizedBox(height: 8),
                    _privacyRow(false, "Passwords, OTPs or security codes"),
                    _privacyRow(false, "Private messages and personal chats"),
                    _privacyRow(false, "Browser history and keystrokes"),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusChip(String title, String val, Color bg, Color textColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.r12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GoogleFonts.quicksand(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.warmBrownLight)),
            const SizedBox(height: 2),
            Text(val, style: GoogleFonts.fredoka(fontSize: 13, fontWeight: FontWeight.w700, color: textColor)),
          ],
        ),
      ),
    );
  }

  Widget _privacyRow(bool isAllowed, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(
            isAllowed ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 16,
            color: isAllowed ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.quicksand(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
            ),
          ),
        ],
      ),
    );
  }

  void _showRevokeConfirmDialog(BuildContext context, PairingRepository repo, String memberUserId, String memberName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r24)),
        backgroundColor: const Color(0xFFFFEBEE),
        title: Text("Revoke Connection?", style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: const Color(0xFFC62828))),
        content: Text("Are you sure you want to remove $memberName from your Donkey Circle? Shared reminders and location will stop.", style: GoogleFonts.quicksand(fontSize: 13, color: const Color(0xFFB71C1C))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Cancel", style: GoogleFonts.quicksand(color: AppColors.warmBrownLight, fontWeight: FontWeight.w700)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC62828), foregroundColor: Colors.white),
            onPressed: () async {
              await repo.revokePairing(memberUserId);
              if (context.mounted) {
                Navigator.pop(ctx);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Removed $memberName from Donkey Circle.")),
                );
              }
            },
            child: Text("Remove Member", style: GoogleFonts.fredoka(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
