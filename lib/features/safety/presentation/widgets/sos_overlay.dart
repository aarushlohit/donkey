import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';
import 'package:donkey/features/safety/services/advanced_sos_service.dart';

/// App-wide layer that shows the SOS countdown / active beacon UI, so it works
/// both from the Safety Hub button and from the shake gesture on any screen.
class SosOverlay extends StatelessWidget {
  final Widget child;
  const SosOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final sos = context.watch<AdvancedSosService>();
    final auth = context.watch<AuthRepository>();
    final pairing = context.watch<PairingRepository>();

    final userId = auth.currentUser?.id ?? "demo_user";
    final userName = auth.currentUser?.displayName ?? "Donkey User";
    final partnerIds = pairing.activePairings
        .map((p) => p.companionUserId == userId
            ? p.controllerUserId
            : (p.companionUserId ?? p.controllerUserId))
        .where((id) => id.isNotEmpty)
        .toList();
    sos.updateContext(userId: userId, userName: userName, partnerIds: partnerIds);

    final show = auth.isAuthenticated &&
        (sos.state == SosState.countdown ||
            sos.state == SosState.active ||
            sos.state == SosState.resolved);

    return Stack(
      children: [
        child,
        if (show)
          Positioned.fill(
            child: Material(
              color: const Color(0xF2B71C1C),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: _content(context, sos),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _content(BuildContext context, AdvancedSosService sos) {
    final white = GoogleFonts.fredoka(color: Colors.white, fontWeight: FontWeight.w700);
    final body = GoogleFonts.quicksand(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15);

    Widget btn(String label, VoidCallback onTap, {bool solid = true}) => SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: solid ? Colors.white : Colors.transparent,
              foregroundColor: solid ? const Color(0xFFB71C1C) : Colors.white,
              side: const BorderSide(color: Colors.white, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
            ),
            onPressed: onTap,
            child: Text(label, style: GoogleFonts.fredoka(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        );

    if (sos.state == SosState.countdown) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("🚨 Sending SOS in", style: white.copyWith(fontSize: 24)),
          const SizedBox(height: 16),
          Text("${sos.countdownSeconds}", style: white.copyWith(fontSize: 96)),
          const SizedBox(height: 12),
          Text("Your Circle will get an alert with your live location.",
              textAlign: TextAlign.center, style: body),
          const SizedBox(height: 32),
          btn("CANCEL — I'm okay", sos.cancelCountdown),
        ],
      );
    }

    if (sos.state == SosState.resolved) {
      return Center(child: Text("✅ SOS resolved. Stay safe 💙", style: white.copyWith(fontSize: 22), textAlign: TextAlign.center));
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("🚨 SOS ACTIVE", style: white.copyWith(fontSize: 30)),
        const SizedBox(height: 12),
        Text("Your Circle has been alerted and your live location is being shared.",
            textAlign: TextAlign.center, style: body),
        const SizedBox(height: 32),
        btn("📞 Call 112", () => sos.dialEmergencyServices(number: "112")),
        const SizedBox(height: 12),
        btn("✅ I'm safe — resolve SOS", sos.resolveCurrent, solid: false),
      ],
    );
  }
}
