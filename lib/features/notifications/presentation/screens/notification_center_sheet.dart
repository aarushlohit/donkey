import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/notifications/data/notification_repository.dart';
import 'package:donkey/features/notifications/domain/models/notification_item.dart';
import 'package:donkey/features/pairing/presentation/screens/circle_screen.dart';
import 'package:donkey/features/safety/presentation/screens/safety_hub_screen.dart';

class NotificationCenterSheet extends StatelessWidget {
  const NotificationCenterSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final notifRepo = context.watch<NotificationRepository>();
    final notifications = notifRepo.notifications;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.warmCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Handle Bar ──
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD7CCC8),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Header Row ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "NOTIFICATIONS",
                style: GoogleFonts.fredoka(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmBrown,
                ),
              ),
              if (notifications.isNotEmpty)
                TextButton(
                  onPressed: () => notifRepo.markAllAsRead(),
                  child: Text(
                    "Mark all read",
                    style: GoogleFonts.quicksand(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.donkeyBlueDark,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Notifications List ──
          if (notifications.isEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Column(
                  children: [
                    const Text("🔔", style: TextStyle(fontSize: 36)),
                    const SizedBox(height: 10),
                    Text(
                      "No notifications yet",
                      style: GoogleFonts.fredoka(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.warmBrown),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Donkey will alert you when your reminders, Circle events, or check-ins arrive! 🌸",
                      style: GoogleFonts.quicksand(fontSize: 13, color: AppColors.warmBrownLight),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: notifications.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = notifications[index];
                  final isRead = item.isRead;

                  return Dismissible(
                    key: Key(item.id),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => notifRepo.deleteNotification(item.id),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFCDD2),
                        borderRadius: BorderRadius.circular(AppRadius.r16),
                      ),
                      child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFC62828)),
                    ),
                    child: GestureDetector(
                      onTap: () {
                        notifRepo.markAsRead(item.id);
                        Navigator.pop(context);
                        if (item.type == NotificationType.circleInvite ||
                            item.type == NotificationType.circleAccepted ||
                            item.type == NotificationType.circleCustomReminder) {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const CircleScreen()),
                          );
                        } else if (item.type == NotificationType.sosActive ||
                            item.type == NotificationType.sosResolved ||
                            item.type == NotificationType.safetyCheckin) {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const SafetyHubScreen()),
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isRead ? Colors.white.withValues(alpha: 0.7) : Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.r16),
                          border: Border.all(
                            color: isRead ? AppColors.borderSoft : AppColors.donkeyBlue.withValues(alpha: 0.5),
                            width: isRead ? 1 : 1.5,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: isRead ? AppColors.ivorySurface : AppColors.donkeyBlueLight,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  item.iconEmoji,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.title,
                                          style: GoogleFonts.fredoka(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: isRead ? AppColors.warmBrownLight : AppColors.warmBrown,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Text(
                                        DateFormat("h:mm a").format(item.timestamp),
                                        style: GoogleFonts.quicksand(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.warmBrownLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.body,
                                    style: GoogleFonts.quicksand(
                                      fontSize: 12.5,
                                      color: isRead ? AppColors.warmBrownLight : AppColors.textDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
