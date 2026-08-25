import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/shared/widgets/donkey_top_bar.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';
import 'package:donkey/shared/widgets/donkey_avatar.dart';

class SendRemoteReminderScreen extends StatefulWidget {
  final String recipientName;

  const SendRemoteReminderScreen({
    super.key,
    required this.recipientName,
  });

  @override
  State<SendRemoteReminderScreen> createState() => _SendRemoteReminderScreenState();
}

class _SendRemoteReminderScreenState extends State<SendRemoteReminderScreen> {
  final _msgController = TextEditingController(text: "Hey! Don't forget your NPTEL assignment 🐱");
  final _titleController = TextEditingController(text: "NPTEL Assignment");
  String _selectedMascotId = "mimi";

  final List<Map<String, String>> _presets = [
    {"label": "📚 Study", "title": "NPTEL Assignment", "mascot": "mimi"},
    {"label": "🍲 Food", "title": "Lunch Time", "mascot": "mochi"},
    {"label": "💊 Health", "title": "Health & vitamins", "mascot": "bunny"},
    {"label": "🌙 Sleep", "title": "Sleep & rest", "mascot": "panda"},
    {"label": "🏃 Workout", "title": "Workout session", "mascot": "puppy"},
    {"label": "✨ Other", "title": "Custom task", "mascot": "donkey"},
  ];

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 20, minute: 0);
  String _repeatRule = "Daily";

  @override
  void dispose() {
    _msgController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeMascot = MascotRegistry.getById(_selectedMascotId);

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: DonkeyTopBar(
        title: "Send Reminder",
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.warmBrown),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // To Recipient Card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(AppRadius.r20),
                  border: Border.all(color: AppColors.borderSoft, width: 1.2),
                  boxShadow: AppShadows.soft,
                ),
                child: Row(
                  children: [
                    const DonkeyAvatar(mascotId: 'mimi', size: 40),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Sending reminder to",
                          style: TextStyle(fontSize: 11, color: AppColors.warmBrownLight, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          "${widget.recipientName} 🌸",
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.textDark),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Quick Actions
              const Text(
                "QUICK PRESETS",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _presets.map((p) {
                  final isSel = _titleController.text == p["title"];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _titleController.text = p["title"]!;
                        _selectedMascotId = p["mascot"]!;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSel ? AppColors.donkeyBlueLight : AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(
                          color: isSel ? AppColors.donkeyBlue : AppColors.borderSoft,
                          width: 1.2,
                        ),
                      ),
                      child: Text(
                        p["label"]!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                          color: isSel ? AppColors.donkeyBlue : AppColors.warmBrown,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Reminder Title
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
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textDark),
                decoration: InputDecoration(
                  fillColor: AppColors.cardSurface,
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.r16),
                    borderSide: const BorderSide(color: AppColors.borderSoft, width: 1.2),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Cute Message
              const Text(
                "CHEER MESSAGE",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _msgController,
                maxLines: 2,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark),
                decoration: InputDecoration(
                  fillColor: AppColors.cardSurface,
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.r16),
                    borderSide: const BorderSide(color: AppColors.borderSoft, width: 1.2),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Date & Time
              const Text(
                "SCHEDULE TIME",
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
              const SizedBox(height: 18),

              // Companion row
              const Text(
                "DELIVERY COMPANION",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: MascotRegistry.allMascots.map((m) {
                  final isSel = m.id == _selectedMascotId;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedMascotId = m.id),
                    child: DonkeyAvatar(
                      mascot: m,
                      size: 46,
                      customBorderColor: isSel ? m.primaryColor : Colors.transparent,
                      borderRadius: AppRadius.r16,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Send Button
              DonkeyButton(
                text: "Send Reminder 🚀",
                height: 54,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Reminder sent to ${widget.recipientName}! 💗")),
                  );
                  Navigator.of(context).pop();
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

