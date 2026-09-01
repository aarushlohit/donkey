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
                Text("Companion cheer message (optional):", style: GoogleFonts.quicksand(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.warmBrownLight)),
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
                      final ok = await repo.sendCustomCircleReminder(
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
                            content: Text(ok ? "Reminder sent to $memberName! 💌🌸" : "Failed to send reminder."),
                            backgroundColor: ok ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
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
                "This sends a high-priority instant alert to $memberName without creating a future scheduled task.",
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
                      final ok = await repo.sendUrgentCircleAlert(
                        targetUserId: memberUserId,
                        urgentMessage: alertCtrl.text.trim(),
                      );
                      if (context.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ok ? "Urgent alert sent to $memberName! ⚡" : "Failed to send alert."),
                            backgroundColor: ok ? const Color(0xFFE65100) : const Color(0xFFC62828),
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

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.watch<AuthRepository>().currentUser?.id ?? "";
    final pairingRepo = context.watch<PairingRepository>();

    final memberUserId = widget.member.companionUserId == currentUserId
        ? widget.member.controllerUserId
        : (widget.member.companionUserId ?? widget.member.controllerUserId);

    final memberName = widget.member.controllerName.isNotEmpty ? widget.member.controllerName : "Circle Member";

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
          memberName,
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
                        memberName.isNotEmpty ? memberName[0].toUpperCase() : "M",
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
                  final battery = data?['batteryLevel'] as int? ?? 85;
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
                            _statusChip("🔋 Battery", "$battery% ${isCharging ? '⚡' : ''}", const Color(0xFFE8F5E9), const Color(0xFF2E7D32)),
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
                      fontSize: 13,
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
                      child: Text("⚡ Urgent Alert", style: GoogleFonts.fredoka(fontSize: 13, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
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
                label: Text("View $memberName's GPS Radar", style: GoogleFonts.fredoka(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.donkeyBlueDark)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  side: const BorderSide(color: AppColors.donkeyBlue),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                ),
              ),
              const SizedBox(height: 20),

              // ── Privacy Transparency Section (Section 43) ──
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
                          "What $memberName Can See",
                          style: GoogleFonts.fredoka(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.warmBrown),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _privacyRow(true, "Reminders you explicitly share"),
                    _privacyRow(true, "Safety check-ins (e.g. 'I'm Safe')"),
                    _privacyRow(true, "Live GPS location while sharing is active"),
                    _privacyRow(true, "Battery percentage and charging state"),
                    const Divider(height: 20, color: Color(0xFFF0EAE4)),
                    Text(
                      "What $memberName CANNOT See",
                      style: GoogleFonts.fredoka(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFFC62828)),
                    ),
                    const SizedBox(height: 8),
                    _privacyRow(false, "Passwords, OTPs or security codes"),
                    _privacyRow(false, "Private messages and personal chats"),
                    _privacyRow(false, "Browser history and keystrokes"),
                    _privacyRow(false, "Secret camera or microphone recordings"),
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
                Navigator.pop(ctx); // Dialog
                Navigator.of(context).pop(); // Dashboard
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
