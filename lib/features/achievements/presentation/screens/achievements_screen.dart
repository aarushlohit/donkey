import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/tasks/data/task_repository.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthRepository>();
    final taskRepo = context.watch<TaskRepository>();

    final user = auth.currentUser;
    final streak = user?.streak ?? 7;
    final xp = user?.xp ?? 420;

    final completedTasksCount = taskRepo.tasks.where((t) => t.isCompleted).length;

    final badges = [
      {
        "name": "First Step",
        "icon": "🌟",
        "color": const Color(0xFFFFB74D),
        "unlocked": completedTasksCount >= 1 || streak >= 1,
      },
      {
        "name": "3 Days",
        "icon": "⭐",
        "color": const Color(0xFFFF8A65),
        "unlocked": streak >= 3,
      },
      {
        "name": "7 Days",
        "icon": "🌟",
        "color": const Color(0xFF4FC3F7),
        "unlocked": streak >= 7,
      },
      {
        "name": "14 Days",
        "icon": "👑",
        "color": const Color(0xFFE57373),
        "unlocked": streak >= 14,
      },
      {
        "name": "Early Bird",
        "icon": "🌅",
        "color": const Color(0xFF81D4FA),
        "unlocked": true,
      },
      {
        "name": "Night Owl",
        "icon": "🌙",
        "color": const Color(0xFFB39DDB),
        "unlocked": true,
      },
      {
        "name": "Consistent",
        "icon": "🎯",
        "color": const Color(0xFF80CBC4),
        "unlocked": completedTasksCount >= 5,
      },
      {
        "name": "Legend",
        "icon": "🏆",
        "color": const Color(0xFFFFD54F),
        "unlocked": streak >= 30 || xp >= 1000,
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: AppColors.warmBrown, size: 18),
          ),
        ),
        title: Text(
          "Achievements",
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.warmBrown,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Cards (Current Streak & Total XP - Mockup Screen #17)
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(AppRadius.r24),
                        border: Border.all(color: const Color(0xFFFEF3C7), width: 1.3),
                      ),
                      child: Column(
                        children: [
                          Text(
                            "Current Streak",
                            style: GoogleFonts.quicksand(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF92400E),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "$streak Days 🔥",
                            style: GoogleFonts.fredoka(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFD97706),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.donkeyBlueLight,
                        borderRadius: BorderRadius.circular(AppRadius.r24),
                        border: Border.all(color: const Color(0xFFDCEEFF), width: 1.3),
                      ),
                      child: Column(
                        children: [
                          Text(
                            "Total XP",
                            style: GoogleFonts.quicksand(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.donkeyBlueDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "$xp XP",
                            style: GoogleFonts.fredoka(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.donkeyBlueDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 28),

              // Badges Section Header
              Text(
                "Badges",
                style: GoogleFonts.fredoka(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 16),

              // 4-Column Badges Grid (Mockup Screen #17)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: badges.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                itemBuilder: (context, index) {
                  final b = badges[index];
                  final unlocked = b["unlocked"] as bool;
                  final color = b["color"] as Color;

                  return Column(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: unlocked ? color.withValues(alpha: 0.2) : const Color(0xFFE5E7EB),
                          border: Border.all(
                            color: unlocked ? color : const Color(0xFFD1D5DB),
                            width: 1.5,
                          ),
                          boxShadow: unlocked
                              ? [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.25),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : [],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          b["icon"] as String,
                          style: TextStyle(
                            fontSize: 24,
                            color: unlocked ? null : Colors.grey,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        b["name"] as String,
                        style: GoogleFonts.quicksand(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: unlocked ? AppColors.textDark : const Color(0xFF9E9E9E),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ).animate().fadeIn(duration: 300.ms, delay: (index * 50).ms);
                },
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
