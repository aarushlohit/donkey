import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/core/services/alarm_permission_service.dart';
import 'package:donkey/core/services/notification_service.dart';
import 'package:donkey/shared/widgets/aesthetic_button.dart';

class AlarmSetupScreen extends StatefulWidget {
  const AlarmSetupScreen({super.key});

  @override
  State<AlarmSetupScreen> createState() => _AlarmSetupScreenState();
}

class _AlarmSetupScreenState extends State<AlarmSetupScreen> with WidgetsBindingObserver {
  AlarmPermissionStatus _status = const AlarmPermissionStatus(
    isNotificationGranted: false,
    isExactAlarmGranted: false,
    isFullScreenIntentAllowed: false,
    isOverlayGranted: false,
    isUsageAccessGranted: false,
  );
  bool _isLoading = true;
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshPermissions();
    }
  }

  Future<void> _refreshPermissions() async {
    setState(() => _isLoading = true);
    final status = await AlarmPermissionService().checkAllPermissions();
    if (mounted) {
      setState(() {
        _status = status;
        _isLoading = false;
      });
    }
  }

  Future<void> _triggerTestAlarm() async {
    setState(() => _isTesting = true);
    await NotificationService().testAlarmIn10Seconds();
    if (mounted) {
      setState(() => _isTesting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⏰ Test alarm scheduled for 10 seconds! Switch to YouTube or lock your phone now to watch it overlap."),
          duration: Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        title: Text(
          "Make Donkey Reliable ⏰",
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.warmBrown,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.warmBrown),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.donkeyBlue))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero Info Box
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.r20),
                      border: Border.all(color: const Color(0xFFEDE0D4), width: 1.2),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0C4A3728),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEAF4FF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.alarm_on_rounded, color: Color(0xFF4F8FD8), size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Always-On & Overlapping Alarms",
                                style: GoogleFonts.fredoka(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.warmBrown,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Enable permissions below so Donkey can pop up over any app (like YouTube) and send live updates to your Donkey Circle.",
                                style: GoogleFonts.quicksand(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.warmBrownLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    "System Permissions",
                    style: GoogleFonts.fredoka(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warmBrown,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 1. Notification Permission Card
                  _permissionCard(
                    title: "Push Notifications",
                    subtitle: "Allows Donkey to post alarm alerts to your notification center.",
                    isGranted: _status.isNotificationGranted,
                    onRequest: () async {
                      await AlarmPermissionService().requestNotificationPermission();
                      _refreshPermissions();
                    },
                    onSettings: () async {
                      await AlarmPermissionService().openAppNotificationSettings();
                    },
                  ),
                  const SizedBox(height: 12),

                  // 2. Exact Alarm Permission Card
                  _permissionCard(
                    title: "Exact Alarm Access",
                    subtitle: "Required for exact wall-clock timing on Android 12+.",
                    isGranted: _status.isExactAlarmGranted,
                    onRequest: () async {
                      await AlarmPermissionService().requestExactAlarmPermission();
                      _refreshPermissions();
                    },
                    onSettings: () async {
                      await AlarmPermissionService().openExactAlarmSettings();
                    },
                  ),
                  const SizedBox(height: 12),

                  // 3. Display Over Other Apps (Overlay) Card
                  _permissionCard(
                    title: "Display Over Other Apps (Overlap)",
                    subtitle: "Allows the full-screen alarm to pop up immediately over YouTube, Games, and other apps.",
                    isGranted: _status.isOverlayGranted,
                    onRequest: () async {
                      await AlarmPermissionService().requestOverlayPermission();
                      _refreshPermissions();
                    },
                    onSettings: () async {
                      await AlarmPermissionService().requestOverlayPermission();
                    },
                  ),
                  const SizedBox(height: 12),

                  // 4. Usage Access (Donkey Circle Live App Detection)
                  _permissionCard(
                    title: "Donkey Circle Live App Sync",
                    subtitle: "Sends live foreground app data (e.g. YouTube, Instagram) to your companion when you snooze.",
                    isGranted: _status.isUsageAccessGranted,
                    onRequest: () async {
                      await AlarmPermissionService().requestUsageStatsPermission();
                      _refreshPermissions();
                    },
                    onSettings: () async {
                      await AlarmPermissionService().requestUsageStatsPermission();
                    },
                  ),
                  const SizedBox(height: 28),

                  // Test Alarm Section
                  Text(
                    "Test Alarm Pipeline",
                    style: GoogleFonts.fredoka(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warmBrown,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Schedules a real production alarm for 10 seconds from now. Test while using another app (YouTube) or when screen is locked.",
                    style: GoogleFonts.quicksand(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.warmBrownLight,
                    ),
                  ),
                  const SizedBox(height: 12),

                  AestheticButton(
                    text: _isTesting ? "SCHEDULING..." : "⏰ TEST ALARM IN 10 SECONDS (WATCH IT OVERLAP)",
                    isLoading: _isTesting,
                    onPressed: _triggerTestAlarm,
                    isFullWidth: true,
                    height: 52,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _permissionCard({
    required String title,
    required String subtitle,
    required bool isGranted,
    required VoidCallback onRequest,
    required VoidCallback onSettings,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.r20),
        border: Border.all(
          color: isGranted ? const Color(0xFFC7E2C7) : const Color(0xFFF7D6D0),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x084A3728),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isGranted ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isGranted ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                  color: isGranted ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.fredoka(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.warmBrown,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isGranted ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isGranted ? "ACTIVE" : "ACTION NEEDED",
                  style: GoogleFonts.quicksand(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isGranted ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: GoogleFonts.quicksand(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.warmBrownLight,
            ),
          ),
          if (!isGranted) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.donkeyBlue,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    onPressed: onRequest,
                    child: Text(
                      "Allow Access",
                      style: GoogleFonts.quicksand(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.settings_outlined, color: AppColors.warmBrownLight, size: 20),
                  onPressed: onSettings,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
