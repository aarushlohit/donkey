import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class DonkeyEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onButtonPressed;
  final String mascotId;
  final String mascotState;

  final bool showMascot;

  const DonkeyEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.buttonText,
    this.onButtonPressed,
    this.mascotId = 'donkey',
    this.mascotState = 'idle',
    this.showMascot = true,
  });

  @override
  Widget build(BuildContext context) {
    final mascot = MascotRegistry.getById(mascotId);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showMascot) ...[
            SizedBox(
              width: 130,
              height: 130,
              child: Image.asset(
                mascot.assetForState(mascotState),
                fit: BoxFit.contain,
                semanticLabel: '${mascot.name} empty state illustration',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 17,
              color: AppColors.warmBrown,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.warmBrownLight,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ),
          if (buttonText != null && onButtonPressed != null) ...[
            const SizedBox(height: AppSpacing.lg),
            DonkeyButton(
              text: buttonText!,
              onPressed: onButtonPressed,
              isFullWidth: false,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              height: 48,
            ),
          ],
        ],
      ),
    );
  }
}
