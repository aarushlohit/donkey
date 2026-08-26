import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/mascots/domain/models/mascot_profile.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class CompanionSelectorSheet extends StatefulWidget {
  final String? selectedMascotId;
  final String? currentMascotId;
  final ValueChanged<MascotProfile>? onCompanionSelected;

  const CompanionSelectorSheet({
    super.key,
    this.selectedMascotId,
    this.currentMascotId,
    this.onCompanionSelected,
  });

  @override
  State<CompanionSelectorSheet> createState() => _CompanionSelectorSheetState();
}

class _CompanionSelectorSheetState extends State<CompanionSelectorSheet> {
  late String _currentSelectedId;

  @override
  void initState() {
    super.initState();
    _currentSelectedId = widget.selectedMascotId ?? widget.currentMascotId ?? 'mimi';
  }

  @override
  Widget build(BuildContext context) {
    final mascots = MascotRegistry.allMascots;
    final selectedMascot = MascotRegistry.getById(_currentSelectedId);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.warmCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.r28)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderSoft,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Header (Mockup Screen #5)
          Center(
            child: Column(
              children: [
                Text(
                  "Choose your friend",
                  style: GoogleFonts.fredoka(
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    color: AppColors.warmBrown,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  "They will remind you in their own cute way 💙",
                  style: GoogleFonts.quicksand(
                    fontSize: 13,
                    color: AppColors.warmBrownLight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // List of companion options
          Flexible(
            child: SingleChildScrollView(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: mascots.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final mascot = mascots[index];
                  final isSelected = mascot.id == _currentSelectedId;

                  return GestureDetector(
                    onTap: () {
                      setState(() => _currentSelectedId = mascot.id);
                      widget.onCompanionSelected?.call(mascot);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.donkeyBlueLight : Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.r20),
                        border: Border.all(
                          color: isSelected ? AppColors.donkeyBlue : AppColors.borderSoft,
                          width: isSelected ? 1.5 : 1.2,
                        ),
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
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: mascot.lightColor,
                            child: Image.asset(mascot.assetForState('idle'), fit: BoxFit.contain),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${mascot.name} — ${mascot.displayName == 'Mimi' ? 'Cat' : mascot.displayName == 'Mochi' ? 'Teddy' : mascot.displayName == 'Bunny' ? 'Rabbit' : mascot.displayName == 'Panda' ? 'Panda' : mascot.displayName == 'Puppy' ? 'Dog' : 'Donkey'}",
                                  style: GoogleFonts.fredoka(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  mascot.subtitle,
                                  style: GoogleFonts.quicksand(
                                    fontSize: 12,
                                    color: AppColors.warmBrownLight,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected ? AppColors.donkeyBlue : Colors.transparent,
                              border: Border.all(
                                color: isSelected ? AppColors.donkeyBlue : AppColors.warmBrownSubtle,
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? const Center(
                                    child: Icon(Icons.circle, color: Colors.white, size: 8),
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Auto-selected indicator footer
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("✨", style: TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Text(
                "Auto selected based on category",
                style: GoogleFonts.quicksand(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFD97706),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Select button
          DonkeyButton(
            text: "Select ${selectedMascot.name}",
            height: 52,
            onPressed: () {
              widget.onCompanionSelected?.call(selectedMascot);
              Navigator.of(context).pop(_currentSelectedId);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
