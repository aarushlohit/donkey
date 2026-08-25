import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class ReminderCompletedScreen extends StatelessWidget {
  final String taskTitle;
  final String mascotId;
  final VoidCallback? onAwesomeTap;

  const ReminderCompletedScreen({
    super.key,
    required this.taskTitle,
    this.mascotId = 'mimi',
    this.onAwesomeTap,
  });

  @override
  Widget build(BuildContext context) {
    final mascot = MascotRegistry.getById(mascotId);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F1), // Celebration soft mint cream
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            children: [
              const SizedBox(height: 24),

              // Title: "Yay! 🎉 You did it!"
              Text(
                "Yay! 🎉",
                style: GoogleFonts.fredoka(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF33691E),
                ),
              ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2, end: 0),
              const SizedBox(height: 2),
              Text(
                "You did it!",
                style: GoogleFonts.fredoka(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF558B2F),
                ),
              ).animate().fadeIn(duration: 500.ms, delay: 100.ms),

              const SizedBox(height: 8),
              Text(
                "$taskTitle completed 💗",
                style: GoogleFonts.quicksand(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF5D4037),
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 200.ms),

              const Spacer(),

              // Celebrating Character Artwork
              SizedBox(
                width: 230,
                height: 230,
                child: Image.asset(
                  mascot.assetForState('celebration'),
                  fit: BoxFit.contain,
                  semanticLabel: '${mascot.name} celebrating',
                  errorBuilder: (context, error, stackTrace) => Image.asset(
                    mascot.assetForState('happy'),
                    fit: BoxFit.contain,
                    errorBuilder: (ctx, err, st) => Image.asset(mascot.assetForState('idle')),
                  ),
                ),
              )
                  .animate()
                  .scale(duration: 700.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 600.ms),

              const Spacer(),

              // Reward Feedback Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: const Color(0xFFC8E6C9), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0x1033691E),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("⭐", style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Text(
                      "+10 XP  •  🔥 Streak +1",
                      style: GoogleFonts.quicksand(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2E7D32),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 350.ms),

              const SizedBox(height: 24),

              // Action: Awesome! Button
              DonkeyButton(
                text: "Awesome!",
                onPressed: onAwesomeTap ?? () => Navigator.of(context).pop(),
                height: 54,
                fontSize: 16,
              ).animate().fadeIn(duration: 500.ms, delay: 450.ms).slideY(begin: 0.2, end: 0),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
