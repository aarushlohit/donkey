import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class SplashScreen extends StatelessWidget {
  final VoidCallback onSignUp;
  final VoidCallback onLogin;

  const SplashScreen({
    super.key,
    required this.onSignUp,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDFF0FA),
      body: Stack(
        children: [
          // ── Background Welcome Scene (Contains the Illustrated Donkey Mascot) ──
          Positioned.fill(
            child: Image.asset(
              'assets/mascots/welcomescreen.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFE5F3FD),
                        Color(0xFFF3FAF0),
                        Color(0xFFDCF2CF),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ── Safe Area Overlay ──
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // ── Top: Jungle/Storybook Theme Big Brown DONKEY Title ──
                  Column(
                    children: [
                      const SizedBox(height: 16),
                      Text(
                        'DONKEY',
                        style: GoogleFonts.fredoka(
                          fontSize: 54,
                          letterSpacing: 3.0,
                          color: const Color(0xFF5D3A1A),
                          fontWeight: FontWeight.w700,
                          shadows: [
                            Shadow(
                              color: const Color(0x304A2E1B),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 600.ms, delay: 100.ms)
                          .slideY(begin: -0.25, end: 0, duration: 600.ms, delay: 100.ms, curve: Curves.easeOutCubic),
                      const SizedBox(height: 4),
                      Text(
                        'Tiny friends. Big reminders.',
                        style: GoogleFonts.quicksand(
                          color: const Color(0xFF795548),
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          letterSpacing: 0.2,
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 500.ms, delay: 350.ms),
                    ],
                  ),

                  // ── Center space is kept open for the illustrated background donkey ──
                  const Spacer(),

                  // ── Bottom: Action Buttons ──
                  Column(
                    children: [
                      DonkeyButton(
                        text: "Let's Begin",
                        onPressed: onSignUp,
                        height: 56,
                        fontSize: 17,
                      )
                          .animate()
                          .fadeIn(duration: 500.ms, delay: 500.ms)
                          .slideY(begin: 0.3, end: 0, duration: 500.ms, delay: 500.ms, curve: Curves.easeOutCubic),
                      const SizedBox(height: 14),
                      GestureDetector(
                        onTap: onLogin,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                          child: Text(
                            'I already have an account',
                            style: GoogleFonts.quicksand(
                              color: const Color(0xFF5D3A1A),
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 500.ms, delay: 650.ms),
                      const SizedBox(height: 10),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
