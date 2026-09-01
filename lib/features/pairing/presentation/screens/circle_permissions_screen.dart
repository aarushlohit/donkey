import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';
import 'package:donkey/features/pairing/domain/models/remote_permissions.dart';
import 'package:donkey/features/pairing/presentation/screens/revoke_access_screen.dart';

class CirclePermissionsScreen extends StatefulWidget {
  final String userName;
  final String? controllerUserId;
  final VoidCallback? onRevoked;

  const CirclePermissionsScreen({
    super.key,
    required this.userName,
    this.controllerUserId,
    this.onRevoked,
  });

  @override
  State<CirclePermissionsScreen> createState() => _CirclePermissionsScreenState();
}

class _CirclePermissionsScreenState extends State<CirclePermissionsScreen> {
  bool _canSendReminders = true;
  bool _canScheduleReminders = true;
  bool _canSendCustomMessages = true;
  bool _canSeeCompletionStatus = true;
  bool _canSeeReminderHistory = false;
  bool _canShareLiveLocation = true;
  bool _canSendVoiceCheer = true;
  bool _canSendCameraCheckIn = true;
  bool _canReceiveSosAlerts = true;

  void _syncPermissions() {
    if (widget.controllerUserId == null || widget.controllerUserId!.isEmpty) return;
    final repo = context.read<PairingRepository>();
    final permissions = RemotePermissions(
      canCreateRemoteTasks: _canScheduleReminders,
      canSendReminders: _canSendReminders,
      canScheduleReminders: _canScheduleReminders,
      canSendCustomMessages: _canSendCustomMessages,
      canSeeCompletionStatus: _canSeeCompletionStatus,
      canSeeReminderHistory: _canSeeReminderHistory,
      canShareLiveLocation: _canShareLiveLocation,
      canSendVoiceCheer: _canSendVoiceCheer,
      canSendCameraCheckIn: _canSendCameraCheckIn,
      canReceiveSosAlerts: _canReceiveSosAlerts,
    );
    repo.updatePermissions(widget.controllerUserId!, permissions);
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
          "${widget.userName} 💗 Permissions",
          style: GoogleFonts.fredoka(
            fontSize: 18,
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),

              // ── Reminders & Tasks Category ──
              Text(
                "REMINDERS & NUDGES",
                style: GoogleFonts.fredoka(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmBrownLight,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 6),
              _PermissionTile(
                title: "Send reminders",
                subtitle: "Allow ${widget.userName} to send you reminders",
                value: _canSendReminders,
                onChanged: (v) {
                  setState(() => _canSendReminders = v);
                  _syncPermissions();
                },
              ),
              _PermissionTile(
                title: "Schedule reminders",
                subtitle: "Allow ${widget.userName} to schedule reminders",
                value: _canScheduleReminders,
                onChanged: (v) {
                  setState(() => _canScheduleReminders = v);
                  _syncPermissions();
                },
              ),
              _PermissionTile(
                title: "Send custom messages",
                subtitle: "Allow ${widget.userName} to send custom messages",
                value: _canSendCustomMessages,
                onChanged: (v) {
                  setState(() => _canSendCustomMessages = v);
                  _syncPermissions();
                },
              ),
              _PermissionTile(
                title: "See completion status",
                subtitle: "Allow ${widget.userName} to see when you complete",
                value: _canSeeCompletionStatus,
                onChanged: (v) {
                  setState(() => _canSeeCompletionStatus = v);
                  _syncPermissions();
                },
              ),
              _PermissionTile(
                title: "See reminder history",
                subtitle: "Allow ${widget.userName} to see your reminder history",
                value: _canSeeReminderHistory,
                onChanged: (v) {
                  setState(() => _canSeeReminderHistory = v);
                  _syncPermissions();
                },
              ),

              const SizedBox(height: 18),
              // ── Safety & Care Category ──
              Text(
                "SAFETY, CARE & LOCATION",
                style: GoogleFonts.fredoka(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2E7D32),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 6),
              _PermissionTile(
                title: "📍 Live Location Sharing",
                subtitle: "Allow ${widget.userName} to view your live GPS radar",
                value: _canShareLiveLocation,
                onChanged: (v) {
                  setState(() => _canShareLiveLocation = v);
                  _syncPermissions();
                },
              ),
              _PermissionTile(
                title: "🎙️ Voice Walkie-Talkie & Cheers",
                subtitle: "Allow voice check-ins & cheer notes",
                value: _canSendVoiceCheer,
                onChanged: (v) {
                  setState(() => _canSendVoiceCheer = v);
                  _syncPermissions();
                },
              ),
              _PermissionTile(
                title: "📷 Visual Photo Check-In",
                subtitle: "Allow sharing safety camera photos",
                value: _canSendCameraCheckIn,
                onChanged: (v) {
                  setState(() => _canSendCameraCheckIn = v);
                  _syncPermissions();
                },
              ),
              _PermissionTile(
                title: "🚨 Emergency SOS Alerts",
                subtitle: "Receive loud panic alerts & beacons",
                value: _canReceiveSosAlerts,
                onChanged: (v) {
                  setState(() => _canReceiveSosAlerts = v);
                  _syncPermissions();
                },
              ),

              const SizedBox(height: 32),

              // Remove from Circle Button
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => RevokeAccessScreen(
                        userName: widget.userName,
                        onRevokeConfirmed: () {
                          if (widget.controllerUserId != null && widget.controllerUserId!.isNotEmpty) {
                            context.read<PairingRepository>().revokePairing(widget.controllerUserId!);
                          }
                          Navigator.of(context).pop(); // pop revoke screen
                          widget.onRevoked?.call();
                          Navigator.of(context).pop(); // pop permissions screen
                        },
                      ),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFEF9A9A), width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.r20),
                  ),
                ),
                child: Text(
                  "Remove from Circle",
                  style: GoogleFonts.quicksand(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFE53935),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PermissionTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.r20),
        border: Border.all(color: AppColors.borderSoft, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x084A3728),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.fredoka(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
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
            value: value,
            onChanged: onChanged,
            activeTrackColor: const Color(0xFF81C784),
            activeThumbColor: const Color(0xFF2E7D32),
            inactiveTrackColor: const Color(0xFFE0E0E0),
            inactiveThumbColor: Colors.white,
          ),
        ],
      ),
    );
  }
}
