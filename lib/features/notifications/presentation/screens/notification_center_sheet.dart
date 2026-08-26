import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/tasks/data/task_repository.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/features/tasks/presentation/screens/reminder_arrived_screen.dart';

class NotificationCenterSheet extends StatefulWidget {
  const NotificationCenterSheet({super.key});

  @override
  State<NotificationCenterSheet> createState() => _NotificationCenterSheetState();
}

class _NotificationCenterSheetState extends State<NotificationCenterSheet> {
  final Set<String> _readNotificationIds = {};

  @override
  Widget build(BuildContext context) {
    final taskRepo = context.watch<TaskRepository>();
    final allTasks = taskRepo.tasks;

    // Generate notifications list from tasks and events
    final notifications = allTasks.map((t) {
      final isCircle = t.circleSenderName != null;
      final timeStr = t.time.isNotEmpty ? t.time : DateFormat('h:mm a').format(t.date);
      return {
        'id': t.id,
        'title': isCircle ? "👥 Donkey Circle" : "${t.category} Reminder",
        'body': isCircle
            ? "${t.circleSenderName} sent: ${t.resolvedMessage}"
            : (t.title.isNotEmpty ? "${t.title} · ${t.resolvedMessage}" : t.resolvedMessage),
        'time': timeStr,
        'date': t.date,
        'isRead': _readNotificationIds.contains(t.id) || t.isCompleted,
        'task': t,
      };
    }).toList();

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.warmCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Handle Bar ──
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD7CCC8),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Header Row ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "NOTIFICATIONS",
                style: GoogleFonts.fredoka(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmBrown,
                ),
              ),
              if (notifications.isNotEmpty)
                TextButton(
                  onPressed: () {
                    setState(() {
                      for (final n in notifications) {
                        _readNotificationIds.add(n['id'] as String);
                      }
                    });
                  },
                  child: Text(
                    "Mark all read",
                    style: GoogleFonts.quicksand(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.donkeyBlueDark,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Notifications List ──
          if (notifications.isEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Column(
                  children: [
                    const Text("🔔", style: TextStyle(fontSize: 36)),
                    const SizedBox(height: 10),
                    Text(
                      "No notifications yet",
                      style: GoogleFonts.fredoka(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.warmBrown),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Donkey will alert you when your reminders arrive! 🌸",
                      style: GoogleFonts.quicksand(fontSize: 13, color: AppColors.warmBrownLight),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: notifications.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = notifications[index];
                  final isRead = item['isRead'] as bool;
                  final task = item['task'] as TaskModel;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _readNotificationIds.add(item['id'] as String);
                      });
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ReminderArrivedScreen(
                            task: task,
                            onDone: () => taskRepo.markTaskCompleted(task.id),
                            onSnooze: (m) => taskRepo.snoozeTask(task.id, minutes: m),
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isRead ? Colors.white.withValues(alpha: 0.7) : Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.r16),
                        border: Border.all(
                          color: isRead ? AppColors.borderSoft : AppColors.donkeyBlue.withValues(alpha: 0.5),
                          width: isRead ? 1 : 1.5,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isRead ? AppColors.ivorySurface : AppColors.donkeyBlueLight,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                task.circleSenderName != null ? "👥" : "💙",
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      item['title'] as String,
                                      style: GoogleFonts.fredoka(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isRead ? AppColors.warmBrownLight : AppColors.warmBrown,
                                      ),
                                    ),
                                    Text(
                                      item['time'] as String,
                                      style: GoogleFonts.quicksand(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.warmBrownLight,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item['body'] as String,
                                  style: GoogleFonts.quicksand(
                                    fontSize: 13,
                                    color: AppColors.textDark,
                                    fontWeight: isRead ? FontWeight.w500 : FontWeight.w600,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
