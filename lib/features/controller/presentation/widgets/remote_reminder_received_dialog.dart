import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';
import 'package:donkey/shared/widgets/donkey_badge.dart';

class RemoteReminderReceivedDialog extends StatelessWidget {
  final String senderName;
  final String taskTitle;
  final String mascotId;
  final String message;
  final VoidCallback onDone;
  final VoidCallback onSnooze;
  final VoidCallback onOpen;

  const RemoteReminderReceivedDialog({
    super.key,
    required this.senderName,
    required this.taskTitle,
    required this.mascotId,
    required this.message,
    required this.onDone,
    required this.onSnooze,
    required this.onOpen,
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
            DonkeyBadge(
              text: "From $senderName ❤️",
              type: DonkeyBadgeType.primary,
              emoji: "💌",
            ),
            const SizedBox(height: 12),

            // Title
            Text(
              taskTitle,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppColors.warmBrown,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Delivery Companion Artwork
            SizedBox(
              width: 140,
              height: 140,
              child: Image.asset(
                mascot.assetForState("happy"),
                fit: BoxFit.contain,
                semanticLabel: '${mascot.name} reminder',
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  mascot.assetForState('idle'),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Speech note from friend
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
                "\"$message\"",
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

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: DonkeyButton(
                    text: "Done! ✨",
                    onPressed: onDone,
                    height: 48,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DonkeyButton.outline(
                    text: "Snooze",
                    onPressed: onSnooze,
                    height: 48,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

