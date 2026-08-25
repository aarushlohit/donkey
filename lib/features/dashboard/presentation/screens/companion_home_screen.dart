import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/tasks/data/task_repository.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/tasks/presentation/screens/reminder_arrived_screen.dart';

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

    // If real tasks exist, use real tasks from Firebase; otherwise fallback to mockup reference tasks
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

    final screenWidth = MediaQuery.of(context).size.width;
    // Responsive hero height proportional to content width (~0.85 aspect ratio)
    final heroHeight = (screenWidth * 0.82).clamp(280.0, 360.0);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0), // Mockup warm soft cream
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Section 1: Header (☰ DONKEY 🔔) ──────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.menu_rounded, color: Color(0xFF4A3728), size: 26),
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
                      icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF4A3728), size: 26),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),

              // ── Section 2: Greeting & Subtitle ────────────────────────────
              Center(
                child: Column(
                  children: [
                    Text(
                      "$greeting, $userName! $emoji",
                      style: GoogleFonts.fredoka(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF3E2723),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Ready for a wonderful day?",
                      style: GoogleFonts.quicksand(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF795548),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 4),

              // ── Section 3: Integrated Hero Study Room Scene ───────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: SizedBox(
                  height: heroHeight,
                  width: double.infinity,
                  child: Image.asset(
                    'assets/mascots/dashboard.png',
                    fit: BoxFit.contain,
                    semanticLabel: 'Donkey study room dashboard illustration',
                  ),
                ),
              ),

              const SizedBox(height: 4),

              // ── Section 4: Upcoming Reminders Card with Overlay FAB ────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Card Container
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFE8DFD8), width: 1.2),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x064A3728),
                            blurRadius: 10,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Card Header: "Upcoming Reminders" + "See all"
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
                                  onTap: onOpenSchedule,
                                  child: Text(
                                    "See all",
                                    style: GoogleFonts.quicksand(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF2563EB),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Divider(color: Color(0xFFF0EAE4), height: 1),

                          // Reminder Rows
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            itemCount: displayTasks.take(3).length,
                            separatorBuilder: (ctx, idx) => const Divider(
                              color: Color(0xFFF0EAE4),
                              height: 1,
                              indent: 16,
                              endIndent: 16,
                            ),
                            itemBuilder: (context, index) {
                              final task = displayTasks[index];
                              final avatarAsset = "assets/mascots/Avatars/${task.mascotId}.png";

                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                                leading: SizedBox(
                                  width: 38,
                                  height: 38,
                                  child: Image.asset(
                                    avatarAsset,
                                    fit: BoxFit.contain,
                                    errorBuilder: (ctx, err, st) => CircleAvatar(
                                      backgroundColor: AppColors.donkeyBlueLight,
                                      child: const Icon(Icons.pets, size: 18, color: AppColors.donkeyBlue),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  task.title,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: task.isCompleted ? AppColors.warmBrownSubtle : const Color(0xFF3E2723),
                                    decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                                subtitle: Text(
                                  task.time,
                                  style: GoogleFonts.quicksand(
                                    fontSize: 12,
                                    color: const Color(0xFF795548),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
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
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text("${task.title} snoozed for 10 minutes ⏳")),
                                          );
                                        },
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),

                    // Floating Add Button (+) over the lower-right corner of the card
                    Positioned(
                      right: 14,
                      bottom: 12,
                      child: GestureDetector(
                        onTap: onOpenCreateTask,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB),
                            shape: BoxShape.circle,
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x402563EB),
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
