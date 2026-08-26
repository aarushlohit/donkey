import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/tasks/data/task_repository.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/tasks/presentation/screens/reminder_arrived_screen.dart';
import 'package:donkey/shared/widgets/donkey_drawer.dart';
import 'package:donkey/features/notifications/presentation/screens/notification_center_sheet.dart';

// ─────────────────────────────────────────────────────────────────────────────
// CompanionHomeScreen
//
// Layout architecture:
//   SafeArea → Column (non-scrollable)
//     ├── _HomeHeader            (fixed height)
//     ├── _GreetingSection       (fixed height)
//     └── Expanded               (fills all remaining screen height)
//          └── Stack
//               ├── hero image   (Positioned.fill, BoxFit.contain top-center)
//               ├── bottom fade  (gradient to cream)
//               └── reminder card (Positioned bottom)
//
// This guarantees zero dead space on all screen sizes.
// ─────────────────────────────────────────────────────────────────────────────
class CompanionHomeScreen extends StatelessWidget {
  final VoidCallback? onOpenCreateTask;
  final VoidCallback? onOpenSchedule;
  final Function(int tabIndex)? onNavigateTab;

  const CompanionHomeScreen({
    super.key,
    this.onOpenCreateTask,
    this.onOpenSchedule,
    this.onNavigateTab,
  });

