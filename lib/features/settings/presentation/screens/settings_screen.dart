import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/profile/presentation/screens/profile_stats_screen.dart';
import 'package:donkey/features/pairing/presentation/screens/circle_screen.dart';
import 'package:donkey/features/room/presentation/screens/donkey_room_screen.dart';
import 'package:donkey/features/achievements/presentation/screens/achievements_screen.dart';
import 'package:donkey/shared/widgets/donkey_top_bar.dart';
import 'package:donkey/shared/widgets/donkey_avatar.dart';
import 'package:donkey/shared/widgets/donkey_badge.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: const DonkeyTopBar(
        title: "Settings",
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // User Card Header
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProfileStatsScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(AppRadius.r24),
                    border: Border.all(color: AppColors.borderSoft, width: 1.2),
                    boxShadow: AppShadows.soft,
                  ),
                  child: const Row(
                    children: [
                      DonkeyAvatar(
                        mascotId: 'donkey',
                        size: 52,
                        borderRadius: AppRadius.r16,
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  "Aria",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 17,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                SizedBox(width: 8),
                                DonkeyBadge(
                                  text: "Streak 🔥 5",
                                  type: DonkeyBadgeType.warning,
                                ),
                              ],
                            ),
                            SizedBox(height: 2),
                            Text(
                              "aria@donkey.app · Tap for Stats",
                              style: TextStyle(fontSize: 12, color: AppColors.warmBrownLight),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: AppColors.warmBrownSubtle),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Experience & Rooms Group
              const Text(
                "COMPANION & FUN",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 8),
              _SettingsGroup(
                children: [
                  _SettingsTile(
                    icon: Icons.meeting_room_outlined,
                    title: "Donkey Room",
                    subtitle: "Hang out and check in on your friends",
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const DonkeyRoomScreen()),
                      );
                    },
                  ),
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
                    icon: Icons.pets_outlined,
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

              // General Settings Group
              const Text(
                "PREFERENCES & ACCOUNT",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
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
                    icon: Icons.notifications_none_rounded,
                    title: "Notifications & Alarms",
                    onTap: () {},
                  ),
                  _SettingsTile(
                    icon: Icons.lock_outline_rounded,
                    title: "Privacy & Security",
                    onTap: () {},
                  ),
                  _SettingsTile(
                    icon: Icons.info_outline_rounded,
                    title: "About Donkey",
                    subtitle: "Version 1.0.0 • Made with 💙",
                    onTap: () {},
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
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(AppRadius.r20),
        border: Border.all(color: AppColors.borderSoft, width: 1.2),
        boxShadow: AppShadows.soft,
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

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.donkeyBlueLight,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.donkeyBlue, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textDark),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: const TextStyle(fontSize: 11, color: AppColors.warmBrownLight),
            )
          : null,
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.warmBrownSubtle, size: 20),
      onTap: onTap,
    );
  }
}

