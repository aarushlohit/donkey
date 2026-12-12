import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/profile/presentation/screens/profile_stats_screen.dart';
import 'package:donkey/features/pairing/presentation/screens/circle_screen.dart';
import 'package:donkey/features/pairing/presentation/screens/circle_activity_sharing_screen.dart';
import 'package:donkey/features/achievements/presentation/screens/achievements_screen.dart';
import 'package:donkey/features/settings/presentation/screens/notification_settings_screen.dart';
import 'package:donkey/features/settings/presentation/screens/alarm_setup_screen.dart';
import 'package:donkey/shared/widgets/donkey_avatar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authRepo = context.watch<AuthRepository>();
    final user = authRepo.currentUser;
    final displayName = user?.displayName ?? "Aria";
    final email = user?.email ?? "ariaaa@example.com";
    final mascotId = user?.avatarMascotId ?? "donkey";

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Settings",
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // User Card Header (Mockup Screen #13)
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProfileStatsScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.r24),
                    border: Border.all(color: AppColors.borderSoft, width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0x064A3728),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      DonkeyAvatar(
                        mascotId: mascotId,
                        size: 48,
                        borderRadius: AppRadius.r16,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "$displayName 💙",
                              style: GoogleFonts.fredoka(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              email,
                              style: GoogleFonts.quicksand(
                                fontSize: 12,
                                color: AppColors.warmBrownLight,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.warmBrownSubtle, size: 22),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Companion & Achievements Group
              Text(
                "ACHIEVEMENTS & CIRCLE",
                style: GoogleFonts.fredoka(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 8),
              _SettingsGroup(
                children: [
                  _SettingsTile(
                    icon: Icons.emoji_events_outlined,
                    title: "Achievements & Badges",
                    subtitle: "View progress and unlocked stars",
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AchievementsScreen()),
                      );
                    },
                  ),
                  _SettingsTile(
                    icon: Icons.people_outline_rounded,
                    title: "Donkey Circle",
                    subtitle: "Manage shared friends and reminders",
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const CircleScreen()),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Preferences & Account Group (Mockup Screen #13)
              Text(
                "PREFERENCES & ACCOUNT",
                style: GoogleFonts.fredoka(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 8),
              _SettingsGroup(
                children: [
                  _SettingsTile(
                    icon: Icons.person_outline_rounded,
                    title: "Account & Profile",
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ProfileStatsScreen()),
                      );
                    },
                  ),
                  _SettingsTile(
                    icon: Icons.alarm_on_rounded,
                    title: "Make Donkey Reliable ⏰",
                    subtitle: "Alarm permissions & 10s test pipeline",
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AlarmSetupScreen()),
                      );
                    },
                  ),
                  _SettingsTile(
                    icon: Icons.notifications_none_rounded,
                    title: "Notification & Alarm Controls",
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()),
                      );
                    },
                  ),
                  _SettingsTile(
                    icon: Icons.share_location_rounded,
                    title: "Circle Activity Sharing",
                    subtitle: "Opt-in controls for shared reminder status",
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const CircleActivitySharingScreen()),
                      );
                    },
                  ),
                  _SettingsTile(
                    icon: Icons.devices_rounded,
                    title: "Device Sessions",
                    subtitle: "Active on this Android device",
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Current device: Active session 📱")),
                      );
                    },
                  ),
                  _SettingsTile(
                    icon: Icons.lock_outline_rounded,
                    title: "Privacy & Security",
                    subtitle: "Audit log and permissions",
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const CircleActivitySharingScreen()),
                      );
                    },
                  ),
                  _SettingsTile(
                    icon: Icons.info_outline_rounded,
                    title: "About Donkey",
                    subtitle: "Version 1.0.0 • Tiny friends, Big reminders",
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: "Donkey",
                        applicationVersion: "1.0.0",
                        applicationLegalese: "Tiny friends, Big reminders 🫏",
                      );
                    },
                  ),
                  _SettingsTile(
                    icon: Icons.logout_rounded,
                    title: "Log Out",
                    isDanger: true,
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r24)),
                          backgroundColor: AppColors.warmCream,
                          title: Text(
                            "Log out of Donkey? 🫏",
                            style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: AppColors.warmBrown, fontSize: 18),
                          ),
                          content: Text(
                            "Your little companions will be waiting for your return! 🌸",
                            style: GoogleFonts.quicksand(fontSize: 13, color: AppColors.warmBrownLight),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text("Stay", style: GoogleFonts.quicksand(color: AppColors.warmBrownLight, fontWeight: FontWeight.w700)),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                context.read<AuthRepository>().signOut();
                              },
                              child: Text("Log Out", style: GoogleFonts.quicksand(color: AppColors.danger, fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;

  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.r20),
        border: Border.all(color: AppColors.borderSoft, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x064A3728),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isDanger;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isDanger ? AppColors.dangerLight : AppColors.donkeyBlueLight,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: isDanger ? AppColors.danger : AppColors.donkeyBlue, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.fredoka(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: isDanger ? AppColors.danger : AppColors.textDark,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: GoogleFonts.quicksand(fontSize: 11, color: AppColors.warmBrownLight),
            )
          : null,
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.warmBrownSubtle, size: 20),
      onTap: onTap,
    );
  }
}
