import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/core/services/gemini_message_service.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/mascots/domain/services/mascot_selector.dart';
import 'package:donkey/features/tasks/data/task_repository.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';
import 'package:donkey/shared/widgets/donkey_avatar.dart';
import 'package:donkey/shared/widgets/donkey_category_chip.dart';
import 'package:donkey/features/mascots/presentation/screens/companion_selector_sheet.dart';

class CreateTaskSheet extends StatefulWidget {
  const CreateTaskSheet({super.key});

  @override
  State<CreateTaskSheet> createState() => _CreateTaskSheetState();
}

class _CreateTaskSheetState extends State<CreateTaskSheet> {
  final _titleController = TextEditingController();
  final _customMsgController = TextEditingController();

  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  String _category = "Study";
  String _repeatRule = "Once";
  String _selectedMascotId = "mimi";
  bool _isSaving = false;

  final List<String> _repeatOptions = [
    "Once",
    "Every Day",
    "Every Week",
    "Weekdays",
    "Monthly",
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
    // Default strictly to current device date and time (Section 31 requirement)
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _selectedTime = TimeOfDay(hour: now.hour, minute: now.minute);
    _titleController.addListener(_onTitleChanged);
    _onTitleChanged();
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
    _customMsgController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    setState(() => _isSaving = true);

    try {
      final customMsg = _customMsgController.text.trim();
      final hasCustomMsg = customMsg.isNotEmpty;

      final taskRepo = context.read<TaskRepository>();
      final navigator = Navigator.of(context);

      final scheduledDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      // Generate AI message pool in background
      final pool = await GeminiMessageService().generateMessagePool(
        title: title,
        category: _category,
        mascotId: _selectedMascotId,
        count: 4,
      );

      final initialHiddenMsg = pool.isNotEmpty
          ? pool.first
          : "${MascotRegistry.getById(_selectedMascotId).name} is cheering for you! 💗";

      final scheduleType = _repeatRule == "Once"
          ? ScheduleType.once
          : _repeatRule == "Every Week"
              ? ScheduleType.weekly
              : ScheduleType.daily;

      final newTask = TaskModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        category: _category,
        date: scheduledDateTime,
        scheduledTime: _selectedTime,
        repeatRule: _repeatRule,
        scheduleType: scheduleType,
        mascotId: _selectedMascotId,
        cuteMessage: hasCustomMsg ? customMsg : "",
        hiddenGeneratedMessage: hasCustomMsg ? null : initialHiddenMsg,
        generatedMessagePool: pool,
        usedMessageHistory: [],
        messageSource: hasCustomMsg ? "user" : "gemini",
        reminderMinutesBefore: 0,
      );

      await taskRepo.addTask(newTask);
      if (mounted) {
        navigator.pop();
      }
    } catch (e) {
      debugPrint("Error creating task: $e");
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeMascot = MascotRegistry.getById(_selectedMascotId);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.warmCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.r28)),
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
                  width: 36,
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
                  const SizedBox(width: 32),
                  Text(
                    "Add Reminder",
                    style: GoogleFonts.fredoka(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: AppColors.warmBrown,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.transparent,
                      ),
                      child: const Icon(Icons.close_rounded, color: AppColors.warmBrown, size: 22),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // "What should I remind you?" field
              Text(
                "What should I remind you?",
                style: GoogleFonts.quicksand(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                style: GoogleFonts.quicksand(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
                decoration: InputDecoration(
                  hintText: "e.g. Lunch, NPTEL Assignment",
                  hintStyle: GoogleFonts.quicksand(
                    color: AppColors.warmBrownSubtle,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                  fillColor: Colors.white,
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
              const SizedBox(height: 16),

              // Category row
              Text(
                "Category",
                style: GoogleFonts.quicksand(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((c) {
                    final isSel = c["label"] == _category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: DonkeyCategoryChip(
                        label: c["label"]!,
                        icon: c["icon"]!,
                        isSelected: isSel,
                        onSelected: () {
                          setState(() {
                            _category = c["label"]!;
                            _onTitleChanged();
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // When? (Date & Time side-by-side)
              Text(
                "When?",
                style: GoogleFonts.quicksand(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  // Date Picker Card
                  Expanded(
                    flex: 6,
                    child: GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime.now().subtract(const Duration(days: 30)),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) setState(() => _selectedDate = picked);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.r16),
                          border: Border.all(color: AppColors.borderSoft, width: 1.2),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.donkeyBlue),
                            const SizedBox(width: 8),
                            Text(
                              DateFormat("dd MMM yyyy").format(_selectedDate),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Time Picker Card
                  Expanded(
                    flex: 5,
                    child: GestureDetector(
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: _selectedTime,
                        );
                        if (picked != null) setState(() => _selectedTime = picked);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.r16),
                          border: Border.all(color: AppColors.borderSoft, width: 1.2),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedTime.format(context),
                              style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: AppColors.textDark,
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.warmBrownSubtle),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Repeat
              Text(
                "Repeat",
                style: GoogleFonts.quicksand(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r16),
                  border: Border.all(color: AppColors.borderSoft, width: 1.2),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _repeatRule,
                    isExpanded: true,
                    dropdownColor: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.r20),
                    menuMaxHeight: 280,
                    elevation: 6,
                    icon: const Icon(Icons.expand_more_rounded, color: AppColors.warmBrownLight),
                    items: _repeatOptions.map((opt) {
                      final isSelected = opt == _repeatRule;
                      return DropdownMenuItem<String>(
                        value: opt,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFEAF4FF) : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.r12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  opt,
                                  style: GoogleFonts.quicksand(
                                    fontSize: 14,
                                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                    color: isSelected ? const Color(0xFF4F8FD8) : AppColors.textDark,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                const Icon(Icons.check_rounded, size: 18, color: Color(0xFF4F8FD8)),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _repeatRule = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Companion selector trigger card
              Text(
                "Companion",
                style: GoogleFonts.quicksand(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 6),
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
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.r16),
                    border: Border.all(color: AppColors.borderSoft, width: 1.2),
                  ),
                  child: Row(
                    children: [
                      DonkeyAvatar(
                        mascot: activeMascot,
                        size: 36,
                        borderRadius: AppRadius.r12,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "${activeMascot.name} — ${activeMascot.subtitle}",
                          style: GoogleFonts.quicksand(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.warmBrownSubtle),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Message (optional) - High contrast, multiline, clear placeholder (Section 37 requirement)
              Text(
                "Message (optional)",
                style: GoogleFonts.quicksand(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r16),
                  border: Border.all(color: AppColors.borderSoft, width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text("✨", style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            "Your companion has something special to say 💙",
                            style: GoogleFonts.quicksand(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.donkeyBlueDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _customMsgController,
                      maxLines: 3,
                      maxLength: 120,
                      style: GoogleFonts.quicksand(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                      cursorColor: AppColors.donkeyBlue,
                      decoration: InputDecoration(
                        isDense: true,
                        filled: false,
                        counterText: "",
                        hintText: "Type your own custom message if you want to override...",
                        hintStyle: GoogleFonts.quicksand(
                          fontSize: 12,
                          color: AppColors.warmBrownSubtle,
                          fontWeight: FontWeight.w500,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Save Reminder Button
              DonkeyButton(
                text: "Save Reminder",
                isLoading: _isSaving,
                height: 52,
                fontSize: 16,
                onPressed: _handleSave,
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
