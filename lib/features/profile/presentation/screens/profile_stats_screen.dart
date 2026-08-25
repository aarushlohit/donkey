import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/shared/widgets/donkey_top_bar.dart';
import 'package:donkey/shared/widgets/donkey_avatar.dart';
import 'package:donkey/shared/widgets/donkey_badge.dart';

class ProfileStatsScreen extends StatelessWidget {
  const ProfileStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: DonkeyTopBar(
        title: "Profile & Stats",
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.warmBrown),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // User Card Header
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.borderSoft, width: 1.2),
                  boxShadow: AppShadows.soft,
                ),
                child: const Row(
                  children: [
                    DonkeyAvatar(
                      mascotId: 'donkey',
                      size: 60,
                      borderRadius: AppRadius.r20,
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "Aria 🌸",
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                  color: AppColors.textDark,
                                ),
                              ),
                              SizedBox(width: 8),
                              DonkeyBadge(
                                text: "Level 4",
                                type: DonkeyBadgeType.primary,
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Keep going, you're doing great! ☀️",
                            style: TextStyle(fontSize: 12, color: AppColors.warmBrownLight, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Level, XP, Hearts Stats Box
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.borderSoft, width: 1.2),
                  boxShadow: AppShadows.soft,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatColumn(label: "Level", value: "4", color: AppColors.donkeyBlue),
                    _StatColumn(label: "XP", value: "420", color: AppColors.mochiOrange),
                    _StatColumn(label: "Hearts", value: "56", color: AppColors.mimiPink),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Weekly Progress Stats Box
              const Text(
                "THIS WEEK'S SUMMARY",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.borderSoft, width: 1.2),
                  boxShadow: AppShadows.soft,
                ),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatColumn(label: "Completed", value: "14", color: AppColors.success),
                        _StatColumn(label: "Snoozed", value: "2", color: AppColors.warning),
                        _StatColumn(label: "Missed", value: "0", color: AppColors.danger),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Divider(color: AppColors.borderSoft, height: 1),
                    const SizedBox(height: 16),

                    // Weekly completion bars
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _DayBar(day: "M", height: 40, active: true),
                        _DayBar(day: "T", height: 55, active: true),
                        _DayBar(day: "W", height: 35, active: true),
                        _DayBar(day: "T", height: 60, active: true),
                        _DayBar(day: "F", height: 45, active: true),
                        _DayBar(day: "S", height: 65, active: true),
                        _DayBar(day: "S", height: 25, active: false),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.warmBrownLight, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color)),
      ],
    );
  }
}

class _DayBar extends StatelessWidget {
  final String day;
  final double height;
  final bool active;

  const _DayBar({
    required this.day,
    required this.height,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 24,
          height: height,
          decoration: BoxDecoration(
            color: active ? AppColors.donkeyBlue : AppColors.borderSoft,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          day,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: active ? AppColors.textDark : AppColors.warmBrownSubtle,
          ),
        ),
      ],
    );
  }
}

