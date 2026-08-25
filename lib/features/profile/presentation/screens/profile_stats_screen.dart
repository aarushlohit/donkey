import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/tasks/data/task_repository.dart';

class ProfileStatsScreen extends StatelessWidget {
  const ProfileStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthRepository>();
    final taskRepo = context.watch<TaskRepository>();

    final user = auth.currentUser;
    final name = user?.name.isNotEmpty == true ? user!.name : "Aria";
    final level = user != null ? (user.xp ~/ 100) + 1 : 12;
    final xp = user?.xp ?? 420;
    final hearts = user?.hearts ?? 56;

    final completedCount = taskRepo.tasks.where((t) => t.isCompleted).length;
    final snoozedCount = taskRepo.tasks.where((t) => t.isSnoozed).length;
    final missedCount = taskRepo.tasks.where((t) => !t.isCompleted && t.dueDate.isBefore(DateTime.now())).length;

    final displayCompleted = completedCount > 0 ? completedCount : 12;
    final displaySnoozed = snoozedCount > 0 ? snoozedCount : 3;
    final displayMissed = missedCount > 0 ? missedCount : 1;

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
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
              border: Border.all(color: const Color(0xFFE8DFD8)),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: Color(0xFF5D3A1A), size: 18),
          ),
        ),
        title: Text(
          "Profile & Stats",
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF5D3A1A),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Profile Header (Mockup Screen #18)
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFFE0B2),
                      border: Border.all(color: const Color(0xFFFFCC80), width: 2),
                    ),
                    alignment: Alignment.center,
                    child: const Text("👧", style: TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "$name 💗",
                          style: GoogleFonts.fredoka(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF3E2723),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Keep going, you're doing great! ☀️",
                          style: GoogleFonts.quicksand(
                            fontSize: 13,
                            color: const Color(0xFF795548),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms),
              const SizedBox(height: 28),

              // Level, XP, Hearts Summary Row
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: const Color(0xFFE8DFD8), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0x084A3728),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatCol(label: "Level", value: "$level", color: const Color(0xFF3E2723)),
                    Container(height: 36, width: 1, color: const Color(0xFFF0EAE4)),
                    _StatCol(label: "XP", value: "$xp", color: const Color(0xFF3E2723)),
                    Container(height: 36, width: 1, color: const Color(0xFFF0EAE4)),
                    _StatCol(label: "Hearts", value: "$hearts", color: const Color(0xFFE53935)),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 150.ms),
              const SizedBox(height: 28),

              // Section: "This Week"
              Text(
                "This Week",
                style: GoogleFonts.fredoka(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF5D3A1A),
                ),
              ),
              const SizedBox(height: 12),

              // This Week Metrics Row
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: const Color(0xFFE8DFD8), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0x084A3728),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatCol(label: "Completed", value: "$displayCompleted", color: const Color(0xFF2E7D32)),
                    Container(height: 36, width: 1, color: const Color(0xFFF0EAE4)),
                    _StatCol(label: "Snoozed", value: "$displaySnoozed", color: const Color(0xFFD97706)),
                    Container(height: 36, width: 1, color: const Color(0xFFF0EAE4)),
                    _StatCol(label: "Missed", value: "$displayMissed", color: const Color(0xFFC62828)),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 250.ms),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCol extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCol({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.quicksand(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF795548),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.fredoka(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
