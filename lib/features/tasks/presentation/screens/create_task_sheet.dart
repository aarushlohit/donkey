import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/mascots/domain/services/mascot_selector.dart';
import 'package:donkey/features/tasks/data/task_repository.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';
import 'package:donkey/shared/widgets/donkey_avatar.dart';
import 'package:donkey/shared/widgets/donkey_category_chip.dart';
import 'package:donkey/features/mascots/presentation/screens/companion_selector_sheet.dart';
import 'package:donkey/features/mascots/domain/services/character_message_engine.dart';

class CreateTaskSheet extends StatefulWidget {
  const CreateTaskSheet({super.key});

  @override
  State<CreateTaskSheet> createState() => _CreateTaskSheetState();
}

class _CreateTaskSheetState extends State<CreateTaskSheet> {
  final _titleController = TextEditingController();
  final _msgController = TextEditingController();

  String _category = "Study";
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 17, minute: 0);
  String _repeatRule = "Every day";
  String _selectedMascotId = "mimi";

  final List<Map<String, String>> _repeatOptions = [
    {"label": "Every day", "icon": "🔁"},
    {"label": "Weekly", "icon": "📅"},
    {"label": "Monthly", "icon": "🗓️"},
    {"label": "Never", "icon": "1️⃣"},
  ];

  final List<Map<String, String>> _categories = [
    {"label": "Study", "icon": "📚"},
    {"label": "Food", "icon": "🍲"},
    {"label": "Health", "icon": "💊"},
    {"label": "Sleep", "icon": "🌙"},
    {"label": "Exercise", "icon": "🏃"},
    {"label": "Other", "icon": "✨"},
  ];

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_onTitleChanged);
  }

  void _onTitleChanged() {
    final bestMascot = MascotSelector.suggestMascotForTask(
      title: _titleController.text,
      category: _category,
      time: _selectedTime,
    );
    if (bestMascot.id != _selectedMascotId) {
      setState(() {
        _selectedMascotId = bestMascot.id;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeMascot = MascotRegistry.getById(_selectedMascotId);
    final previewMsg = _msgController.text.isNotEmpty
        ? _msgController.text
        : CharacterMessageEngine.getMessageForTask(
            characterId: _selectedMascotId,
            category: _category,
            title: _titleController.text,
            preferThanglish: true,
          );

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.warmCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.r24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderSoft,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Title row with close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Add Reminder",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      color: AppColors.warmBrown,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.warmBrown, size: 22),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Reminder title input
              const Text(
                "REMINDER TITLE",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
                decoration: InputDecoration(
                  hintText: "e.g. Science Revision",
                  fillColor: AppColors.cardSurface,
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.r16),
                    borderSide: const BorderSide(color: AppColors.borderSoft, width: 1.2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.r16),
                    borderSide: const BorderSide(color: AppColors.borderSoft, width: 1.2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.r16),
                    borderSide: const BorderSide(color: AppColors.donkeyBlue, width: 1.8),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Category row
              const Text(
                "CATEGORY",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: _categories.map((c) {
                  final isSel = c["label"] == _category;
                  return DonkeyCategoryChip(
                    label: c["label"]!,
                    icon: c["icon"]!,
                    isSelected: isSel,
                    onSelected: () {
                      setState(() {
                        _category = c["label"]!;
                        _onTitleChanged();
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Companion selector trigger card
              const Text(
                "COMPANION",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final result = await showModalBottomSheet<String>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => CompanionSelectorSheet(selectedMascotId: _selectedMascotId),
                  );
                  if (result != null) {
                    setState(() {
                      _selectedMascotId = result;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(AppRadius.r20),
                    border: Border.all(color: activeMascot.primaryColor.withValues(alpha: 0.3), width: 1.2),
                    boxShadow: AppShadows.soft,
                  ),
                  child: Row(
                    children: [
                      DonkeyAvatar(
                        mascot: activeMascot,
                        size: 46,
                        borderRadius: AppRadius.r16,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${activeMascot.name} — ${activeMascot.subtitle}",
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: activeMascot.primaryColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "${activeMascot.name} will cheer you on! 🌸",
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.warmBrownLight,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.warmBrownSubtle),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Date & Time
              const Text(
                "TIME & REPEAT",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) setState(() => _selectedDate = picked);
                      },
                      icon: const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.donkeyBlue),
                      label: Text(
                        DateFormat("dd MMM").format(_selectedDate),
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textDark),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.cardSurface,
                        side: const BorderSide(color: AppColors.borderSoft, width: 1.2),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r16)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: _selectedTime,
                        );
                        if (picked != null) setState(() => _selectedTime = picked);
                      },
                      icon: const Icon(Icons.access_time_rounded, size: 16, color: AppColors.donkeyBlue),
                      label: Text(
                        _selectedTime.format(context),
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textDark),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.cardSurface,
                        side: const BorderSide(color: AppColors.borderSoft, width: 1.2),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r16)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Repeat Dropdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(AppRadius.r16),
                  border: Border.all(color: AppColors.borderSoft, width: 1.2),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _repeatRule,
                    isExpanded: true,
                    icon: const Icon(Icons.expand_more_rounded, color: AppColors.warmBrownLight),
                    items: _repeatOptions.map((opt) {
                      return DropdownMenuItem<String>(
                        value: opt['label'],
                        child: Row(
                          children: [
                            Text(opt['icon']!, style: const TextStyle(fontSize: 16)),
                            const SizedBox(width: 10),
                            Text(
                              'Repeat: ${opt['label']}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _repeatRule = val);
                    },
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Message Preview Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: activeMascot.lightColor,
                  borderRadius: BorderRadius.circular(AppRadius.r20),
                  border: Border.all(color: activeMascot.primaryColor.withValues(alpha: 0.3), width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "${activeMascot.name} says 💗",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: activeMascot.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "\"$previewMsg\"",
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.warmBrown,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Save Button
              DonkeyButton(
                text: "Save Reminder",
                height: 54,
                onPressed: () {
                  if (_titleController.text.trim().isEmpty) return;
                  final newTask = TaskModel(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: _titleController.text.trim(),
                    category: _category,
                    date: _selectedDate,
                    scheduledTime: _selectedTime,
                    repeatRule: _repeatRule,
                    mascotId: _selectedMascotId,
                    cuteMessage: previewMsg,
                  );
                  context.read<TaskRepository>().addTask(newTask);
                  Navigator.of(context).pop();
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

