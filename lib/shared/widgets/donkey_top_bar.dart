import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';

class DonkeyTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool showNotificationBell;
  final bool hasUnreadNotifications;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onMenuTap;
  final bool isRootHeader;

  const DonkeyTopBar({
    super.key,
    this.title = 'DONKEY',
    this.leading,
    this.actions,
    this.showNotificationBell = false,
    this.hasUnreadNotifications = false,
    this.onNotificationTap,
    this.onMenuTap,
    this.isRootHeader = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    Widget? leadingWidget = leading;
    if (leadingWidget == null && isRootHeader) {
      leadingWidget = IconButton(
        icon: const Icon(Icons.menu_rounded, color: AppColors.warmBrown, size: 24),
        onPressed: onMenuTap ?? () {},
      );
    }

    List<Widget> actionWidgets = actions ?? [];
    if (showNotificationBell) {
      actionWidgets = [
        ...actionWidgets,
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none_rounded, color: AppColors.warmBrown, size: 24),
              onPressed: onNotificationTap ?? () {},
            ),
            if (hasUnreadNotifications)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.danger,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 4),
      ];
    }

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: leadingWidget,
      centerTitle: true,
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: isRootHeader ? 22 : 18,
          letterSpacing: isRootHeader ? 2.0 : 0.2,
          color: AppColors.warmBrown,
        ),
      ),
      actions: actionWidgets,
    );
  }
}
