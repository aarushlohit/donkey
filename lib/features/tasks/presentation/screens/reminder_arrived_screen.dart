import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/features/tasks/presentation/screens/reminder_completed_screen.dart';

class ReminderArrivedScreen extends StatelessWidget {
  final TaskModel task;
  final String userName;
  final VoidCallback onDone;
  final VoidCallback onSnooze;
  final VoidCallback? onOpen;

  const ReminderArrivedScreen({
    super.key,
    required this.task,
    this.userName = 'Aria',
    required this.onDone,
    required this.onSnooze,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final mascot = MascotRegistry.getById(task.mascotId);
    final cuteMsg = task.cuteMessage.isNotEmpty && task.cuteMessage != "You've got this! 💗"
        ? task.cuteMessage
        : "Hey $userName! Let's get it done! 🌟";

    return Scaffold(
      backgroundColor: const Color(0xFF263238), // Dark Midnight theme
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // Top Bar
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back_rounded, color: Colors.white70, size: 20),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 12),

              // Title & Message Header
              Text(
                "Psst...",
                style: GoogleFonts.fredoka(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ).animate().fadeIn(duration: 400.ms),
              const SizedBox(height: 4),
              Text(
                "${task.title} time! 📚",
                style: GoogleFonts.fredoka(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 500.ms, delay: 100.ms),
              const SizedBox(height: 4),
              Text(
                cuteMsg,
                style: GoogleFonts.quicksand(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFB0BEC5),
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 500.ms, delay: 200.ms),

              const Spacer(),

              // Megaphone / Cheering Mascot Illustration
              SizedBox(
                width: 220,
                height: 220,
                child: Image.asset(
                  mascot.assetForState('celebration'),
                  fit: BoxFit.contain,
                  semanticLabel: '${mascot.name} cheering',
                  errorBuilder: (context, error, stackTrace) => Image.asset(
                    mascot.assetForState('idle'),
                    fit: BoxFit.contain,
                  ),
                ),
              )
                  .animate()
                  .scale(duration: 600.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 500.ms),

              const Spacer(),

              // Action Buttons Row (Done / Snooze / Open)
              Row(
                children: [
                  // Done Button (Green)
                  Expanded(
                    flex: 4,
                    child: ElevatedButton(
                      onPressed: () {
                        onDone();
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => ReminderCompletedScreen(
                              taskTitle: task.title,
                              mascotId: task.mascotId,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        foregroundColor: Colors.white,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                      ),
                      child: Text(
                        "Done",
                        style: GoogleFonts.quicksand(fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Snooze Button (Amber / Orange)
                  Expanded(
                    flex: 4,
                    child: ElevatedButton(
                      onPressed: () {
                        onSnooze();
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFA726),
                        foregroundColor: Colors.white,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                      ),
                      child: Text(
                        "Snooze\n10 min",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.quicksand(fontSize: 12, fontWeight: FontWeight.w800, height: 1.1),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Open Button (Glassy Outlined)
                  Expanded(
                    flex: 3,
                    child: OutlinedButton(
                      onPressed: onOpen ?? () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white24, width: 1.2),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                      ),
                      child: Text(
                        "Open",
                        style: GoogleFonts.quicksand(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms, delay: 300.ms).slideY(begin: 0.2, end: 0),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
