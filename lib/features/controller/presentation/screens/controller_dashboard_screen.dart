import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:donkey/features/controller/domain/services/controller_service.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/shared/widgets/mascot_avatar.dart';
import 'package:donkey/shared/widgets/rounded_card.dart';
import 'package:donkey/shared/widgets/aesthetic_button.dart';
import 'package:donkey/core/constants/app_colors.dart';

class ControllerDashboardScreen extends StatefulWidget {
  const ControllerDashboardScreen({super.key});

  @override
  State<ControllerDashboardScreen> createState() => _ControllerDashboardScreenState();
}

class _ControllerDashboardScreenState extends State<ControllerDashboardScreen> {
  final _companionIdController = TextEditingController();

  void _sendSupportDialog(BuildContext context, ControllerService controller) {
    final messageController = TextEditingController(text: "You are doing great! 💗");
    String selectedMascotId = "bunny";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: EdgeInsets.only(
            top: 24,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Send Supportive Message 💌", style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                "Send a gentle, encouraging note to your companion.",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  "You are doing great 💗",
                  "Don't forget your assignment 📚",
                  "Take a little break 🌸",
                  "Food time! 🍱",
                ].map((preset) => ActionChip(
                  label: Text(preset, style: const TextStyle(fontSize: 12)),
                  onPressed: () {
                    setModalState(() {
                      messageController.text = preset;
                    });
                  },
                )).toList(),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: messageController,
                decoration: const InputDecoration(
                  labelText: "Message",
                  prefixIcon: Icon(Icons.favorite_outline),
                ),
              ),
              const SizedBox(height: 16),
              Text("Choose Cheer Mascot:", style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              SizedBox(
                height: 60,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: MascotRegistry.allMascots.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final m = MascotRegistry.allMascots[i];
                    final isSel = m.id == selectedMascotId;
                    return ChoiceChip(
                      label: Text("${m.emoji} ${m.displayName}"),
                      selected: isSel,
                      onSelected: (val) {
                        if (val) setModalState(() => selectedMascotId = m.id);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              AestheticButton(
                label: "Send Cheer 🌸",
                isFullWidth: true,
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final nav = Navigator.of(ctx);
                  await controller.sendSupportMessage(
                    message: messageController.text.trim(),
                    mascotId: selectedMascotId,
                  );
                  nav.pop();
                  messenger.showSnackBar(
                    const SnackBar(content: Text("Supportive message sent! 💗")),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _createRemoteTaskDialog(BuildContext context, ControllerService controller) {
    final titleController = TextEditingController();
    final messageController = TextEditingController(text: "You've got this! 💗");
    TimeOfDay selectedTime = const TimeOfDay(hour: 19, minute: 0);
    String selectedMascotId = "mimi";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: EdgeInsets.only(
            top: 24,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Create Remote Reminder 🫏", style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                "This reminder will be securely synced to your companion's device.",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: "Task Title",
                  hintText: "e.g. NPTEL Assignment, Drink Water...",
                  prefixIcon: Icon(Icons.bookmark_outline),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showTimePicker(context: context, initialTime: selectedTime);
                  if (picked != null) setModalState(() => selectedTime = picked);
                },
                icon: const Icon(Icons.access_time_rounded),
                label: Text("Scheduled Time: ${selectedTime.format(context)}"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: messageController,
                decoration: const InputDecoration(
                  labelText: "Encouraging Note",
                  prefixIcon: Icon(Icons.favorite_outline),
                ),
              ),
              const SizedBox(height: 20),
              AestheticButton(
                label: "Create Remote Task ✨",
                isFullWidth: true,
                onPressed: () async {
                  if (titleController.text.trim().isEmpty) return;

                  final task = TaskModel(
                    id: const Uuid().v4(),
                    ownerId: controller.selectedCompanionId!,
                    title: titleController.text.trim(),
                    scheduledTime: selectedTime,
                    mascotId: selectedMascotId,
                    cuteMessage: messageController.text.trim(),
                    remoteCreated: true,
                  );

                  final messenger = ScaffoldMessenger.of(context);
                  final nav = Navigator.of(ctx);
                  final success = await controller.createRemoteTask(task);
                  nav.pop();
                  if (success) {
                    messenger.showSnackBar(
                      const SnackBar(content: Text("Remote reminder created successfully! 🫏")),
                    );
                  } else {
                    messenger.showSnackBar(
                      const SnackBar(content: Text("Remote task creation is disabled by companion.")),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<ControllerService>(context);

    if (controller.selectedCompanionId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("DONKEY Controller 🫏")),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const MascotAvatar(mascotId: "donkey", size: 80),
              const SizedBox(height: 18),
              Text("Controller Management", style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text(
                "Enter your Companion's User ID or pick from your active pairings to view reminders.",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _companionIdController,
                decoration: const InputDecoration(
                  labelText: "Companion User ID",
                  prefixIcon: Icon(Icons.person_search_rounded),
                ),
              ),
              const SizedBox(height: 16),
              AestheticButton(
                label: "Connect to Companion",
                isFullWidth: true,
                onPressed: () {
                  final id = _companionIdController.text.trim();
                  if (id.isNotEmpty) controller.selectCompanion(id);
                },
              ),
            ],
          ),
        ),
      );
    }

    final tasks = controller.companionTasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text("DONKEY Remote"),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz_rounded),
            onPressed: () => controller.selectCompanion(""),
            tooltip: "Change Companion",
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RoundedCard(
              color: AppColors.pastelBlue.withAlpha(60),
              borderColor: AppColors.donkeyPrimary.withAlpha(120),
              child: Row(
                children: [
                  const MascotAvatar(mascotId: "donkey", size: 50),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Paired Companion",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              "Online • Synced just now",
                              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AestheticButton(
                    label: "Create Task",
                    icon: Icons.add_task_rounded,
                    onPressed: () => _createRemoteTaskDialog(context, controller),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AestheticButton(
                    label: "Send Cheer",
                    isOutlined: true,
                    icon: Icons.favorite_rounded,
                    onPressed: () => _sendSupportDialog(context, controller),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              "Today's Reminders Status",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (tasks.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text("No tasks created yet on companion device.", style: TextStyle(color: AppColors.textMuted)),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tasks.length,
                itemBuilder: (context, idx) {
                  final task = tasks[idx];
                  final isDone = task.isCompleted;

                  return RoundedCard(
                    child: Row(
                      children: [
                        MascotAvatar(
                          mascotId: task.mascotId,
                          category: isDone ? "celebration" : null,
                          size: 44,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  decoration: isDone ? TextDecoration.lineThrough : null,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isDone
                                    ? "Completed ${task.completedAt != null ? DateFormat.jm().format(task.completedAt!) : ""}"
                                    : "Task not marked complete",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDone ? AppColors.statusCompleted : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!isDone)
                          IconButton(
                            icon: const Icon(Icons.notifications_active_outlined, color: AppColors.donkeyPrimary),
                            tooltip: "Send Reminder Nudge",
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final res = await controller.sendReminderNudge(task);
                              if (res) {
                                messenger.showSnackBar(
                                  const SnackBar(content: Text("Reminder nudge sent! 🔔")),
                                );
                              }
                            },
                          ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
