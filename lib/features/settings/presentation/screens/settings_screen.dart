import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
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
    final authRepo = context.watch<AuthRepository>();
    final user = authRepo.currentUser;
    final displayName = user?.displayName ?? "Aria";
    final email = user?.email ?? "aria@example.com";
    final mascotId = user?.avatarMascotId ?? "donkey";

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
                  child: Row(
                    children: [
                      DonkeyAvatar(
                        mascotId: mascotId,
                        size: 52,
                        borderRadius: AppRadius.r16,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  displayName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 17,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const DonkeyBadge(
                                  text: "5 Day Streak 🔥",
                                  type: DonkeyBadgeType.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              email,
                              style: const TextStyle(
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
                          title: const Text(
                            "Log out of Donkey? 🫏",
                            style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.warmBrown, fontSize: 18),
                          ),
                          content: const Text(
                            "Your little companions will be waiting for your return! 🌸",
                            style: TextStyle(fontSize: 13, color: AppColors.warmBrownLight),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text("Stay", style: TextStyle(color: AppColors.warmBrownLight, fontWeight: FontWeight.w600)),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                context.read<AuthRepository>().signOut();
                              },
                              child: const Text("Log Out", style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w800)),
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
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 14,
          color: isDanger ? AppColors.danger : AppColors.textDark,
        ),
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

