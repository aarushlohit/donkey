import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:donkey/core/theme/design_tokens.dart';

class SafetyPermissionsScreen extends StatefulWidget {
  const SafetyPermissionsScreen({super.key});

  @override
  State<SafetyPermissionsScreen> createState() => _SafetyPermissionsScreenState();
}

class _SafetyPermissionsScreenState extends State<SafetyPermissionsScreen> {
  Map<String, PermissionStatus> _statuses = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    setState(() => _isLoading = true);
    final Map<String, PermissionStatus> results = {};

    if (!kIsWeb && Platform.isAndroid) {
      results['Notifications'] = await Permission.notification.status;
      results['Exact Alarm'] = await Permission.scheduleExactAlarm.status;
      results['Location'] = await Permission.location.status;
      results['Background Location'] = await Permission.locationAlways.status;
      results['Sensors / Motion'] = await Permission.sensors.status;
      results['Camera'] = await Permission.camera.status;
      results['Microphone'] = await Permission.microphone.status;
      results['System Overlay'] = await Permission.systemAlertWindow.status;
    } else {
      results['Notifications'] = await Permission.notification.status;
      results['Location'] = await Permission.location.status;
      results['Camera'] = await Permission.camera.status;
      results['Microphone'] = await Permission.microphone.status;
    }

    if (mounted) {
      setState(() {
        _statuses = results;
        _isLoading = false;
      });
    }
  }

  Future<void> _requestPermission(String name) async {
    Permission? perm;
    switch (name) {
      case 'Notifications':
        perm = Permission.notification;
        break;
      case 'Exact Alarm':
        perm = Permission.scheduleExactAlarm;
        break;
      case 'Location':
        perm = Permission.location;
        break;
      case 'Background Location':
        perm = Permission.locationAlways;
        break;
      case 'Sensors / Motion':
        perm = Permission.sensors;
        break;
      case 'Camera':
        perm = Permission.camera;
        break;
      case 'Microphone':
        perm = Permission.microphone;
        break;
      case 'System Overlay':
        perm = Permission.systemAlertWindow;
        break;
    }

    if (perm != null) {
      final status = await perm.request();
      if (status.isPermanentlyDenied) {
        await openAppSettings();
      }
      _checkPermissions();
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
          "Safety Permissions 🛡️",
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.warmBrown,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.donkeyBlue))
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Explanatory Banner
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.r20),
                        border: Border.all(color: AppColors.borderSoft, width: 1.2),
                      ),
                      child: Row(
                        children: [
                          const Text("🔒", style: TextStyle(fontSize: 26)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Transparent Privacy Guarantee",
                                  style: GoogleFonts.fredoka(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.warmBrown,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "Donkey requests permissions only for features you explicitly use. No background snooping, no secret recording.",
                                  style: GoogleFonts.quicksand(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.warmBrownLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    Text(
                      "APP PERMISSIONS",
                      style: GoogleFonts.fredoka(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: AppColors.warmBrown,
                      ),
                    ),
                    const SizedBox(height: 10),

                    ..._statuses.entries.map((entry) {
                      final name = entry.key;
                      final status = entry.value;
                      final isGranted = status.isGranted || status.isLimited;

                      String desc = "";
                      IconData icon = Icons.security;

                      switch (name) {
                        case 'Notifications':
                          desc = "Receive reminder alarms, Circle alerts & SOS notifications";
                          icon = Icons.notifications_active_rounded;
                          break;
                        case 'Exact Alarm':
                          desc = "Trigger alarms at the exact minute even when screen is locked";
                          icon = Icons.alarm_rounded;
                          break;
                        case 'Location':
                          desc = "Share GPS beacon with Circle during live sharing or SOS";
                          icon = Icons.location_on_rounded;
                          break;
                        case 'Background Location':
                          desc = "Maintain continuous GPS updates during active 15m/1h beacon";
                          icon = Icons.my_location_rounded;
                          break;
                        case 'Sensors / Motion':
                          desc = "Detect 3 physical shakes to trigger Emergency SOS";
                          icon = Icons.vibration_rounded;
                          break;
                        case 'Camera':
                          desc = "Take quick safety photo check-ins to share with Circle";
                          icon = Icons.camera_alt_rounded;
                          break;
                        case 'Microphone':
                          desc = "Record hold-to-speak voice cheer & SOS audio evidence";
                          icon = Icons.mic_rounded;
                          break;
                        case 'System Overlay':
                          desc = "Display high-priority full-screen alarm over lock screen";
                          icon = Icons.fullscreen_rounded;
                          break;
                      }

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.r20),
                          border: Border.all(
                            color: isGranted ? const Color(0xFFC8E6C9) : AppColors.borderSoft,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isGranted ? const Color(0xFFE8F5E9) : AppColors.ivorySurface,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                icon,
                                color: isGranted ? const Color(0xFF2E7D32) : AppColors.warmBrownLight,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        name,
                                        style: GoogleFonts.fredoka(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.warmBrown,
                                        ),
                                      ),
                                      const Spacer(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: isGranted ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                                          borderRadius: BorderRadius.circular(AppRadius.pill),
                                        ),
                                        child: Text(
                                          isGranted ? "Allowed" : "Not Allowed",
                                          style: GoogleFonts.fredoka(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: isGranted ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    desc,
                                    style: GoogleFonts.quicksand(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.warmBrownLight,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    height: 34,
                                    child: OutlinedButton(
                                      onPressed: () => _requestPermission(name),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.donkeyBlueDark,
                                        side: const BorderSide(color: AppColors.donkeyBlue),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(AppRadius.pill),
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 14),
                                      ),
                                      child: Text(
                                        isGranted ? "Recheck / Manage" : "Enable Permission",
                                        style: GoogleFonts.fredoka(fontSize: 12, fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
      ),
    );
  }
}
