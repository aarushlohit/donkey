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

  @override
  Widget build(BuildContext context) {
    final authRepo = context.watch<AuthRepository>();
    final userName = authRepo.currentUser?.displayName ?? 'Aria';
    final userMascotId = authRepo.currentUser?.avatarMascotId ?? 'donkey';
    final mascot = MascotRegistry.getById(userMascotId);

    final taskRepo = context.watch<TaskRepository>();
    final todayTasks = taskRepo.getDueTasksForDate(DateTime.now());
    final totalCount = todayTasks.length;
    final completedCount = todayTasks.where((t) => t.isCompleted).length;
    final progress = totalCount == 0 ? 0.0 : completedCount / totalCount;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: const DonkeyTopBar(
        title: 'DONKEY',
        isRootHeader: true,
        showNotificationBell: true,
        hasUnreadNotifications: true,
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
                'Good morning, $userName! ☀️',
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
                title: "TODAY'S LITTLE THINGS",
                actionLabel: onOpenSchedule != null ? "See all" : null,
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
    const heroQuote = "One little step at a time.\nConquering today with you!";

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
                padding: const EdgeInsets.all(16),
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
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.donkeyBlueLight,
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                            child: const Text(
                              'Donkey says 💗',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.donkeyBlue,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            '"$heroQuote" 🫏💗',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.warmBrown,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 10),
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
                    const SizedBox(width: 12),

                    // Right: Complete dashboard.png scene
                    Expanded(
                      flex: 5,
                      child: SizedBox(
                        height: 165,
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
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.donkeyBlueLight,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: const Text(
                      'Donkey says 💗',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.donkeyBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '"$heroQuote" 🫏💗',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.warmBrown,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 150,
                    width: double.infinity,
                    child: Image.asset(
                      'assets/mascots/dashboard.png',
                      fit: BoxFit.contain,
                      semanticLabel: 'Donkey study room dashboard illustration',
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Your tiny friend is here. 🌸',
                    style: TextStyle(
                      fontSize: 11,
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
}


