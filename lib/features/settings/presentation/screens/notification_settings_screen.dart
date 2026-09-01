import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:donkey/core/theme/design_tokens.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _fullScreenAlarm = true;
  int _defaultSnoozeMinutes = 10;
  bool _quietHoursEnabled = false;
  TimeOfDay _quietStart = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _quietEnd = const TimeOfDay(hour: 7, minute: 0);
  bool _circleNotificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationPreferences();
  }

  Future<void> _loadNotificationPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _notificationsEnabled = prefs.getBool('notif_enabled') ?? true;
        _soundEnabled = prefs.getBool('notif_sound') ?? true;
        _vibrationEnabled = prefs.getBool('notif_vibration') ?? true;
        _fullScreenAlarm = prefs.getBool('notif_fullscreen') ?? true;
        _defaultSnoozeMinutes = prefs.getInt('notif_snooze_mins') ?? 10;
        _quietHoursEnabled = prefs.getBool('notif_quiet_hours') ?? false;
        _circleNotificationsEnabled = prefs.getBool('notif_circle') ?? true;
      });
    } catch (e) {
      debugPrint("Load notif prefs error: $e");
    }
  }

  Future<void> _savePref(String key, dynamic val) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (val is bool) {
        await prefs.setBool(key, val);
      } else if (val is int) {
        await prefs.setInt(key, val);
      }
    } catch (e) {
      debugPrint("Save notif pref error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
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
          "Notifications & Alarms",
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
              // ── Main Notification Card ──
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.borderSoft, width: 1.2),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.donkeyBlueLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.notifications_active_rounded, color: AppColors.donkeyBlue, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Allow Notifications",
                            style: GoogleFonts.fredoka(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Receive timely companion alerts",
                            style: GoogleFonts.quicksand(
                              fontSize: 12,
                              color: AppColors.warmBrownLight,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _notificationsEnabled,
                      onChanged: (v) {
                        setState(() => _notificationsEnabled = v);
                        _savePref('notif_enabled', v);
                      },
                      activeTrackColor: const Color(0xFF81C784),
                      activeThumbColor: const Color(0xFF2E7D32),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── ALARM BEHAVIOR ──
              Text(
                "ALARM & ALERT EXPERIENCE",
                style: GoogleFonts.fredoka(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 8),
              _settingsCard([
                _switchTile(
                  icon: Icons.fullscreen_rounded,
                  title: "Full-Screen Alarm",
                  subtitle: "Show full screen companion alert when reminder fires",
                  value: _fullScreenAlarm,
                  onChanged: (v) {
                    setState(() => _fullScreenAlarm = v);
                    _savePref('notif_fullscreen', v);
                  },
                ),
                const Divider(height: 1, color: Color(0xFFF4EFEA)),
                _switchTile(
                  icon: Icons.volume_up_outlined,
                  title: "Play Sound",
                  subtitle: "Friendly companion chime",
                  value: _soundEnabled,
                  onChanged: (v) {
                    setState(() => _soundEnabled = v);
                    _savePref('notif_sound', v);
                  },
                ),
                const Divider(height: 1, color: Color(0xFFF4EFEA)),
                _switchTile(
                  icon: Icons.vibration_rounded,
                  title: "Vibrate",
                  subtitle: "Gentle rhythmic vibration pattern",
                  value: _vibrationEnabled,
                  onChanged: (v) {
                    setState(() => _vibrationEnabled = v);
                    _savePref('notif_vibration', v);
                  },
                ),
              ]),
              const SizedBox(height: 20),

              // ── SNOOZE & ROUTINES ──
              Text(
                "SNOOZE & ROUTINES",
                style: GoogleFonts.fredoka(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 8),
              _settingsCard([
                ListTile(
                  leading: const Icon(Icons.snooze_rounded, color: AppColors.donkeyBlue),
                  title: Text(
                    "Default Snooze Duration",
                    style: GoogleFonts.fredoka(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textDark),
                  ),
                  subtitle: Text(
                    "$_defaultSnoozeMinutes minutes",
                    style: GoogleFonts.quicksand(fontSize: 12, color: AppColors.warmBrownLight),
                  ),
                  trailing: DropdownButton<int>(
                    value: _defaultSnoozeMinutes,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 5, child: Text("5 min")),
                      DropdownMenuItem(value: 10, child: Text("10 min")),
                      DropdownMenuItem(value: 15, child: Text("15 min")),
                      DropdownMenuItem(value: 30, child: Text("30 min")),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        setState(() => _defaultSnoozeMinutes = v);
                        _savePref('notif_snooze_mins', v);
                      }
                    },
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFF4EFEA)),
                _switchTile(
                  icon: Icons.bedtime_outlined,
                  title: "Quiet Hours",
                  subtitle: "Mute non-urgent routine reminders at night",
                  value: _quietHoursEnabled,
                  onChanged: (v) {
                    setState(() => _quietHoursEnabled = v);
                    _savePref('notif_quiet_hours', v);
                  },
                ),
                if (_quietHoursEnabled) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("From ${_quietStart.format(context)} to ${_quietEnd.format(context)}",
                            style: GoogleFonts.quicksand(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.warmBrown)),
                        TextButton(
                          onPressed: () async {
                            final pickedStart = await showTimePicker(context: context, initialTime: _quietStart);
                            if (pickedStart != null && context.mounted) {
                              final pickedEnd = await showTimePicker(context: context, initialTime: _quietEnd);
                              if (pickedEnd != null && mounted) {
                                setState(() {
                                  _quietStart = pickedStart;
                                  _quietEnd = pickedEnd;
                                });
                              }
                            }
                          },
                          child: const Text("Edit"),
                        ),
                      ],
                    ),
                  ),
                ],
              ]),
              const SizedBox(height: 20),

              // ── DONKEY CIRCLE NOTIFICATIONS ──
              Text(
                "DONKEY CIRCLE",
                style: GoogleFonts.fredoka(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 8),
              _settingsCard([
                _switchTile(
                  icon: Icons.people_outline_rounded,
                  title: "Circle Reminders",
                  subtitle: "Allow friends in your Circle to trigger reminders",
                  value: _circleNotificationsEnabled,
                  onChanged: (v) {
                    setState(() => _circleNotificationsEnabled = v);
                    _savePref('notif_circle', v);
                  },
                ),
              ]),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _settingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.r20),
        border: Border.all(color: AppColors.borderSoft, width: 1.2),
      ),
      child: Column(children: children),
    );
  }

  Widget _switchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.donkeyBlue, size: 22),
      title: Text(
        title,
        style: GoogleFonts.fredoka(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textDark),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.quicksand(fontSize: 12, color: AppColors.warmBrownLight),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: const Color(0xFF81C784),
        activeThumbColor: const Color(0xFF2E7D32),
      ),
    );
  }
}
