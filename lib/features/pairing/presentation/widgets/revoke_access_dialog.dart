import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class RevokeAccessDialog extends StatelessWidget {
  final String userName;

  const RevokeAccessDialog({
    super.key,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    final mochi = MascotRegistry.mochi;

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
            const Text(
              "Revoke Access?",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppColors.warmBrown,
              ),
            ),
            const SizedBox(height: 16),

            // Calm/Sad Mascot Illustration
            SizedBox(
              width: 120,
              height: 120,
              child: Image.asset(
                mochi.assetForState("idle"),
                fit: BoxFit.contain,
                semanticLabel: 'Mochi idle mascot illustration',
              ),
            ),
            const SizedBox(height: 16),

            Text(
              "Are you sure you want to remove\n$userName from your circle?",
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: AppColors.warmBrown,
                height: 1.3,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            const Text(
              "They will no longer be able to send you reminders or cheer notes.",
              style: TextStyle(
                fontSize: 12,
                color: AppColors.warmBrownLight,
                height: 1.3,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            DonkeyButton.danger(
              text: "Revoke Access",
              height: 48,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 8),

            DonkeyButton.ghost(
              text: "Cancel",
              height: 44,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

