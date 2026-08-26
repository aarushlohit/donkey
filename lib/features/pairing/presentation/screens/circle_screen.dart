import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';
import 'package:donkey/features/pairing/presentation/screens/pairing_screen.dart';
import 'package:donkey/features/pairing/presentation/screens/circle_permissions_screen.dart';
import 'package:donkey/features/controller/presentation/screens/send_remote_reminder_screen.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class CircleScreen extends StatelessWidget {
  const CircleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pairingRepo = context.watch<PairingRepository>();
    final liveConnections = pairingRepo.activePairings;

    // Use live connections or empty state if none
    final hasConnections = liveConnections.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "DONKEY CIRCLE",
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
            color: AppColors.warmBrown,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded, color: AppColors.warmBrown),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PairingScreen()),
              );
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
              if (!hasConnections) ...[
                const SizedBox(height: 20),
                // ── Empty State ──
                Center(
                  child: SizedBox(
                    width: 140,
                    height: 140,
                    child: Image.asset(
                      'assets/characters/donkey/donkey_happy.png',
                      fit: BoxFit.contain,
                      errorBuilder: (ctx, err, st) => Image.asset('assets/mascots/dashboard.png'),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "Your Donkey Circle\nis waiting for you 💙",
                  style: GoogleFonts.fredoka(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.warmBrown,
                    height: 1.25,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  "Add people you trust to:",
                  style: GoogleFonts.quicksand(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.r20),
                    border: Border.all(color: AppColors.borderSoft, width: 1.2),
                  ),
                  child: Column(
                    children: [
                      _featureRow("💌", "Send gentle, cute reminders"),
                      const SizedBox(height: 8),
                      _featureRow("🌸", "Encourage you during study & routines"),
                      const SizedBox(height: 8),
                      _featureRow("⏰", "Schedule reminders together"),
                      const SizedBox(height: 8),
                      _featureRow("✨", "Send custom companion messages"),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                DonkeyButton(
                  text: "+ Connect Someone 🌸",
                  height: 52,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const PairingScreen()),
                    );
                  },
                ),
              ] else ...[
                // ── Active Circle List ──
                Center(
                  child: Column(
                    children: [
                      Text(
                        "People you trust 💙",
                        style: GoogleFonts.fredoka(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warmBrown,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Friends in your circle can send gentle reminders\nand cheer messages directly to your screen.",
                        style: GoogleFonts.quicksand(
                          fontSize: 12,
                          color: AppColors.warmBrownLight,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: liveConnections.length,
                  separatorBuilder: (ctx, idx) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final p = liveConnections[index];
                    final currentUid = context.read<AuthRepository>().currentUser?.id;
                    final partnerUserId = p.companionUserId == currentUid ? p.controllerUserId : (p.companionUserId ?? p.controllerUserId);
                    final name = p.controllerName.isNotEmpty ? p.controllerName : "Friend";
                    final mascot = MascotRegistry.getById('mimi');
                    final isActive = p.isActive;

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.r20),
                        border: Border.all(color: AppColors.borderSoft, width: 1.2),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x064A3728),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: mascot.lightColor,
                            child: Image.asset(mascot.assetForState('idle'), fit: BoxFit.contain),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "$name 💗",
                                  style: GoogleFonts.fredoka(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "Can send reminders",
                                  style: GoogleFonts.quicksand(
                                    fontSize: 12,
                                    color: AppColors.warmBrownLight,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isActive ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
                                    borderRadius: BorderRadius.circular(AppRadius.pill),
                                  ),
                                  child: Text(
                                    isActive ? "ACTIVE" : "PENDING",
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: isActive ? const Color(0xFF2E7D32) : const Color(0xFFE65100),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              OutlinedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => CirclePermissionsScreen(
                                        userName: name,
                                        controllerUserId: partnerUserId,
                                      ),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xFFE0D5C9), width: 1.2),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                                ),
                                child: Text(
                                  "Manage",
                                  style: GoogleFonts.quicksand(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.warmBrown,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => SendRemoteReminderScreen(
                                        recipientName: name,
                                        recipientUserId: partnerUserId,
                                      ),
                                    ),
                                  );
                                },
                                child: Text(
                                  "Send Reminder >",
                                  style: GoogleFonts.quicksand(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.donkeyBlueDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                // ── Live Circle Activity Feed ──
                Text(
                  "LIVE CIRCLE ACTIVITY 📡",
                  style: GoogleFonts.fredoka(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: AppColors.warmBrown,
                  ),
                ),
                const SizedBox(height: 8),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection("users")
                      .doc(context.read<AuthRepository>().currentUser?.id ?? "demo_user")
                      .collection("circleActivities")
                      .orderBy("timestamp", descending: true)
                      .limit(4)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.r16),
                          border: Border.all(color: AppColors.borderSoft, width: 1.2),
                        ),
                        child: Row(
                          children: [
                            const Text("🌱", style: TextStyle(fontSize: 16)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "No live activity yet. When paired friends snooze or complete reminders, you'll see what they're doing here!",
                                style: GoogleFonts.quicksand(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.warmBrownLight,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final docs = snapshot.data!.docs;
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: docs.length,
                      separatorBuilder: (ctx, i) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final data = docs[idx].data() as Map<String, dynamic>;
                        final type = data['type'] ?? 'ACTIVITY';
                        final msg = data['message'] ?? 'Friend activity updated';
                        final app = data['currentApp'] ?? 'Active on phone';

                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppRadius.r16),
                            border: Border.all(
                              color: type == 'SNOOZE_ALERT' ? const Color(0xFFFFE0B2) : AppColors.borderSoft,
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                type == 'SNOOZE_ALERT' ? "⏳" : "✨",
                                style: const TextStyle(fontSize: 18),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      msg,
                                      style: GoogleFonts.quicksand(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "App: $app",
                                      style: GoogleFonts.quicksand(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFFE65100),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 24),
                DonkeyButton(
                  text: "+ Connect Someone",
                  height: 52,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const PairingScreen()),
                    );
                  },
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _featureRow(String emoji, String text) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.quicksand(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.warmBrown,
            ),
          ),
        ),
      ],
    );
  }
}
