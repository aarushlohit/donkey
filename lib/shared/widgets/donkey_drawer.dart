import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/profile/presentation/screens/profile_stats_screen.dart';
import 'package:donkey/features/notifications/presentation/screens/notification_center_sheet.dart';
import 'package:donkey/features/safety/presentation/screens/safety_hub_screen.dart';
import 'package:donkey/features/safety/presentation/screens/safety_permissions_screen.dart';

class DonkeyDrawer extends StatelessWidget {
  final Function(int tabIndex) onNavigateTab;
  final VoidCallback? onOpenCreateTask;

  const DonkeyDrawer({
    super.key,
    required this.onNavigateTab,
    this.onOpenCreateTask,
  });

  @override
  Widget build(BuildContext context) {
    final authRepo = context.watch<AuthRepository>();
    final user = authRepo.currentUser;
    final userName = user?.displayName ?? "Donkey Friend";
    final userEmail = user?.email ?? "friend@donkey.app";
    final avatarId = user?.avatarMascotId ?? "donkey";

    return Drawer(
      backgroundColor: AppColors.warmCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // ── Drawer Header with Mascot & Profile ──
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileStatsScreen()),
                );
              },
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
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
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.donkeyBlueLight,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.donkeyBlue.withValues(alpha: 0.4), width: 2),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Image.asset(
                          'assets/mascots/Avatars/$avatarId.png',
                          fit: BoxFit.contain,
                          errorBuilder: (ctx, err, st) => Image.asset('assets/characters/donkey/donkey_happy.png'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName,
                            style: GoogleFonts.fredoka(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.warmBrown,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            userEmail,
                            style: GoogleFonts.quicksand(
                              fontSize: 12,
                              color: AppColors.warmBrownLight,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.warmBrownSubtle),
                  ],
                ),
              ),
            ),

            // ── Navigation Items ──
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _drawerTile(
                    icon: Icons.person_outline_rounded,
                    title: "Profile",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ProfileStatsScreen()),
                      );
                    },
                  ),
                  _drawerTile(
                    icon: Icons.notifications_none_rounded,
                    title: "Notifications",
                    onTap: () {
                      Navigator.pop(context);
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const NotificationCenterSheet(),
                      );
                    },
                  ),
                  _drawerTile(
                    icon: Icons.alarm_add_rounded,
                    title: "Add Reminder",
                    onTap: () {
                      Navigator.pop(context);
                      if (onOpenCreateTask != null) {
                        onOpenCreateTask!();
                      }
                    },
                  ),
                  _drawerTile(
                    icon: Icons.calendar_today_rounded,
                    title: "Schedule",
                    onTap: () {
                      Navigator.pop(context);
                      onNavigateTab(1);
                    },
                  ),
                  _drawerTile(
                    icon: Icons.people_outline_rounded,
                    title: "Donkey Circle",
                    onTap: () {
                      Navigator.pop(context);
                      onNavigateTab(2);
                    },
                  ),
                  _drawerTile(
                    icon: Icons.shield_outlined,
                    title: "Safety & Care Hub 🛡️",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SafetyHubScreen()),
                      );
                    },
                  ),
                  _drawerTile(
                    icon: Icons.warning_amber_rounded,
                    title: "Emergency / SOS 🚨",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SafetyHubScreen()),
                      );
                    },
                  ),
                  _drawerTile(
                    icon: Icons.settings_outlined,
                    title: "Settings",
                    onTap: () {
                      Navigator.pop(context);
                      onNavigateTab(3);
                    },
                  ),
                  _drawerTile(
                    icon: Icons.privacy_tip_outlined,
                    title: "Help & Privacy",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SafetyPermissionsScreen()),
                      );
                    },
                  ),
                  const Divider(height: 20, color: Color(0xFFE8DFD8)),
                  _drawerTile(
                    icon: Icons.logout_rounded,
                    title: "Log out",
                    iconColor: AppColors.danger,
                    textColor: AppColors.danger,
                    onTap: () {
                      Navigator.pop(context);
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r24)),
                          backgroundColor: AppColors.warmCream,
                          title: Text("Log out of Donkey? 🐴", style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: AppColors.warmBrown)),
                          content: Text("You can sign back in anytime to access your companion reminders.", style: GoogleFonts.quicksand(fontSize: 13, color: AppColors.warmBrownLight)),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text("Cancel", style: GoogleFonts.quicksand(color: AppColors.warmBrownLight, fontWeight: FontWeight.w700)),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, foregroundColor: Colors.white),
                              onPressed: () async {
                                Navigator.pop(ctx);
                                await authRepo.signOut();
                              },
                              child: Text("Log out", style: GoogleFonts.fredoka(fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // ── App Footer / Version ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  Text(
                    "DONKEY v1.0.0 · Companion Engine",
                    style: GoogleFonts.quicksand(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmBrownLight.withValues(alpha: 0.7),
                    ),
                  ),
                  const Spacer(),
                  const Text("🐴💙", style: TextStyle(fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.r16),
        border: Border.all(color: const Color(0xFFEDE0D4), width: 1),
      ),
      child: ListTile(
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconColor != null ? iconColor.withValues(alpha: 0.1) : AppColors.donkeyBlueLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor ?? AppColors.donkeyBlue, size: 20),
        ),
        title: Text(
          title,
          style: GoogleFonts.fredoka(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: textColor ?? AppColors.warmBrown,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.warmBrownLight, size: 20),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r16)),
      ),
    );
  }
}
