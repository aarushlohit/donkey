import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';
import 'package:donkey/features/pairing/domain/models/pairing_session.dart';
import 'package:donkey/features/pairing/presentation/screens/pairing_screen.dart';
import 'package:donkey/features/pairing/presentation/screens/circle_member_dashboard_screen.dart';
import 'package:donkey/features/pairing/presentation/widgets/donkey_qr_scanner_dialog.dart';
import 'package:donkey/features/safety/presentation/screens/safety_hub_screen.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class CircleScreen extends StatelessWidget {
  const CircleScreen({super.key});

  void _openQrScanner(BuildContext context) {
    DonkeyQrScannerDialog.show(
      context,
      onCodeScanned: (rawValue) async {
        final repo = context.read<PairingRepository>();
        final check = await repo.validatePairingToken(rawValue);

        if (check["result"] == PairingValidationResult.valid && check["session"] != null) {
          if (context.mounted) {
            _confirmAndConnect(context, check["session"] as PairingSession);
          }
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(check["message"] as String? ?? "QR code invalid or expired."),
                backgroundColor: const Color(0xFFC62828),
              ),
            );
          }
        }
      },
    );
  }

  void _confirmAndConnect(BuildContext context, PairingSession targetSession) {
    bool isConnecting = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r24)),
          backgroundColor: AppColors.warmCream,
          title: Text(
            "Connect with ${targetSession.controllerName}? 💙",
            style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: AppColors.warmBrown),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Joining ${targetSession.controllerName}'s Donkey Circle will enable Donkey Friend Access: GPS Radar, Voice Notes, Visual Check-in, and Urgent SOS.",
                style: GoogleFonts.quicksand(fontSize: 13, color: AppColors.warmBrownLight, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r16),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: Row(
                  children: [
                    const Text("🛡️", style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Donkey Friend Access: Location, Voice, Camera & SOS Enabled",
                        style: GoogleFonts.fredoka(fontSize: 12, color: AppColors.donkeyBlueDark),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isConnecting ? null : () => Navigator.pop(ctx),
              child: Text("Cancel", style: GoogleFonts.quicksand(color: AppColors.warmBrownLight, fontWeight: FontWeight.w700)),
            ),
            DonkeyButton(
              text: isConnecting ? "Connecting..." : "Connect as Donkey Friend 💙",
              isLoading: isConnecting,
              isFullWidth: false,
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              onPressed: isConnecting
                  ? null
                  : () async {
                      setDialogState(() => isConnecting = true);
                      final repo = context.read<PairingRepository>();
                      final success = await repo.acceptPairingSession(session: targetSession);
                      if (dialogCtx.mounted) {
                        Navigator.pop(ctx);
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("💙 Connected with ${targetSession.controllerName} as Donkey Friend! 🎉"),
                              backgroundColor: const Color(0xFF2E7D32),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Could not connect. The code might have expired."),
                              backgroundColor: Color(0xFFC62828),
                            ),
                          );
                        }
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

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
            icon: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.donkeyBlueDark),
            tooltip: "Scan QR Code",
            onPressed: () => _openQrScanner(context),
          ),
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded, color: AppColors.warmBrown),
            tooltip: "Add Member",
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
                  onPressed: () => _openQrScanner(context),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.donkeyBlue),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(
                    "Scan QR Code 📷",
                    style: GoogleFonts.fredoka(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.donkeyBlueDark),
                  ),
                ),
              ] else ...[
                // ── Active Circle List ──
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "TRUSTED MEMBERS (${liveConnections.length})",
                      style: GoogleFonts.fredoka(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: AppColors.warmBrown,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _openQrScanner(context),
                      icon: const Icon(Icons.qr_code_scanner, size: 16, color: AppColors.donkeyBlue),
                      label: Text(
                        "Scan QR",
                        style: GoogleFonts.fredoka(fontSize: 12, color: AppColors.donkeyBlue, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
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
                                  "🟢 Connected in Donkey Circle (Donkey Friend 💙)",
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
