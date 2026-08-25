import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';

class DonkeyProgressBar extends StatelessWidget {
  final double progress;
  final int completedCount;
  final int totalCount;
  final bool showLabels;

  const DonkeyProgressBar({
    super.key,
    required this.progress,
    required this.completedCount,
    required this.totalCount,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final percentage = (clamped * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabels) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completedCount of $totalCount completed',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.warmBrownLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '$percentage%',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.donkeyBlue,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Container(
          height: 10,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.borderSoft,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  AnimatedContainer(
                    duration: AppAnimations.normal,
                    curve: Curves.easeOutCubic,
                    width: constraints.maxWidth * clamped,
                    height: 10,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.donkeyBlue,
                          Color(0xFF7FA7E0),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.donkeyBlue.withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
