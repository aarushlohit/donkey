import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/domain/models/mascot_profile.dart';
import 'package:donkey/shared/widgets/donkey_avatar.dart';

class DonkeyCompanionCard extends StatelessWidget {
  final MascotProfile mascot;
  final bool isSelected;
  final VoidCallback onTap;
  final bool showRadio;

  const DonkeyCompanionCard({
    super.key,
    required this.mascot,
    required this.isSelected,
    required this.onTap,
    this.showRadio = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppAnimations.fast,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? mascot.lightColor : AppColors.cardSurface,
          borderRadius: BorderRadius.circular(AppRadius.r20),
          border: Border.all(
            color: isSelected ? mascot.primaryColor : AppColors.borderSoft,
            width: isSelected ? 2.0 : 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: mascot.primaryColor.withValues(alpha: 0.15),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  )
                ]
              : AppShadows.soft,
        ),
        child: Row(
          children: [
            DonkeyAvatar(
              mascot: mascot,
              size: 54,
              borderRadius: AppRadius.r16,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        "${mascot.name} — ${mascot.displayName == 'Mimi' ? 'Cat' : mascot.displayName == 'Mochi' ? 'Teddy' : mascot.displayName == 'Bunny' ? 'Rabbit' : mascot.displayName == 'Panda' ? 'Panda' : mascot.displayName == 'Puppy' ? 'Dog' : 'Donkey'}",
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: isSelected ? mascot.primaryColor : AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    mascot.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? mascot.primaryColor.withValues(alpha: 0.9)
                          : AppColors.warmBrownLight,
                    ),
                  ),
                ],
              ),
            ),
            if (showRadio) ...[
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: AppAnimations.fast,
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? mascot.primaryColor : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? mascot.primaryColor : AppColors.warmBrownSubtle,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
