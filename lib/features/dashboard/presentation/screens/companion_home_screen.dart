import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/mascots/domain/models/mascot_profile.dart';
import 'package:donkey/features/tasks/data/task_repository.dart';
import 'package:donkey/features/tasks/presentation/widgets/task_card.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/shared/widgets/donkey_top_bar.dart';
import 'package:donkey/shared/widgets/donkey_section_header.dart';
import 'package:donkey/shared/widgets/donkey_progress_bar.dart';
import 'package:donkey/shared/widgets/donkey_empty_state.dart';

class CompanionHomeScreen extends StatelessWidget {
  final VoidCallback? onOpenCreateTask;
  final VoidCallback? onOpenSchedule;

  const CompanionHomeScreen({
    super.key,
    this.onOpenCreateTask,
    this.onOpenSchedule,
  });

  String _greetingForHour(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _greetingEmoji(int hour) {
    if (hour < 12) return '☀️';
    if (hour < 17) return '🌤️';
    return '🌙';
  }

  @override
  Widget build(BuildContext context) {
    final authRepo = context.watch<AuthRepository>();
    final userName = authRepo.currentUser?.displayName ?? 'Friend';
    final userMascotId = authRepo.currentUser?.avatarMascotId ?? 'donkey';
    final mascot = MascotRegistry.getById(userMascotId);

    final taskRepo = context.watch<TaskRepository>();
    final todayTasks = taskRepo.getDueTasksForDate(DateTime.now());
    final totalCount = todayTasks.length;
    final completedCount = todayTasks.where((t) => t.isCompleted).length;
    final progress = totalCount == 0 ? 0.0 : completedCount / totalCount;

    final hour = DateTime.now().hour;
    final greeting = _greetingForHour(hour);
    final emoji = _greetingEmoji(hour);

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: DonkeyTopBar(
        title: 'DONKEY',
        isRootHeader: true,
        showNotificationBell: true,
        hasUnreadNotifications: todayTasks.isNotEmpty && completedCount < totalCount,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.xs),
              Text(
                '$greeting, $userName! $emoji',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.warmBrown,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Ready for a wonderful day?',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.warmBrownLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _HeroMascotCard(
                mascot: mascot,
                onTap: onOpenCreateTask,
              ),
              const SizedBox(height: AppSpacing.lg),
              DonkeySectionHeader(
                title: 'UPCOMING REMINDERS',
                actionLabel: onOpenSchedule != null ? 'See all' : null,
                onAction: onOpenSchedule,
              ),
              const SizedBox(height: 12),
              if (totalCount > 0) ...[
                DonkeyProgressBar(
                  progress: progress,
                  completedCount: completedCount,
                  totalCount: totalCount,
                ),
                const SizedBox(height: 16),
              ],
              if (todayTasks.isEmpty)
                DonkeyEmptyState(
                  title: 'No little reminders yet.',
                  subtitle: "Tap + and we'll make your first one! 🌸",
                  buttonText: 'Add First Reminder 🌸',
                  onButtonPressed: onOpenCreateTask,
                  showMascot: false,
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: todayTasks.length,
                  separatorBuilder: (context2, index2) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final task = todayTasks[index];
                    return TaskCard(
                      task: task,
                      onToggleComplete: () =>
                          taskRepo.toggleTaskComplete(task.id),
                    );
                  },
                ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: onOpenCreateTask,
        backgroundColor: AppColors.donkeyBlue,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
      ),
    );
  }
}

// ─── Hero Mascot Card ────────────────────────────────────────────────────────

class _HeroMascotCard extends StatelessWidget {
  final MascotProfile mascot;
  final VoidCallback? onTap;

  const _HeroMascotCard({
    required this.mascot,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Companion-aware hero quote
    final heroQuote = _getHeroQuote(mascot.id);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFF3EFE6),
          borderRadius: BorderRadius.circular(AppRadius.r24),
          border: Border.all(
            color: AppColors.borderSoft,
            width: 1.2,
          ),
          boxShadow: AppShadows.soft,
        ),
        clipBehavior: Clip.hardEdge,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 380;

            if (isWide) {
              return Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Left Text Column
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: mascot.lightColor,
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Text(
                              '${mascot.name} says 💗',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: mascot.primaryColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '"$heroQuote"',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.warmBrown,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Your tiny friend is here. 🌸',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.warmBrownLight,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Right: Complete dashboard scene
                    Expanded(
                      flex: 6,
                      child: SizedBox(
                        height: 185,
                        child: Image.asset(
                          'assets/mascots/dashboard.png',
                          fit: BoxFit.contain,
                          alignment: Alignment.centerRight,
                          semanticLabel: 'Donkey study room dashboard illustration',
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            // Compact/Narrow phone layout
            return Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: mascot.lightColor,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      '${mascot.name} says 💗',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: mascot.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '"$heroQuote"',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.warmBrown,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: Image.asset(
                      'assets/mascots/dashboard.png',
                      fit: BoxFit.contain,
                      semanticLabel: 'Donkey study room dashboard illustration',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your tiny friend is here. 🌸',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.warmBrownLight,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _getHeroQuote(String mascotId) {
    switch (mascotId) {
      case 'mimi':
        return 'Stay curious, stay clever!\nOne task at a time. 📚';
      case 'mochi':
        return 'Take it slow and steady.\nYou\'re doing amazing! 🍵';
      case 'bunny':
        return 'Breathe in. Breathe out.\nYou\'ve got this! 🌿';
      case 'panda':
        return 'Rest when you need to.\nProgress is progress! 🐼';
      case 'puppy':
        return 'Let\'s go! Every step counts.\nYou\'re unstoppable! 🏃';
      case 'donkey':
      default:
        return 'One little step at a time.\nConquering today with you! 🫏';
    }
  }
}
