import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/core/services/native_alarm_service.dart';
import 'package:donkey/features/tasks/data/task_repository.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/shared/widgets/aesthetic_button.dart';

class AlarmScreen extends StatefulWidget {
  final String taskId;
  final VoidCallback? onClose;

  const AlarmScreen({
    super.key,
    required this.taskId,
    this.onClose,
  });

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  TaskModel? _task;
  bool _isLoading = true;
  String _currentForegroundApp = "Active on phone";

  @override
  void initState() {
    super.initState();
    _loadTaskData();
    _detectForegroundApp();
  }

  Future<void> _detectForegroundApp() async {
    final app = await NativeAlarmService().getForegroundApp();
    if (mounted) {
      setState(() {
        _currentForegroundApp = app;
      });
    }
  }

  void _loadTaskData() {
    final repo = context.read<TaskRepository>();
    final taskMatch = repo.tasks.firstWhere(
      (t) => t.id == widget.taskId,
      orElse: () => TaskModel(
        id: widget.taskId,
        title: "Upcoming Reminder",
        cuteMessage: "Hey... you promised you'd do this! 👀💙",
        date: DateTime.now(),
        scheduleType: ScheduleType.once,
      ),
    );

    setState(() {
      _task = taskMatch;
      _isLoading = false;
    });
  }

  Future<void> _handleSnooze(int minutes) async {
    final repo = context.read<TaskRepository>();
    final pairingRepo = context.read<PairingRepository>();

    await NativeAlarmService().stopAlarmSound();
    await repo.snoozeTask(widget.taskId, minutes: minutes, pairingRepo: pairingRepo);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Snoozed for $minutes min! Notified Donkey Circle 📡"),
          backgroundColor: AppColors.donkeyBlueDark,
        ),
      );
      if (widget.onClose != null) {
        widget.onClose!();
      } else {
        Navigator.pop(context);
      }
    }
  }

  Future<void> _handleComplete() async {
    final repo = context.read<TaskRepository>();
    final pairingRepo = context.read<PairingRepository>();
    await NativeAlarmService().stopAlarmSound();
    await repo.markCompleted(widget.taskId, pairingRepo: pairingRepo);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Great job completing your reminder! 🎉")),
      );
      if (widget.onClose != null) {
        widget.onClose!();
      } else {
        Navigator.pop(context);
      }
    }
  }

  Future<void> _handleDismiss() async {
    await NativeAlarmService().stopAlarmSound();
    if (mounted) {
      if (widget.onClose != null) {
        widget.onClose!();
      } else {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _task == null) {
      return const Scaffold(
        backgroundColor: AppColors.warmCream,
        body: Center(child: CircularProgressIndicator(color: AppColors.donkeyBlue)),
      );
    }

    final mascot = MascotRegistry.getMascotById(_task!.mascotId);
    final nowStr = "${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}";
    final pairingRepo = context.watch<PairingRepository>();
    final isCircleConnected = pairingRepo.activePairings.isNotEmpty;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) async {
        await NativeAlarmService().stopAlarmSound();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFDF9),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                const SizedBox(height: 10),
                // App Header Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.donkeyBlueLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.donkeyBlue.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    "🐴 DONKEY ALARM · $nowStr",
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: AppColors.donkeyBlueDark,
                    ),
                  ),
                ),
                const Spacer(),

                // Mascot Artwork
                Container(
                  width: 140,
                  height: 140,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAF4FF),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x184A3728),
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Image.asset(
                      'assets/characters/donkey/donkey_happy.png',
                      fit: BoxFit.contain,
                      errorBuilder: (ctx, err, st) => Text(
                        mascot.emoji,
                        style: const TextStyle(fontSize: 64),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Title
                Text(
                  _task!.title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.fredoka(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.warmBrown,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 12),

                // Companion Message Bubble
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFEDE0D4), width: 1.2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0C4A3728),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        _task!.resolvedMessage,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.quicksand(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                          height: 1.4,
                        ),
                      ),
                      if (isCircleConnected) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF4E5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text("📡", style: TextStyle(fontSize: 12)),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  "Circle Connected · $_currentForegroundApp",
                                  style: GoogleFonts.quicksand(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFB45309),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Spacer(),

                // Interactive Action Buttons
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: const Color(0xFFF3F7FC),
                              side: const BorderSide(color: Color(0xFFD0E2F7)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            onPressed: () => _handleSnooze(5),
                            icon: const Icon(Icons.timer_outlined, size: 18, color: AppColors.donkeyBlueDark),
                            label: Text(
                              "Snooze 5m ⏳",
                              style: GoogleFonts.quicksand(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.donkeyBlueDark,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: const Color(0xFFF3F7FC),
                              side: const BorderSide(color: Color(0xFFD0E2F7)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            onPressed: () => _handleSnooze(10),
                            icon: const Icon(Icons.snooze_rounded, size: 18, color: AppColors.donkeyBlueDark),
                            label: Text(
                              "Snooze 10m ⏳",
                              style: GoogleFonts.quicksand(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.donkeyBlueDark,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AestheticButton(
                      text: "MARK COMPLETE ✅",
                      onPressed: _handleComplete,
                      isFullWidth: true,
                      height: 52,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _handleDismiss,
                      child: Text(
                        "Dismiss for now",
                        style: GoogleFonts.quicksand(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warmBrownLight,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