  String _greetingText(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _greetingEmoji(int hour) => hour < 17 ? '☀️' : '🌙';

  @override
  Widget build(BuildContext context) {
    final authRepo = context.watch<AuthRepository>();
    final rawName = authRepo.currentUser?.displayName;
    final userName = (rawName != null && rawName.isNotEmpty) ? rawName : 'Lohit';

    final taskRepo = context.watch<TaskRepository>();
    final liveTasks = taskRepo.tasks;

    final hour = DateTime.now().hour;

    final displayTasks = liveTasks.isNotEmpty
        ? liveTasks
        : [
            TaskModel(
              id: 'mock_1',
              title: 'Lunch Time 🍱',
              category: 'Food',
              time: 'Today, 1:00 PM',
              mascotId: 'mochi',
              cuteMessage: "Don't skip your lunch! 🍲",
            ),
            TaskModel(
              id: 'mock_2',
              title: 'NPTEL Assignment 📚',
              category: 'Study',
              time: 'Sun, 6:00 PM',
              mascotId: 'mimi',
              cuteMessage: "Let's complete your assignment together! 📖",
            ),
            TaskModel(
              id: 'mock_3',
              title: 'Night Tablet 💊',
              category: 'Health',
              time: 'Today, 9:30 PM',
              mascotId: 'bunny',
              cuteMessage: "Stay healthy and take your vitamins! 💊",
            ),
          ];

    final hasUnread = liveTasks.any((t) => !t.isCompleted);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      drawer: DonkeyDrawer(
        onNavigateTab: (idx) {
          if (onNavigateTab != null) onNavigateTab!(idx);
        },
        onOpenCreateTask: onOpenCreateTask,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── HEADER ───────────────────────────────────────────────────
            _HomeHeader(
              hasUnread: hasUnread,
              onOpenNotifications: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (ctx) => const NotificationCenterSheet(),
                );
              },
            ),

            // ── GREETING ─────────────────────────────────────────────────
            _GreetingSection(
              greeting: _greetingText(hour),
              userName: userName,
              emoji: _greetingEmoji(hour),
            ),

            const SizedBox(height: 4),

            // ── HERO + REMINDER (fills remaining screen height) ───────────
            Expanded(
              child: Padding(
                // Bottom padding creates breathing room between card and navbar
                padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // ── Hero illustration: full zone, no crop ─────────────
                    Positioned.fill(
                      child: Image.asset(
                        'assets/mascots/dashboard.png',
                        fit: BoxFit.contain,
                        alignment: Alignment.topCenter,
                        semanticLabel: 'Donkey study room',
                      ),
                    ),

                    // ── Soft bottom-fade so card blends into cream bg ─────
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: 120,
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Color(0xCCFAF6F0),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // ── Upcoming Reminders card ───────────────────────────
                    Positioned(
                      bottom: 0,
                      left: 16,
                      right: 16,
                      child: _UpcomingRemindersCard(
                        tasks: displayTasks,
                        liveTasks: liveTasks,
                        userName: userName,
                        taskRepo: taskRepo,
                        onSeeAll: onOpenSchedule,
                        onAdd: onOpenCreateTask,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header
// ─────────────────────────────────────────────────────────────────────────────
class _HomeHeader extends StatelessWidget {
  final bool hasUnread;
  final VoidCallback onOpenNotifications;

  const _HomeHeader({
    required this.hasUnread,
    required this.onOpenNotifications,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu_rounded, color: Color(0xFF4A3728), size: 26),
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
          Text(
            "DONKEY",
            style: GoogleFonts.fredoka(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: const Color(0xFF5D3A1A),
            ),
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF4A3728), size: 26),
                onPressed: onOpenNotifications,
              ),
              if (hasUnread)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.donkeyBlue,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Greeting
// ─────────────────────────────────────────────────────────────────────────────
class _GreetingSection extends StatelessWidget {
  final String greeting;
  final String userName;
  final String emoji;

  const _GreetingSection({
    required this.greeting,
    required this.userName,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          "$greeting, $userName! $emoji",
          textAlign: TextAlign.center,
          style: GoogleFonts.fredoka(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF3E2723),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Ready for a wonderful day?",
          textAlign: TextAlign.center,
          style: GoogleFonts.quicksand(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF5D4037),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Upcoming Reminders Card
// ─────────────────────────────────────────────────────────────────────────────
class _UpcomingRemindersCard extends StatelessWidget {
  final List<TaskModel> tasks;
  final List<TaskModel> liveTasks;
  final String userName;
  final TaskRepository taskRepo;
  final VoidCallback? onSeeAll;
  final VoidCallback? onAdd;

  const _UpcomingRemindersCard({
    required this.tasks,
    required this.liveTasks,
    required this.userName,
    required this.taskRepo,
    this.onSeeAll,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Card surface
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE8DFD8), width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0C4A3728),
                blurRadius: 16,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header row
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Upcoming Reminders",
                      style: GoogleFonts.fredoka(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF3E2723),
                      ),
                    ),
                    GestureDetector(
                      onTap: onSeeAll,
                      child: Text(
                        "See all",
                        style: GoogleFonts.quicksand(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF4F8FD8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(color: Color(0xFFF0EAE4), height: 1),

              // Reminder rows
              ...List.generate(tasks.take(3).length, (index) {
                final task = tasks[index];
                final isLast = index == tasks.take(3).length - 1;
                return Column(
                  children: [
                    _ReminderRow(
                      task: task,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReminderArrivedScreen(
                              task: task,
                              userName: userName,
                              onDone: () {
                                if (liveTasks.isNotEmpty) {
                                  taskRepo.toggleTaskComplete(task.id);
                                }
                              },
                              onSnooze: (minutes) {
                                if (liveTasks.isNotEmpty) {
                                  taskRepo.snoozeTask(task.id, minutes: minutes);
                                }
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text("${task.title} snoozed $minutes min ⏳"),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                    if (!isLast)
                      const Divider(
                        color: Color(0xFFF0EAE4),
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                      ),
                  ],
                );
              }),

              const SizedBox(height: 10),
            ],
          ),
        ),

        // Floating + button
        Positioned(
          right: 14,
          bottom: 10,
          child: GestureDetector(
            onTap: onAdd,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFF6FA8E8),
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x406FA8E8),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Single Reminder Row
// ─────────────────────────────────────────────────────────────────────────────
class _ReminderRow extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onTap;

  const _ReminderRow({required this.task, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final avatarAsset = "assets/mascots/Avatars/${task.mascotId}.png";

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: Image.asset(
                avatarAsset,
                fit: BoxFit.contain,
                errorBuilder: (ctx, err, st) => CircleAvatar(
                  backgroundColor: AppColors.donkeyBlueLight,
                  child: const Icon(Icons.pets,
                      size: 20, color: AppColors.donkeyBlue),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: task.isCompleted
                          ? AppColors.warmBrownSubtle
                          : const Color(0xFF3E2723),
                      decoration:
                          task.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    task.time,
                    style: GoogleFonts.quicksand(
                      fontSize: 12,
                      color: const Color(0xFF795548),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
