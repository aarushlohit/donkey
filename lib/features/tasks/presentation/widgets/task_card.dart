import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/shared/widgets/donkey_avatar.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onToggleComplete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    final mascot = MascotRegistry.getById(task.mascotId);
    final isDone = task.isCompleted;

    return AnimatedContainer(
      duration: AppAnimations.fast,
      decoration: BoxDecoration(
        color: isDone ? AppColors.ivorySurface : AppColors.cardSurface,
        borderRadius: BorderRadius.circular(AppRadius.r20),
        border: Border.all(
          color: isDone
              ? AppColors.borderSoft
              : mascot.primaryColor.withValues(alpha: 0.25),
          width: 1.2,
        ),
        boxShadow: isDone ? [] : AppShadows.soft,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Mascot Squircle Avatar
            DonkeyAvatar(
              mascot: mascot,
              size: 50,
              borderRadius: AppRadius.r16,
              state: isDone ? 'happy' : 'idle',
            ),
            const SizedBox(width: 14),

            // Task details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDone
                          ? AppColors.warmBrownSubtle
                          : AppColors.textDark,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      decorationColor: AppColors.warmBrownSubtle,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (task.cuteMessage.isNotEmpty &&
                      task.cuteMessage != "You've got this! 💗") ...[
                    const SizedBox(height: 2),
                    Text(
                      '"${task.cuteMessage}"',
                      style: TextStyle(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: isDone
                            ? AppColors.warmBrownSubtle
                            : mascot.primaryColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${task.time} · ${task.repeatRule}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.warmBrownLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),

            // Circular done button
            GestureDetector(
              onTap: onToggleComplete,
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: AppAnimations.fast,
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDone ? AppColors.donkeyBlue : Colors.transparent,
                  border: Border.all(
                    color: isDone
                        ? AppColors.donkeyBlue
                        : AppColors.warmBrownSubtle,
                    width: 2,
                  ),
                ),
                child: isDone
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 18,
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

