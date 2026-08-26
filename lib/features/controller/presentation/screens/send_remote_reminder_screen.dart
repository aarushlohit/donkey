import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/mascots/presentation/screens/companion_selector_sheet.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class SendRemoteReminderScreen extends StatefulWidget {
  final String recipientName;
  final String? recipientUserId;

  const SendRemoteReminderScreen({
    super.key,
    required this.recipientName,
    this.recipientUserId,
  });

  @override
  State<SendRemoteReminderScreen> createState() => _SendRemoteReminderScreenState();
}

class _SendRemoteReminderScreenState extends State<SendRemoteReminderScreen> {
  final _msgController = TextEditingController(text: "Hey! Don't forget your NPTEL assignment! 📚");
  String _selectedPreset = "NPTEL";
  String _selectedMascotId = "mimi";
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 18, minute: 0);
  String _repeatRule = "Every week";
  String _messageMode = "custom"; // "custom", "generated", "override_next"
  bool _isSending = false;

  final List<Map<String, String>> _presets = [
    {"label": "NPTEL", "icon": "📚", "msg": "Hey! Don't forget your NPTEL assignment! 📚", "mascot": "mimi"},
    {"label": "Lunch", "icon": "🍲", "msg": "Time for a healthy lunch break! 🍲", "mascot": "mochi"},
    {"label": "Health", "icon": "💚", "msg": "Remember to take your vitamins and water! 💊", "mascot": "bunny"},
    {"label": "Night", "icon": "🌙", "msg": "Time to wind down for a cozy night! 🌙", "mascot": "panda"},
    {"label": "Workout", "icon": "🏃", "msg": "Let's go for a quick stretch and workout! 🏃", "mascot": "puppy"},
    {"label": "Custom", "icon": "✨", "msg": "A little cheer for you today! 💗", "mascot": "donkey"},
  ];

  final List<String> _repeatOptions = [
    "Once",
    "Every day",
    "Every week",
    "Weekdays",
    "Monthly",
  ];

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  ScheduleType _parseScheduleType(String rule) {
    switch (rule) {
      case "Every day":
      case "Weekdays":
        return ScheduleType.daily;
      case "Every week":
        return ScheduleType.weekly;
      case "Once":
        return ScheduleType.once;
      default:
        return ScheduleType.custom;
    }
  }

  Future<void> _handleSend() async {
    if (_isSending) return;
    setState(() => _isSending = true);

    try {
      final authRepo = context.read<AuthRepository>();
      final pairingRepo = context.read<PairingRepository>();

      String? targetUserId = widget.recipientUserId;
      if (targetUserId == null || targetUserId.isEmpty) {
        if (pairingRepo.activePairings.isNotEmpty) {
          final p = pairingRepo.activePairings.first;
          targetUserId = (p.companionUserId != null && p.companionUserId != authRepo.currentUser?.id)
              ? p.companionUserId
              : p.controllerUserId;
        }
      }

      final task = TaskModel(
        id: "remote_${DateTime.now().millisecondsSinceEpoch}",
        title: _selectedPreset == "Custom" ? "Nudge from ${authRepo.currentUser?.displayName ?? 'Friend'}" : _selectedPreset,
        cuteMessage: _msgController.text.trim(),
        date: DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day),
        scheduledTime: _selectedTime,
        mascotId: _selectedMascotId,
        repeatRule: _repeatRule,
        scheduleType: _parseScheduleType(_repeatRule),
        remoteCreated: true,
        createdBy: authRepo.currentUser?.id ?? "controller",
        circleSenderName: authRepo.currentUser?.displayName ?? "Circle Friend",
        messageSource: "circle",
        reminderMinutesBefore: 0,
      );

      if (targetUserId != null && targetUserId.isNotEmpty) {
        await pairingRepo.sendRemoteReminderToPartner(
          partnerUserId: targetUserId,
          taskMap: task.toMap(),
          reminderTitle: task.title,
          customMessage: task.cuteMessage,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Reminder sent to ${widget.recipientName}! 🚀💗"),
            backgroundColor: const Color(0xFF2E7D32),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to send reminder: $e"),
            backgroundColor: const Color(0xFFC62828),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mascot = MascotRegistry.getById(_selectedMascotId);

    return Scaffold(
      backgroundColor: AppColors.warmCream,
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
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: AppColors.warmBrown, size: 18),
          ),
        ),
        title: Text(
          "Send Reminder",
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.warmBrown,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // To Recipient Selector Row
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r20),
                  border: Border.all(color: AppColors.borderSoft, width: 1.2),
                ),
                child: Row(
                  children: [
                    Text(
                      "To",
                      style: GoogleFonts.quicksand(
                        fontSize: 13,
                        color: AppColors.warmBrownLight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      "${widget.recipientName} 💗",
                      style: GoogleFonts.fredoka(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.warmBrownLight),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Message Mode Selector (Custom, Donkey-generated, Override next)
              Text(
                "MESSAGE TYPE",
                style: GoogleFonts.fredoka(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _modeChip("Custom msg", "custom"),
                  const SizedBox(width: 8),
                  _modeChip("Donkey AI 🤖", "generated"),
                  const SizedBox(width: 8),
                  _modeChip("Override ⚡", "override_next"),
                ],
              ),
              const SizedBox(height: 18),

              // Quick Actions
              Text(
                "QUICK ACTIONS",
                style: GoogleFonts.fredoka(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _presets.map((p) {
                    final isSel = _selectedPreset == p["label"];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedPreset = p["label"]!;
                            _msgController.text = p["msg"]!;
                            _selectedMascotId = p["mascot"]!;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSel ? AppColors.donkeyBlueLight : Colors.white,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: isSel ? AppColors.donkeyBlue : AppColors.borderSoft,
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(p["icon"]!, style: const TextStyle(fontSize: 14)),
                              const SizedBox(width: 6),
                              Text(
                                p["label"]!,
                                style: GoogleFonts.quicksand(
                                  fontSize: 13,
                                  fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                                  color: isSel ? AppColors.donkeyBlueDark : AppColors.warmBrown,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 18),

              // Message Input
              Text(
                "MESSAGE",
                style: GoogleFonts.fredoka(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r20),
                  border: Border.all(color: AppColors.borderSoft, width: 1.2),
                ),
                child: TextField(
                  controller: _msgController,
                  maxLines: 3,
                  style: GoogleFonts.quicksand(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(16),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // When: Date & Time Row
              Text(
                "WHEN",
                style: GoogleFonts.fredoka(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime.now(),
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
                              DateFormat("EEE, dd MMM").format(_selectedDate),
                              style: GoogleFonts.quicksand(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 4,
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
                          children: [
                            const Icon(Icons.access_time_rounded, size: 16, color: AppColors.donkeyBlue),
                            const SizedBox(width: 8),
                            Text(
                              _selectedTime.format(context),
                              style: GoogleFonts.quicksand(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Repeat Dropdown
              Text(
                "REPEAT",
                style: GoogleFonts.fredoka(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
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
                        value: opt,
                        child: Text(
                          opt,
                          style: GoogleFonts.quicksand(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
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
              const SizedBox(height: 18),

              // Companion Selector Row
              Text(
                "COMPANION",
                style: GoogleFonts.fredoka(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => CompanionSelectorSheet(
                      currentMascotId: _selectedMascotId,
                      onCompanionSelected: (m) => setState(() => _selectedMascotId = m.id),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.r20),
                    border: Border.all(color: AppColors.borderSoft, width: 1.2),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: mascot.lightColor,
                        child: Image.asset(mascot.assetForState('idle'), fit: BoxFit.contain),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        "${mascot.name} — ${mascot.displayName == 'Mimi' ? 'Cat' : mascot.displayName == 'Mochi' ? 'Teddy' : mascot.displayName == 'Bunny' ? 'Rabbit' : mascot.displayName == 'Panda' ? 'Panda' : mascot.displayName == 'Puppy' ? 'Dog' : 'Donkey'}",
                        style: GoogleFonts.fredoka(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.warmBrownLight),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Send Reminder Button
              DonkeyButton(
                text: _messageMode == "override_next" ? "Override Next Reminder ⚡" : "Send Reminder 💌",
                height: 54,
                fontSize: 16,
                onPressed: _handleSend,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modeChip(String label, String mode) {
    final isSel = _messageMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _messageMode = mode),
        child: AnimatedContainer(
          duration: AppAnimations.fast,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSel ? AppColors.donkeyBlueLight : Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.r16),
            border: Border.all(
              color: isSel ? AppColors.donkeyBlue : AppColors.borderSoft,
              width: 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.quicksand(
              fontSize: 12,
              fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
              color: isSel ? AppColors.donkeyBlueDark : AppColors.warmBrown,
            ),
          ),
        ),
      ),
    );
  }
}
