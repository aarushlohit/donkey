import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/tasks/data/task_repository.dart';
import 'package:donkey/features/tasks/presentation/widgets/task_card.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/mascots/domain/services/character_message_engine.dart';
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
              const Text(
                'Good morning, Aria! ☀️',
                style: TextStyle(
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
              _HeroMascotCard(onTap: onOpenCreateTask),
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
                  mascotId: 'donkey',
                  mascotState: 'idle',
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
  final VoidCallback? onTap;

  const _HeroMascotCard({this.onTap});

  @override
  Widget build(BuildContext context) {
    final userMascotId =
        context.watch<AuthRepository>().currentUser?.avatarMascotId ?? 'mimi';
    final mascot = MascotRegistry.getById(userMascotId);
    final heroQuote = CharacterMessageEngine.getHeroQuote(mascot.id);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 195,
        decoration: BoxDecoration(
          color: mascot.lightColor,
          borderRadius: BorderRadius.circular(AppRadius.r24),
          border: Border.all(
            color: mascot.primaryColor.withValues(alpha: 0.25),
            width: 1.2,
          ),
          boxShadow: AppShadows.soft,
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // Background accent circle
            Positioned(
              right: -40,
              bottom: -40,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: mascot.primaryColor.withValues(alpha: 0.08),
                ),
              ),
            ),

            // Left: text content
            Positioned(
              left: AppSpacing.md,
              top: AppSpacing.md,
              right: 165,
              bottom: AppSpacing.md,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: mascot.primaryColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${mascot.name} says 💗',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: mascot.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '"$heroQuote"',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warmBrown,
                      height: 1.35,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Your tiny friend is here. 🌸',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.warmBrownLight,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Right: LARGE mascot PNG
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 165,
              child: Image.asset(
                mascot.assetForState('study'),
                fit: BoxFit.contain,
                alignment: Alignment.centerRight,
                semanticLabel: '${mascot.name} mascot illustration',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

