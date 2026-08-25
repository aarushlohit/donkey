import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/tasks/data/task_repository.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/tasks/presentation/screens/reminder_arrived_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// CompanionHomeScreen
// Architecture: Stack-based layered composition matching Mockup Screen #3.
//
//   Layer 0 — Cream background
//   Layer 1 — Hero Scene (full-width illustrated room)
//   Layer 2 — Header overlay (☰ DONKEY 🔔)
//   Layer 3 — Greeting overlay
//   Layer 4 — Upcoming Reminders card (overlaps hero bottom)
// ─────────────────────────────────────────────────────────────────────────────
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
    if (hour < 17) return '☀️';
    return '🌙';
  }

  @override
  Widget build(BuildContext context) {
    final authRepo = context.watch<AuthRepository>();
    final rawName = authRepo.currentUser?.displayName;
    final userName = (rawName != null && rawName.isNotEmpty) ? rawName : 'Lohit';

    final taskRepo = context.watch<TaskRepository>();
    final liveTasks = taskRepo.tasks;

    final hour = DateTime.now().hour;
    final greeting = _greetingForHour(hour);
    final emoji = _greetingEmoji(hour);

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

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenW = constraints.maxWidth;
            final screenH = constraints.maxHeight;

            // The hero region: from top down to the point where the reminder card starts.
            // The dashboard.png aspect ratio is W:H = 1199:1312 ≈ 0.914
            // We want it to be full width, so height = width / 0.914
            // But clamp it so it doesn't eat the entire screen.
            final heroWidth = screenW;
            // Target: hero covers ~55–65% of total screen height
            final heroH = (screenH * 0.56).clamp(260.0, 400.0);
            // Card overlaps the hero by this many pixels
            const cardOverlap = 24.0;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── LAYERED HERO REGION ─────────────────────────────────
                  SizedBox(
                    height: heroH + cardOverlap, // Extra space for card overlap
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // ── Layer 0: Hero illustrated room scene ────────────
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: heroH,
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(28),
                            ),
                            child: Image.asset(
                              'assets/mascots/dashboard.png',
                              width: heroWidth,
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                              semanticLabel: 'Donkey study room',
                            ),
                          ),
                        ),

                        // ── Layer 1: Soft bottom gradient so card blends in ──
                        Positioned(
                          bottom: cardOverlap,
                          left: 0,
                          right: 0,
                          height: 80,
                          child: Container(
                            decoration: const BoxDecoration(
                              borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(28),
                              ),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Color(0x60FAF6F0),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // ── Layer 2: Header overlay ──────────────────────────
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.menu_rounded,
                                      color: Color(0xFF4A3728), size: 26),
                                  onPressed: () {},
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
                                IconButton(
                                  icon: const Icon(
                                      Icons.notifications_none_rounded,
                                      color: Color(0xFF4A3728),
                                      size: 26),
                                  onPressed: () {},
                                ),
                              ],
                            ),
                          ),
                        ),

                        // ── Layer 3: Greeting overlay (top of hero) ──────────
                        Positioned(
                          top: 52,
                          left: 0,
                          right: 0,
                          child: Column(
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
                          ),
                        ),

                        // ── Layer 4: Reminder Card overlapping hero bottom ────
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

                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      ),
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
            border:
                Border.all(color: const Color(0xFFE8DFD8), width: 1.2),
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
              ...List.generate(
                tasks.take(3).length,
                (index) {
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
                                onSnooze: () {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(SnackBar(
                                    content: Text(
                                        "${task.title} snoozed 10 min ⏳"),
                                  ));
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
                },
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),

        // Floating + button overlapping lower-right corner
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
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 30,
              ),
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
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // Companion avatar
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
            // Text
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
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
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
