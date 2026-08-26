import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/features/tasks/presentation/screens/reminder_completed_screen.dart';

class ReminderArrivedScreen extends StatefulWidget {
  final TaskModel task;
  final String userName;
  final VoidCallback onDone;
  final Function(int minutes) onSnooze;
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
  State<ReminderArrivedScreen> createState() => _ReminderArrivedScreenState();
}

class _ReminderArrivedScreenState extends State<ReminderArrivedScreen> {
  void _showSnoozeOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.warmCream,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.r28)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderSoft,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Snooze Reminder ⏳",
              style: GoogleFonts.fredoka(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.warmBrown,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              "Mochi will wake you up gently when time is up 🧸",
              style: GoogleFonts.quicksand(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.warmBrownLight,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            _snoozeOptionTile(ctx, "5 minutes", 5),
            _snoozeOptionTile(ctx, "10 minutes (Recommended)", 10),
            _snoozeOptionTile(ctx, "30 minutes", 30),
            _snoozeOptionTile(ctx, "1 hour", 60),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _snoozeOptionTile(BuildContext ctx, String label, int minutes) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.r16),
          side: const BorderSide(color: AppColors.borderSoft, width: 1.2),
        ),
        tileColor: Colors.white,
        leading: const Icon(Icons.alarm_add_rounded, color: AppColors.donkeyBlue),
        title: Text(
          label,
          style: GoogleFonts.quicksand(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        onTap: () {
          Navigator.pop(ctx);
          widget.onSnooze(minutes);
          Navigator.of(context).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mascot = MascotRegistry.getById(widget.task.mascotId);
    final isCircleReminder = widget.task.circleSenderName != null && widget.task.circleSenderName!.isNotEmpty;
    final senderName = widget.task.circleSenderName ?? "Friend";
    final senderEmoji = widget.task.circleSenderEmoji ?? "💗";

    // Resolved message following strict priority
    final revealedMessage = widget.task.resolvedMessage;

    return Scaffold(
      backgroundColor: const Color(0xFF263238), // Dark Midnight alarm theme
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // Top Bar with Close/Back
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
                      child: const Icon(Icons.close_rounded, color: Colors.white70, size: 20),
                    ),
                  ),
                  const Spacer(),
                  if (isCircleReminder)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.donkeyBlue.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: AppColors.donkeyBlue.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(senderEmoji, style: const TextStyle(fontSize: 13)),
                          const SizedBox(width: 4),
                          Text(
                            "From $senderName",
                            style: GoogleFonts.quicksand(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.donkeyBlueLight,
                            ),
                          ),
                        ],
                      ),
                    ),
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
                "${widget.task.title} time! 📚",
                style: GoogleFonts.fredoka(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 500.ms, delay: 100.ms),

              const SizedBox(height: 14),

              // Glowing Revealed Hidden Message Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.r20),
                  border: Border.all(color: AppColors.donkeyBlue.withValues(alpha: 0.4), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.donkeyBlue.withValues(alpha: 0.2),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Text(
                  "\"$revealedMessage\"",
                  style: GoogleFonts.quicksand(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFE0F2FE),
                    fontStyle: FontStyle.italic,
                    height: 1.35,
                  ),
                  textAlign: TextAlign.center,
                ),
              ).animate().fadeIn(duration: 500.ms, delay: 200.ms).slideY(begin: 0.1, end: 0),

              const Spacer(),

              // Cheering Mascot Illustration
              SizedBox(
                width: 210,
                height: 210,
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
                        widget.onDone();
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => ReminderCompletedScreen(
                              taskTitle: widget.task.title,
                              mascotId: widget.task.mascotId,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        foregroundColor: Colors.white,
                        elevation: 3,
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
                      onPressed: _showSnoozeOptions,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFA726),
                        foregroundColor: Colors.white,
                        elevation: 3,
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
                      onPressed: widget.onOpen ?? () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white30, width: 1.2),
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
