import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/achievements/presentation/screens/achievements_screen.dart';

class DonkeyRoomScreen extends StatefulWidget {
  const DonkeyRoomScreen({super.key});

  @override
  State<DonkeyRoomScreen> createState() => _DonkeyRoomScreenState();
}

class _DonkeyRoomScreenState extends State<DonkeyRoomScreen> {
  int _activeNavIndex = 1; // Default to Friends
  String _activeSpeechBubble = "Welcome to our cozy Donkey Room! 🌸";

  void _tapCompanion(String name, String quote) {
    setState(() {
      _activeSpeechBubble = quote;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthRepository>();
    final user = auth.currentUser;
    final xp = user?.xp ?? 420;
    final hearts = user?.hearts ?? 5;

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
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
              border: Border.all(color: const Color(0xFFE8DFD8)),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: Color(0xFF5D3A1A), size: 18),
          ),
        ),
        actions: [
          // Hearts Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: const Color(0xFFE8DFD8)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("💗", style: TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
                Text(
                  "$hearts",
                  style: GoogleFonts.fredoka(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF3E2723),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // XP / Coins Badge
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: const Color(0xFFE8DFD8)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("🪙", style: TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
                Text(
                  "$xp",
                  style: GoogleFonts.fredoka(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF3E2723),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Speech Bubble from Active Companion
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.r20),
                border: Border.all(color: const Color(0xFFE8DFD8), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x0A4A3728),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Text("💬", style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _activeSpeechBubble,
                      style: GoogleFonts.quicksand(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF5D3A1A),
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms),

            // Cozy Room Viewport (Mockup Screen #16)
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.r28),
                  border: Border.all(color: const Color(0xFFE8DFD8), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0x104A3728),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Cozy Room Backdrop Illustration
                    Image.asset(
                      'assets/mascots/dashboard.png',
                      fit: BoxFit.cover,
                    ),

                    // Interactive Companions in Room
                    // 1. Puppy in Foreground
                    Positioned(
                      bottom: 20,
                      left: 120,
                      child: GestureDetector(
                        onTap: () => _tapCompanion("Puppy", "Woof! Let's go for a walk and stay energetic! 🐕"),
                        child: SizedBox(
                          width: 85,
                          height: 85,
                          child: Image.asset('assets/characters/puppy/puppy_happy.png', fit: BoxFit.contain),
                        ),
                      ),
                    ),

                    // 2. Bunny in Center
                    Positioned(
                      bottom: 80,
                      right: 110,
                      child: GestureDetector(
                        onTap: () => _tapCompanion("Bunny", "Stay healthy! Did you drink some water? 🐰💧"),
                        child: SizedBox(
                          width: 75,
                          height: 75,
                          child: Image.asset('assets/characters/bunny/bunny_happy.png', fit: BoxFit.contain),
                        ),
                      ),
                    ),

                    // 3. Sleeping Panda on the left rug
                    Positioned(
                      bottom: 40,
                      left: 10,
                      child: GestureDetector(
                        onTap: () => _tapCompanion("Panda", "Zzz... 10 more minutes of nap time... 🐼💤"),
                        child: SizedBox(
                          width: 80,
                          height: 80,
                          child: Image.asset('assets/characters/panda/panda_sleep.png', fit: BoxFit.contain),
                        ),
                      ),
                    ),

                    // 4. Mochi Teddy
                    Positioned(
                      bottom: 50,
                      left: 70,
                      child: GestureDetector(
                        onTap: () => _tapCompanion("Mochi", "Yum! Don't forget your healthy meal! 🧸🍲"),
                        child: SizedBox(
                          width: 70,
                          height: 70,
                          child: Image.asset('assets/characters/mochi/mochi_lunch.png', fit: BoxFit.contain),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Donkey Room Bottom Navigation (Decor / Friends / Achievements / Shop)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.r24),
                border: Border.all(color: const Color(0xFFE8DFD8), width: 1.2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _RoomNavBtn(
                    icon: "🪴",
                    label: "Decor",
                    isSelected: _activeNavIndex == 0,
                    onTap: () => setState(() => _activeNavIndex = 0),
                  ),
                  _RoomNavBtn(
                    icon: "🐾",
                    label: "Friends",
                    isSelected: _activeNavIndex == 1,
                    onTap: () => setState(() => _activeNavIndex = 1),
                  ),
                  _RoomNavBtn(
                    icon: "🏆",
                    label: "Achievements",
                    isSelected: _activeNavIndex == 2,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AchievementsScreen()),
                      );
                    },
                  ),
                  _RoomNavBtn(
                    icon: "🛍️",
                    label: "Shop",
                    isSelected: _activeNavIndex == 3,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Donkey Shop opening soon with cute room decor! 🌸")),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomNavBtn extends StatelessWidget {
  final String icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoomNavBtn({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.quicksand(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? AppColors.donkeyBlue : const Color(0xFF795548),
            ),
          ),
        ],
      ),
    );
  }
}
