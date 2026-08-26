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
          content: Text("⏰ Test alarm scheduled for 10 seconds! Close the app or lock the screen now to test delivery."),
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
                                "On-Time Reminders",
                                style: GoogleFonts.fredoka(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.warmBrown,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Donkey needs exact alarm permissions so your companion can wake up and remind you on time.",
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
                    subtitle: "Allows Donkey to post reminder alerts to your device.",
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

                  // 3. Full-Screen Intent Card
                  _permissionCard(
                    title: "Full-Screen Alarms",
                    subtitle: "Allows Donkey to show full-screen companion alarms.",
                    isGranted: _status.isFullScreenIntentAllowed,
                    onRequest: () async {
                      await AlarmPermissionService().openAppNotificationSettings();
                    },
                    onSettings: () async {
                      await AlarmPermissionService().openAppNotificationSettings();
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
                    "Schedules a real production alarm for 10 seconds from now. Test while Donkey is backgrounded or device is locked.",
                    style: GoogleFonts.quicksand(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.warmBrownLight,
                    ),
                  ),
                  const SizedBox(height: 12),

                  AestheticButton(
                    text: _isTesting ? "SCHEDULING..." : "⏰ TEST ALARM IN 10 SECONDS",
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
          color: isGranted ? const Color(0xFFD4E8DC) : const Color(0xFFF7D8D6),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isGranted ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
            color: isGranted ? const Color(0xFF4CAF50) : const Color(0xFFE53935),
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.fredoka(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.warmBrown,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.quicksand(
                    fontSize: 12,
                    color: AppColors.warmBrownLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isGranted ? const Color(0xFFEAF4FF) : AppColors.donkeyBlue,
              foregroundColor: isGranted ? const Color(0xFF4F8FD8) : Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: isGranted ? onSettings : onRequest,
            child: Text(
              isGranted ? "Granted" : "Enable",
              style: GoogleFonts.quicksand(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
