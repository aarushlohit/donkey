import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';
import 'package:donkey/shared/widgets/donkey_companion_card.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String _selectedMascotId = 'donkey';
  bool _isSaving = false;

  Future<void> _handleNext() async {
    setState(() => _isSaving = true);
    try {
      await context.read<AuthRepository>().completeOnboarding(
        selectedMascotId: _selectedMascotId,
      );
      if (mounted) {
        widget.onComplete();
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mascots = MascotRegistry.allMascots;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Header ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 8),
              child: Column(
                children: [
                  RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppColors.warmBrown,
                        height: 1.25,
                        letterSpacing: -0.5,
                        fontFamily: 'Outfit',
                      ),
                      children: [
                        TextSpan(text: 'Meet your\n'),
                        TextSpan(
                          text: 'Donkey friends ',
                          style: TextStyle(color: AppColors.donkeyBlue),
                        ),
                        TextSpan(text: '🌸'),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 500.ms)
                      .slideY(begin: -0.2, end: 0, duration: 500.ms, curve: Curves.easeOutCubic),
                  const SizedBox(height: 6),
                  const Text(
                    "They'll help you remember the little things in a cute way!",
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.warmBrownLight,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── Scrollable Companion List ─────────────────────────────────
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                itemCount: mascots.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final mascot = mascots[index];
                  final isSelected = mascot.id == _selectedMascotId;
                  return DonkeyCompanionCard(
                    mascot: mascot,
                    isSelected: isSelected,
                    showRadio: true,
                    onTap: () {
                      setState(() {
                        _selectedMascotId = mascot.id;
                      });
                    },
                  )
                      .animate(delay: Duration(milliseconds: 100 + index * 60))
                      .fadeIn(duration: 400.ms)
                      .slideX(begin: 0.1, end: 0, duration: 400.ms, curve: Curves.easeOutCubic);
                },
              ),
            ),

            // ── Fixed Bottom Button ───────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.warmCream,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.warmBrown.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: DonkeyButton(
                text: 'Next 🌸',
                onPressed: _handleNext,
                isLoading: _isSaving,
                height: 54,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
