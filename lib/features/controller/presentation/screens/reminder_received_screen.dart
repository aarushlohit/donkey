import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/features/tasks/presentation/screens/reminder_completed_screen.dart';

class ReminderReceivedScreen extends StatelessWidget {
  final String senderName;
  final TaskModel task;
  final VoidCallback onDone;
  final VoidCallback onSnooze;
  final VoidCallback? onOpen;

  const ReminderReceivedScreen({
    super.key,
    this.senderName = 'Alex',
    required this.task,
    required this.onDone,
    required this.onSnooze,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final mascot = MascotRegistry.getById(task.mascotId);
    final msg = task.cuteMessage.isNotEmpty
        ? task.cuteMessage
        : "Hey! Don't forget your ${task.title}! 🌸";

    return Scaffold(
      backgroundColor: AppColors.warmCream,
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
              const SizedBox(height: 8),

              // Header: "<Sender> 💗 sent you a reminder" (Mockup Screen #12)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "$senderName 💗 ",
                    style: GoogleFonts.fredoka(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warmBrown,
                    ),
                  ),
                  Text(
                    "sent you a reminder",
                    style: GoogleFonts.quicksand(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmBrownLight,
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms),
              const SizedBox(height: 16),

              // Cheering Character Artwork
              SizedBox(
                width: 170,
                height: 170,
                child: Image.asset(
                  mascot.assetForState('celebration'),
                  fit: BoxFit.contain,
                  semanticLabel: '${mascot.name} cheering',
                  errorBuilder: (context, error, stackTrace) => Image.asset(
                    mascot.assetForState('happy'),
                    fit: BoxFit.contain,
                    errorBuilder: (ctx, err, st) => Image.asset(mascot.assetForState('idle')),
                  ),
                ),
              )
                  .animate()
                  .scale(duration: 500.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 400.ms),

              const SizedBox(height: 16),

              // Reminder Details Card (Mockup Screen #12)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.borderSoft, width: 1.3),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A4A3728),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: GoogleFonts.fredoka(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 13, color: AppColors.donkeyBlue),
                        const SizedBox(width: 4),
                        Text(
                          "${task.time}  •  ${task.repeatRule}",
                          style: GoogleFonts.quicksand(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.warmBrownLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: Color(0xFFF0EAE4), height: 1),
                    const SizedBox(height: 12),
                    Text(
                      "\"$msg\"",
                      style: GoogleFonts.quicksand(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.warmBrown,
                        fontStyle: FontStyle.italic,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 200.ms),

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
                        "Snooze",
                        style: GoogleFonts.quicksand(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Open Button (White Card Style)
                  Expanded(
                    flex: 3,
                    child: OutlinedButton(
                      onPressed: onOpen ?? () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.warmBrown,
                        side: const BorderSide(color: Color(0xFFE0D5C9), width: 1.2),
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
              ).animate().fadeIn(duration: 400.ms, delay: 350.ms).slideY(begin: 0.2, end: 0),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
