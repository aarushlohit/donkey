import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/features/tasks/presentation/screens/reminder_arrived_screen.dart';
import 'package:donkey/features/tasks/presentation/screens/reminder_completed_screen.dart';
import 'package:donkey/shared/widgets/donkey_avatar.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onToggleComplete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggleComplete,
  });

  String _categoryEmoji(String category) {
    switch (category.toLowerCase()) {
      case 'study':
        return '📚';
      case 'food':
        return '🍲';
      case 'health':
        return '💊';
      case 'sleep':
        return '🌙';
      case 'exercise':
        return '🏃';
      default:
        return '✨';
    }
  }

  Color _categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'study':
        return AppColors.donkeyBlue;
      case 'food':
        return AppColors.mochiAmber;
      case 'health':
        return AppColors.bunnyMint;
      case 'sleep':
        return AppColors.pandaLavender;
      case 'exercise':
        return AppColors.puppyGold;
      default:
        return AppColors.mimiPink;
    }
  }

  Color _categoryBg(String category) {
    switch (category.toLowerCase()) {
      case 'study':
        return AppColors.donkeyBlueLight;
      case 'food':
        return AppColors.mochiLight;
      case 'health':
        return AppColors.bunnyLight;
      case 'sleep':
        return AppColors.pandaLight;
      case 'exercise':
        return AppColors.puppyLight;
      default:
        return AppColors.mimiPinkLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final mascot = MascotRegistry.getById(task.mascotId);
    final isDone = task.isCompleted;
    final catEmoji = _categoryEmoji(task.category);
    final catColor = _categoryColor(task.category);
    final catBg = _categoryBg(task.category);

    return GestureDetector(
      onTap: () {
        if (!isDone) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ReminderArrivedScreen(
                task: task,
                onDone: onToggleComplete,
                onSnooze: (minutes) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("${task.title} snoozed for $minutes minutes ⏳")),
                  );
                },
              ),
            ),
          );
        }
      },
      child: AnimatedContainer(
        duration: AppAnimations.fast,
        decoration: BoxDecoration(
          color: isDone ? AppColors.ivorySurface : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.r20),
          border: Border.all(
            color: isDone
                ? AppColors.borderSoft
                : const Color(0xFFE8DFD8),
            width: 1.2,
          ),
          boxShadow: isDone
              ? []
              : [
                  BoxShadow(
                    color: const Color(0x064A3728),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Category emoji pill (left)
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isDone ? AppColors.borderSubtle : catBg,
                  borderRadius: BorderRadius.circular(AppRadius.r12),
                ),
                child: Center(
                  child: Text(
                    catEmoji,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Task details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      task.title,
                      style: GoogleFonts.fredoka(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDone
                            ? AppColors.warmBrownSubtle
                            : const Color(0xFF3E2723),
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        decorationColor: AppColors.warmBrownSubtle,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        // Category label chip
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isDone ? AppColors.borderSubtle : catBg,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            task.category,
                            style: GoogleFonts.quicksand(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isDone ? AppColors.warmBrownSubtle : catColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '· ${task.time}',
                          style: GoogleFonts.quicksand(
                            fontSize: 12,
                            color: const Color(0xFF795548),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Mascot avatar (right)
              DonkeyAvatar(
                mascot: mascot,
                size: 36,
                borderRadius: AppRadius.r12,
                state: isDone ? 'happy' : 'idle',
              ),
              const SizedBox(width: 8),

              // Circular done button
              GestureDetector(
                onTap: () {
                  onToggleComplete();
                  if (!isDone) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ReminderCompletedScreen(
                          taskTitle: task.title,
                          mascotId: task.mascotId,
                        ),
                      ),
                    );
                  }
                },
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: AppAnimations.fast,
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone ? AppColors.donkeyBlue : Colors.transparent,
                    border: Border.all(
                      color: isDone
                          ? AppColors.donkeyBlue
                          : const Color(0xFFBDBDBD),
                      width: 2,
                    ),
                  ),
                  child: isDone
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 16,
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
