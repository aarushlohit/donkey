import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/shared/widgets/donkey_top_bar.dart';
import 'package:donkey/shared/widgets/donkey_badge.dart';

class DonkeyRoomScreen extends StatefulWidget {
  const DonkeyRoomScreen({super.key});

  @override
  State<DonkeyRoomScreen> createState() => _DonkeyRoomScreenState();
}

class _DonkeyRoomScreenState extends State<DonkeyRoomScreen> {
  String _activeMascotId = 'donkey';
  String _activeState = 'idle';

  final List<Map<String, String>> _moods = [
    {"label": "Idle 🌸", "state": "idle"},
    {"label": "Study 📚", "state": "study"},
    {"label": "Food 🍲", "state": "lunch"},
    {"label": "Sleep 🌙", "state": "sleep"},
    {"label": "Celebrate 🎉", "state": "celebration"},
  ];

  @override
  Widget build(BuildContext context) {
    final mascot = MascotRegistry.getById(_activeMascotId);

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: DonkeyTopBar(
        title: "Donkey Room",
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.warmBrown),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: DonkeyBadge(
              text: "420 💗",
              type: DonkeyBadgeType.primary,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Cozy Room Scene Viewport
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFFFF7EA),
                      Color(0xFFFBF2DC),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.r28),
                  border: Border.all(color: AppColors.borderSoft, width: 1.5),
                  boxShadow: AppShadows.soft,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Cozy Room window
                    Positioned(
                      top: 24,
                      left: 24,
                      child: Container(
                        width: 70,
                        height: 85,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEBF6FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderSoft, width: 2),
                        ),
                        child: const Icon(Icons.wb_sunny_outlined, color: AppColors.warning, size: 28),
                      ),
                    ),

                    // Speech bubble from active friend
                    Positioned(
                      top: 40,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(color: AppColors.borderSoft, width: 1.2),
                          boxShadow: AppShadows.soft,
                        ),
                        child: Text(
                          "Welcome to my cozy space! ✨",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: mascot.primaryColor,
                          ),
                        ),
                      ),
                    ),

                    // Large Center Active Mascot
                    Positioned(
                      bottom: 40,
                      child: SizedBox(
                        width: 170,
                        height: 170,
                        child: Image.asset(
                          mascot.assetForState(_activeState),
                          fit: BoxFit.contain,
                          semanticLabel: '${mascot.name} in room',
                          errorBuilder: (context, error, stackTrace) => Image.asset(
                            mascot.assetForState('idle'),
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Companion Picker Row
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: MascotRegistry.allMascots.map((m) {
                  final isSel = m.id == _activeMascotId;
                  return GestureDetector(
                    onTap: () => setState(() => _activeMascotId = m.id),
                    child: AnimatedContainer(
                      duration: AppAnimations.fast,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSel ? m.lightColor : Colors.transparent,
                        border: Border.all(
                          color: isSel ? m.primaryColor : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 22,
                        backgroundColor: m.primaryColor.withValues(alpha: 0.12),
                        child: Image.asset(m.assetForState('idle'), fit: BoxFit.contain),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            // Mood / Activity Pills
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _moods.map((m) {
                    final isSel = m["state"] == _activeState;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _activeState = m["state"]!),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSel ? AppColors.donkeyBlueLight : AppColors.cardSurface,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: isSel ? AppColors.donkeyBlue : AppColors.borderSoft,
                              width: 1.2,
                            ),
                          ),
                          child: Text(
                            m["label"]!,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                              color: isSel ? AppColors.donkeyBlue : AppColors.warmBrown,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

