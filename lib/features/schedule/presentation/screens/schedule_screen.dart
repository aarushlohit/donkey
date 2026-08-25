import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/tasks/data/task_repository.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/tasks/presentation/widgets/task_card.dart';
import 'package:donkey/shared/widgets/donkey_calendar_strip.dart';
import 'package:donkey/shared/widgets/donkey_empty_state.dart';

class ScheduleScreen extends StatefulWidget {
  final VoidCallback? onOpenCreateTask;

  const ScheduleScreen({super.key, this.onOpenCreateTask});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  DateTime _selectedDate = DateTime.now();
  String _filter = 'All'; // 'All', 'Pending', 'Completed'

  void _prevMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1, _selectedDate.day);
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1, _selectedDate.day);
    });
  }

  @override
  Widget build(BuildContext context) {
    final taskRepo = context.watch<TaskRepository>();
    final userMascotId = context.watch<AuthRepository>().currentUser?.avatarMascotId ?? 'donkey';
    
    var tasks = taskRepo.getDueTasksForDate(_selectedDate);
    if (_filter == 'Pending') {
      tasks = tasks.where((t) => !t.isCompleted).toList();
    } else if (_filter == 'Completed') {
      tasks = tasks.where((t) => t.isCompleted).toList();
    }

    // Get upcoming tasks after selected date
    final upcomingTasks = taskRepo.tasks.where((t) {
      final taskDate = DateTime(t.date.year, t.date.month, t.date.day);
      final selDate = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
      return taskDate.isAfter(selDate) && !t.isCompleted;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, color: Color(0xFF5D3A1A), size: 28),
          onPressed: _prevMonth,
        ),
        title: Text(
          DateFormat("MMMM yyyy").format(_selectedDate),
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF5D3A1A),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded, color: Color(0xFF5D3A1A), size: 28),
            onPressed: _nextMonth,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Calendar Day Strip (Mockup Screen #6)
              DonkeyCalendarStrip(
                selectedDate: _selectedDate,
                onSelectDate: (d) => setState(() => _selectedDate = d),
              ),
              const SizedBox(height: 16),

              // Filter Chips (All, Pending, Completed)
              Row(
                children: ['All', 'Pending', 'Completed'].map((filterName) {
                  final isSelected = _filter == filterName;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _filter = filterName),
                      child: AnimatedContainer(
                        duration: AppAnimations.fast,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.donkeyBlueLight : Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color: isSelected ? AppColors.donkeyBlue : const Color(0xFFE8DFD8),
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          filterName,
                          style: GoogleFonts.quicksand(
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected ? AppColors.donkeyBlue : const Color(0xFF795548),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Section Header: "Today · 21 May" (or formatted date)
              Text(
                "Today · ${DateFormat("d MMMM").format(_selectedDate)}",
                style: GoogleFonts.fredoka(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF5D3A1A),
                ),
              ),
              const SizedBox(height: 10),

              if (tasks.isEmpty)
                DonkeyEmptyState(
                  title: 'No reminders for this day',
                  subtitle: "Enjoy your free time or add a new reminder! 🌸",
                  buttonText: 'Add Reminder',
                  onButtonPressed: widget.onOpenCreateTask,
                  mascotId: userMascotId,
                  mascotState: 'idle',
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: tasks.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return TaskCard(
                      task: task,
                      onToggleComplete: () => taskRepo.toggleTaskComplete(task.id),
                    );
                  },
                ),

              // Upcoming Section
              if (upcomingTasks.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  "Upcoming",
                  style: GoogleFonts.fredoka(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF5D3A1A),
                  ),
                ),
                const SizedBox(height: 10),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: upcomingTasks.take(3).length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final task = upcomingTasks[index];
                    return TaskCard(
                      task: task,
                      onToggleComplete: () => taskRepo.toggleTaskComplete(task.id),
                    );
                  },
                ),
              ],

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: widget.onOpenCreateTask,
        backgroundColor: AppColors.donkeyBlue,
        shape: const CircleBorder(),
        elevation: 4,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}
