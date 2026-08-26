import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class RevokeAccessScreen extends StatelessWidget {
  final String userName;
  final VoidCallback onRevokeConfirmed;

  const RevokeAccessScreen({
    super.key,
    required this.userName,
    required this.onRevokeConfirmed,
  });

  @override
  Widget build(BuildContext context) {
    final mochi = MascotRegistry.mochi;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Column(
            children: [
              // Top Bar
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.borderSoft),
                      ),
                      child: const Icon(Icons.arrow_back_rounded, color: AppColors.warmBrown, size: 20),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 12),

              // Title: "Revoke Access" (Mockup Screen #15)
              Text(
                "Revoke Access",
                style: GoogleFonts.fredoka(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmBrown,
                ),
              ).animate().fadeIn(duration: 400.ms),

              const Spacer(),

              // Concerned Mascot Illustration (Mochi Teddy)
              SizedBox(
                width: 190,
                height: 190,
                child: Image.asset(
                  mochi.assetForState('idle'),
                  fit: BoxFit.contain,
                  semanticLabel: 'Mochi concerned mascot',
                ),
              )
                  .animate()
                  .scale(duration: 500.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 400.ms),

              const SizedBox(height: 24),

              // Warning Prompt
              Text(
                "Are you sure you want to\nrevoke access from $userName?",
                style: GoogleFonts.fredoka(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: AppColors.textDark,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
              const SizedBox(height: 8),
              Text(
                "They won't be able to send you\nany more reminders.",
                style: GoogleFonts.quicksand(
                  fontSize: 14,
                  color: AppColors.warmBrownLight,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 400.ms, delay: 300.ms),

              const Spacer(),

              // Red Revoke Access Button
              DonkeyButton.danger(
                text: "Revoke Access",
                height: 52,
                fontSize: 16,
                onPressed: onRevokeConfirmed,
              ).animate().fadeIn(duration: 400.ms, delay: 400.ms).slideY(begin: 0.2, end: 0),
              const SizedBox(height: 12),

              // Cancel Button
              DonkeyButton.ghost(
                text: "Cancel",
                height: 48,
                fontSize: 15,
                onPressed: () => Navigator.of(context).pop(),
              ).animate().fadeIn(duration: 400.ms, delay: 500.ms),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
