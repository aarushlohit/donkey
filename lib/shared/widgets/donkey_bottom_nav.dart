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
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        height: 64,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: const Color(0xFFF0E6DF), width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A4A3728),
              blurRadius: 18,
              spreadRadius: 1,
              offset: Offset(0, 6),
            ),
            BoxShadow(
              color: Color(0x0A4A3728),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavTab(
                icon: Icons.home_rounded,
                selectedIcon: Icons.home_rounded,
                label: "Home",
                isSelected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavTab(
                icon: Icons.add_rounded,
                selectedIcon: Icons.add_rounded,
                label: "Add",
                isSelected: false,
                isCenterAdd: true,
                onTap: () => onTap(1),
              ),
              _NavTab(
                icon: Icons.calendar_today_outlined,
                selectedIcon: Icons.calendar_month_rounded,
                label: "Schedule",
                isSelected: currentIndex == 2,
                onTap: () => onTap(2),
              ),
              _NavTab(
                icon: Icons.people_outline_rounded,
                selectedIcon: Icons.people_rounded,
                label: "Circle",
                isSelected: currentIndex == 3,
                onTap: () => onTap(3),
              ),
              _NavTab(
                icon: Icons.settings_outlined,
                selectedIcon: Icons.settings_rounded,
                label: "Settings",
                isSelected: currentIndex == 4,
                onTap: () => onTap(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool isSelected;
  final bool isCenterAdd;
  final VoidCallback onTap;

  const _NavTab({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.isSelected,
    this.isCenterAdd = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isCenterAdd) {
      return Expanded(
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7CB5EC), Color(0xFF5A9BE4)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x335A9BE4),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.add_rounded,
                  size: 24,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFEAF4FF) : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                isSelected ? selectedIcon : icon,
                size: 21,
                color: isSelected ? const Color(0xFF4F8FD8) : const Color(0xFF8D6E63),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.quicksand(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? const Color(0xFF4F8FD8) : const Color(0xFF8D6E63),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
