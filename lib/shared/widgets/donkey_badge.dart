import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';

enum DonkeyBadgeType { success, warning, danger, neutral, primary, companion }

class DonkeyBadge extends StatelessWidget {
  final String text;
  final DonkeyBadgeType type;
  final IconData? icon;
  final String? emoji;
  final Color? customColor;
  final Color? customBgColor;

  const DonkeyBadge({
    super.key,
    required this.text,
    this.type = DonkeyBadgeType.neutral,
    this.icon,
    this.emoji,
    this.customColor,
    this.customBgColor,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;

    switch (type) {
      case DonkeyBadgeType.success:
        bg = customBgColor ?? AppColors.successLight;
        fg = customColor ?? AppColors.success;
        break;
      case DonkeyBadgeType.warning:
        bg = customBgColor ?? AppColors.warningLight;
        fg = customColor ?? AppColors.warning;
        break;
      case DonkeyBadgeType.danger:
        bg = customBgColor ?? AppColors.dangerLight;
        fg = customColor ?? AppColors.danger;
        break;
      case DonkeyBadgeType.primary:
        bg = customBgColor ?? AppColors.donkeyBlueLight;
        fg = customColor ?? AppColors.donkeyBlue;
        break;
      case DonkeyBadgeType.companion:
      case DonkeyBadgeType.neutral:
        bg = customBgColor ?? AppColors.borderSubtle;
        fg = customColor ?? AppColors.warmBrown;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: fg.withValues(alpha: 0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (emoji != null) ...[
            Text(emoji!, style: const TextStyle(fontSize: 11)),
            const SizedBox(width: 4),
          ] else if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
