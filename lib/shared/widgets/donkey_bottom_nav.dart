import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DonkeyBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const DonkeyBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 1, thickness: 1, color: Color(0xFFEDE0D4)),
          SafeArea(
            top: false,
            child: SizedBox(
              height: 58,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavTab(
                    icon: Icons.home_rounded,
                    label: "Home",
                    isSelected: currentIndex == 0,
                    onTap: () => onTap(0),
                  ),
                  _NavTab(
                    icon: Icons.add_circle_outline_rounded,
                    label: "Add",
                    isSelected: false,
                    onTap: () => onTap(1),
                  ),
                  _NavTab(
                    icon: Icons.calendar_today_outlined,
                    label: "Schedule",
                    isSelected: currentIndex == 2,
                    onTap: () => onTap(2),
                  ),
                  _NavTab(
                    icon: Icons.people_outline_rounded,
                    label: "Circle",
                    isSelected: currentIndex == 3,
                    onTap: () => onTap(3),
                  ),
                  _NavTab(
                    icon: Icons.settings_outlined,
                    label: "Settings",
                    isSelected: currentIndex == 4,
                    onTap: () => onTap(4),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavTab({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFEFF6FF) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                icon,
                size: 22,
                color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF8D6E63),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.quicksand(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF8D6E63),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
