import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';
import 'package:donkey/features/pairing/presentation/screens/pairing_screen.dart';
import 'package:donkey/features/pairing/presentation/screens/circle_member_dashboard_screen.dart';
import 'package:donkey/features/safety/presentation/screens/safety_hub_screen.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class CircleScreen extends StatelessWidget {
  const CircleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pairingRepo = context.watch<PairingRepository>();
    final liveConnections = pairingRepo.activePairings;
    final circleActivities = pairingRepo.circleActivities;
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
              // ── Top Safety & Care Hub Banner ──
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SafetyHubScreen()),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE8F5E9), Color(0xFFF1F8E9)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.r20),
                    border: Border.all(color: const Color(0xFFC8E6C9), width: 1.2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x082E7D32),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Text("🛡️", style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Safety, Care & Live Location",
                              style: GoogleFonts.fredoka(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1B5E20),
                              ),
                            ),
                            Text(
                              "GPS Radar, Voice Notes, Photo Check-in & SOS",
                              style: GoogleFonts.quicksand(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF2E7D32),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: Color(0xFF2E7D32)),
                    ],
                  ),
                ),
              ),

              if (!hasConnections) ...[
                const SizedBox(height: 12),
                // ── Empty State ──
                Center(
                  child: SizedBox(
                    width: 130,
                    height: 130,
                    child: Image.asset(
                      'assets/mascots/Avatars/donkey.png',
                      fit: BoxFit.contain,
                      errorBuilder: (ctx, err, st) => Image.asset('assets/characters/donkey/donkey_happy.png'),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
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
                const SizedBox(height: 8),
                Text(
                  "Add people you trust to stay connected.",
                  style: GoogleFonts.quicksand(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.warmBrownLight,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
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
                const SizedBox(height: 20),
                DonkeyButton(
                  text: "+ Connect Someone 🌸",
                  height: 50,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const PairingScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const PairingScreen()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.donkeyBlue),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(
                    "Invite Someone 📲",
                    style: GoogleFonts.fredoka(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.donkeyBlueDark),
                  ),
                ),
              ] else ...[
                // ── Active Circle List ──
                Text(
                  "TRUSTED MEMBERS (${liveConnections.length})",
                  style: GoogleFonts.fredoka(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: AppColors.warmBrown,
                  ),
                ),
                const SizedBox(height: 8),
                ...liveConnections.map((conn) {
                  final memberName = conn.controllerName.isNotEmpty ? conn.controllerName : "Circle Member";

                  return GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CircleMemberDashboardScreen(member: conn),
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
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
                            radius: 22,
                            backgroundColor: AppColors.donkeyBlueLight,
                            child: Text(
                              memberName.isNotEmpty ? memberName[0].toUpperCase() : "M",
                              style: GoogleFonts.fredoka(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.donkeyBlueDark),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  memberName,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.warmBrown,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "🟢 Connected in Donkey Circle",
                                  style: GoogleFonts.quicksand(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF2E7D32),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: AppColors.warmBrownSubtle),
                        ],
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 16),

                // ── Real-Time Circle Activity Stream ──
                Text(
                  "CIRCLE ACTIVITY STREAM",
                  style: GoogleFonts.fredoka(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: AppColors.warmBrown,
                  ),
                ),
                const SizedBox(height: 8),

                if (circleActivities.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.r16),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: Text(
                      "No activities yet. When your Circle completes reminders, checks in, or sends voice notes, they will appear here 🌸",
                      style: GoogleFonts.quicksand(fontSize: 12, color: AppColors.warmBrownLight, fontWeight: FontWeight.w600),
                    ),
                  )
                else
                  ...circleActivities.take(10).map((act) {
                    final msg = act['message'] as String? ?? "Activity updated";
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.r16),
                        border: Border.all(color: AppColors.borderSoft),
                      ),
                      child: Row(
                        children: [
                          const Text("✨", style: TextStyle(fontSize: 16)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              msg,
                              style: GoogleFonts.quicksand(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
              const SizedBox(height: 80),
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
              color: AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }
}
