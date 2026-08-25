import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinish;

  const SplashScreen({super.key, required this.onFinish});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mascot = MascotRegistry.donkey;

    return Scaffold(
      backgroundColor: const Color(0xFFDFF0FA),
      body: Stack(
        children: [
          // Background Welcome Scene
          Positioned.fill(
            child: Image.asset(
              "assets/mascots/welcomescreen.png",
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

          // Safe Area Content Overlay
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top Title & Tagline
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        Text(
                          "DONKEY",
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontSize: 40,
                            letterSpacing: 2.5,
                            color: AppColors.warmBrown,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Tiny friends. Big reminders.",
                          style: TextStyle(
                            color: AppColors.warmBrownLight,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Center Mascot Pop
                  Expanded(
                    child: Center(
                      child: ScaleTransition(
                        scale: _scaleAnimation,
                        child: SizedBox(
                          width: 220,
                          height: 220,
                          child: Image.asset(
                            mascot.assetForState("idle"),
                            fit: BoxFit.contain,
                            semanticLabel: "DONKEY mascot",
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Bottom Action Buttons
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      children: [
                        DonkeyButton(
                          text: "Let's Begin",
                          onPressed: widget.onFinish,
                          height: 56,
                          fontSize: 17,
                        ),
                        const SizedBox(height: 14),
                        GestureDetector(
                          onTap: widget.onFinish,
                          child: const Text(
                            "I already have an account",
                            style: TextStyle(
                              color: AppColors.warmBrownLight,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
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

