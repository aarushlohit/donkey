import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:donkey/core/theme/design_tokens.dart';

class CircleActivitySharingScreen extends StatefulWidget {
  const CircleActivitySharingScreen({super.key});

  @override
  State<CircleActivitySharingScreen> createState() => _CircleActivitySharingScreenState();
}

class _CircleActivitySharingScreenState extends State<CircleActivitySharingScreen> {
  bool _shareReminderStatus = true;
  bool _shareSnoozeStatus = true;
  bool _shareMissedStatus = true;
  bool _shareCompletedStatus = true;
  bool _shareAppActivity = true;
  bool _shareSessionEvents = true;
  bool _allowUrgentOverrides = true;
  bool _persistSharingAfterLogout = false;

  @override
  void initState() {
    super.initState();
    _loadSharingPreferences();
  }

  Future<void> _loadSharingPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _shareReminderStatus = prefs.getBool('share_reminder_status') ?? true;
        _shareSnoozeStatus = prefs.getBool('share_snooze_status') ?? true;
        _shareMissedStatus = prefs.getBool('share_missed_status') ?? true;
        _shareCompletedStatus = prefs.getBool('share_completed_status') ?? true;
        _shareAppActivity = prefs.getBool('share_app_activity') ?? true;
        _shareSessionEvents = prefs.getBool('share_session_events') ?? true;
        _allowUrgentOverrides = prefs.getBool('allow_urgent_overrides') ?? true;
        _persistSharingAfterLogout = prefs.getBool('persist_sharing_after_logout') ?? false;
      });
    } catch (e) {
      debugPrint("Load sharing prefs error: $e");
    }
  }

  Future<void> _toggleSharingPref(String key, bool val) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, val);
    } catch (e) {
      debugPrint("Save sharing pref error: $e");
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
          "Activity Sharing & Privacy",
          style: GoogleFonts.fredoka(
            fontSize: 19,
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
              // ── Transparency / Audit Banner ──
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.borderSoft, width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shield_outlined, color: AppColors.donkeyBlue, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          "ACTIVITY SHARING AUDIT",
                          style: GoogleFonts.fredoka(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warmBrown,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "You currently share:",
                      style: GoogleFonts.quicksand(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "✓ Reminder lifecycle status (Scheduled, Snoozed, Done)\n"
                      "${_shareAppActivity ? '✓ Foreground app usage duration & active apps\n' : ''}"
                      "${_shareSessionEvents ? '✓ Active login timestamps\n' : ''}"
                      "With: Your trusted Donkey Circle\n"
                      "Last shared: Today · ${TimeOfDay.now().format(context)}",
                      style: GoogleFonts.quicksand(
                        fontSize: 12,
                        color: AppColors.warmBrownLight,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── REMINDER LIFECYCLE SHARING ──
              Text(
                "REMINDER LIFECYCLE",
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
                  icon: Icons.notifications_active_outlined,
                  title: "Scheduled Reminder Status",
                  subtitle: "Share upcoming reminder titles and scheduled times",
                  value: _shareReminderStatus,
                  onChanged: (v) {
                    setState(() => _shareReminderStatus = v);
                    _toggleSharingPref('share_reminder_status', v);
                  },
                ),
                const Divider(height: 1, color: Color(0xFFF4EFEA)),
                _switchTile(
                  icon: Icons.check_circle_outline_rounded,
                  title: "Completed Status",
                  subtitle: "Let circle members know when you finish a reminder",
                  value: _shareCompletedStatus,
                  onChanged: (v) {
                    setState(() => _shareCompletedStatus = v);
                    _toggleSharingPref('share_completed_status', v);
                  },
                ),
                const Divider(height: 1, color: Color(0xFFF4EFEA)),
                _switchTile(
                  icon: Icons.snooze_rounded,
                  title: "Snooze Activity",
                  subtitle: "Share snooze counts and next trigger time",
                  value: _shareSnoozeStatus,
                  onChanged: (v) {
                    setState(() => _shareSnoozeStatus = v);
                    _toggleSharingPref('share_snooze_status', v);
                  },
                ),
                const Divider(height: 1, color: Color(0xFFF4EFEA)),
                _switchTile(
                  icon: Icons.warning_amber_rounded,
                  title: "Missed / Incomplete Status",
                  subtitle: "Alert friends if a critical reminder remains incomplete",
                  value: _shareMissedStatus,
                  onChanged: (v) {
                    setState(() => _shareMissedStatus = v);
                    _toggleSharingPref('share_missed_status', v);
                  },
                ),
              ]),
              const SizedBox(height: 20),

              // ── APP & SESSION SHARING ──
              Text(
                "APP USAGE & SESSIONS",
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
                  icon: Icons.apps_rounded,
                  title: "App Activity (Usage Access)",
                  subtitle: "Show current app (e.g. YouTube) during incomplete tasks",
                  value: _shareAppActivity,
                  onChanged: (v) {
                    setState(() => _shareAppActivity = v);
                    _toggleSharingPref('share_app_activity', v);
                  },
                ),
                const Divider(height: 1, color: Color(0xFFF4EFEA)),
                _switchTile(
                  icon: Icons.access_time_rounded,
                  title: "Login & Session Timestamps",
                  subtitle: "Share last active and session events with friends",
                  value: _shareSessionEvents,
                  onChanged: (v) {
                    setState(() => _shareSessionEvents = v);
                    _toggleSharingPref('share_session_events', v);
                  },
                ),
                const Divider(height: 1, color: Color(0xFFF4EFEA)),
                _switchTile(
                  icon: Icons.logout_rounded,
                  title: "Continue Sharing After Logout",
                  subtitle: "Keep Circle updated if you log out of this device",
                  value: _persistSharingAfterLogout,
                  onChanged: (v) {
                    setState(() => _persistSharingAfterLogout = v);
                    _toggleSharingPref('persist_sharing_after_logout', v);
                  },
                ),
              ]),
              const SizedBox(height: 20),

              // ── URGENT CIRCLE OVERRIDES ──
              Text(
                "URGENT CIRCLE OVERRIDES",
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
                  icon: Icons.notifications_active_rounded,
                  title: "Allow Urgent Overrides",
                  subtitle: "Allow paired friends to send high-priority alarm overrides",
                  value: _allowUrgentOverrides,
                  onChanged: (v) {
                    setState(() => _allowUrgentOverrides = v);
                    _toggleSharingPref('allow_urgent_overrides', v);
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
