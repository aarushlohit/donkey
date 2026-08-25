import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class ReminderReceivedDialog extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onDone;
  final VoidCallback onSnooze;
  final VoidCallback onOpen;

  const ReminderReceivedDialog({
    super.key,
    required this.task,
    required this.onDone,
    required this.onSnooze,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final mascot = MascotRegistry.getById(task.mascotId);
    final msg = task.cuteMessage.isNotEmpty
        ? task.cuteMessage
        : "Hey there! Time to take care of this little reminder! 🌸";

    return Dialog(
      backgroundColor: AppColors.warmCream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.r28),
        side: const BorderSide(color: AppColors.borderSoft, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Tag
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: mascot.lightColor,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: mascot.primaryColor.withValues(alpha: 0.3), width: 1),
              ),
              child: Text(
                "REMINDER TIME ⏰",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: mascot.primaryColor,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Task title
            Text(
              task.title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppColors.warmBrown,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Mascot Illustration
            SizedBox(
              width: 150,
              height: 150,
              child: Image.asset(
                mascot.assetForState(task.category.toLowerCase()),
                fit: BoxFit.contain,
                semanticLabel: '${mascot.name} reminder',
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  mascot.assetForState('idle'),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Speech bubble
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(AppRadius.r20),
                border: Border.all(color: AppColors.borderSoft, width: 1.2),
                boxShadow: AppShadows.soft,
              ),
              child: Text(
                "\"$msg\"",
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmBrown,
                  height: 1.35,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 20),

            // Primary Action: I'll do it now!
            DonkeyButton(
              text: "I'll do it now! ✨",
              onPressed: onDone,
              height: 50,
            ),
            const SizedBox(height: 10),

            // Secondary Action: Snooze 10m
            DonkeyButton.outline(
              text: "Snooze 10m ⏳",
              onPressed: onSnooze,
              height: 46,
            ),
          ],
        ),
      ),
    );
  }
}

