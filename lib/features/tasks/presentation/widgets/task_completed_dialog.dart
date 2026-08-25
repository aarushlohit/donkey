import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';
import 'package:donkey/shared/widgets/donkey_badge.dart';

class TaskCompletedDialog extends StatelessWidget {
  final String mascotId;
  final String taskTitle;
  final VoidCallback onClose;

  const TaskCompletedDialog({
    super.key,
    required this.mascotId,
    required this.taskTitle,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final mascot = MascotRegistry.getById(mascotId);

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
            // Top Badge
            const DonkeyBadge(
              text: "COMPLETED 🎉",
              type: DonkeyBadgeType.success,
            ),
            const SizedBox(height: 12),

            // Title
            const Text(
              "Great Job! 🌟",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppColors.warmBrown,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              "$taskTitle complete 💗",
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.warmBrownLight,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Celebration Mascot Artwork
            SizedBox(
              width: 150,
              height: 150,
              child: Image.asset(
                mascot.assetForState("celebration"),
                fit: BoxFit.contain,
                semanticLabel: '${mascot.name} celebration',
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  mascot.assetForState('idle'),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 14),

            // XP and Streak Badges Row
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DonkeyBadge(
                  text: "+10 XP",
                  type: DonkeyBadgeType.primary,
                  icon: Icons.star_rounded,
                ),
                SizedBox(width: 8),
                DonkeyBadge(
                  text: "Streak +1",
                  type: DonkeyBadgeType.warning,
                  emoji: "🔥",
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Speech bubble
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(AppRadius.r20),
                border: Border.all(color: AppColors.borderSoft, width: 1.2),
                boxShadow: AppShadows.soft,
              ),
              child: Text(
                "\"You did amazing! ${mascot.name} is super proud of you! 💗\"",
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

            // Done Button
            DonkeyButton(
              text: "Awesome! 💖",
              onPressed: onClose,
              height: 50,
            ),
          ],
        ),
      ),
    );
  }
}

