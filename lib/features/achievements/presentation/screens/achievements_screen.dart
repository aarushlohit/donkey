import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/shared/widgets/donkey_top_bar.dart';
import 'package:donkey/shared/widgets/donkey_progress_bar.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final badges = [
      {"icon": "🌟", "name": "First Step", "desc": "Completed first reminder", "unlocked": true},
      {"icon": "🔥", "name": "7 Days Streak", "desc": "Kept 7 day routine", "unlocked": true},
      {"icon": "📚", "name": "Study Master", "desc": "Finished 10 study tasks", "unlocked": true},
      {"icon": "🌙", "name": "Night Owl", "desc": "Completed evening routine", "unlocked": true},
      {"icon": "🍲", "name": "Healthy Food", "desc": "Tracked meals for 5 days", "unlocked": true},
      {"icon": "👑", "name": "Donkey Master", "desc": "Unlock all companions", "unlocked": false},
      {"icon": "🏆", "name": "Legend", "desc": "Reach 30 days streak", "unlocked": false},
      {"icon": "💫", "name": "Star Friend", "desc": "Send 5 circle reminders", "unlocked": true},
    ];

    final unlockedCount = badges.where((b) => b["unlocked"] == true).length;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: DonkeyTopBar(
        title: "Achievements",
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.warmBrown),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Level & Progress Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFFF0D6),
                      Color(0xFFFFE8C2),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.mochiOrange.withValues(alpha: 0.3), width: 1.5),
                  boxShadow: AppShadows.soft,
                ),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Level 4 · Explorer 🌟",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppColors.warmBrown,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              "420 / 500 XP to Level 5",
                              style: TextStyle(fontSize: 12, color: AppColors.warmBrownLight, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        Text("🔥 7 Days", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.mochiOrange)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    DonkeyProgressBar(
                      progress: 0.84,
                      completedCount: unlockedCount,
                      totalCount: badges.length,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Badges Section
              const Text(
                "UNLOCKED BADGES",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 12),

              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: badges.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final b = badges[index];
                  final unlocked = b["unlocked"] as bool;

                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: unlocked ? AppColors.cardSurface : AppColors.cardSurface.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(AppRadius.r20),
                      border: Border.all(
                        color: unlocked ? AppColors.borderSoft : AppColors.borderSubtle,
                        width: 1.2,
                      ),
                      boxShadow: unlocked ? AppShadows.soft : [],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: unlocked ? AppColors.donkeyBlueLight : AppColors.borderSoft,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            b["icon"] as String,
                            style: TextStyle(
                              fontSize: 22,
                              color: unlocked ? null : Colors.grey,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                b["name"] as String,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: unlocked ? AppColors.textDark : AppColors.warmBrownSubtle,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                b["desc"] as String,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: unlocked ? AppColors.warmBrownLight : AppColors.warmBrownSubtle,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (unlocked)
                          const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 22)
                        else
                          const Icon(Icons.lock_outline_rounded, color: AppColors.warmBrownSubtle, size: 20),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}

