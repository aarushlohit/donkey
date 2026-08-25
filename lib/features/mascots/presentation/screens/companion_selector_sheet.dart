import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';
import 'package:donkey/shared/widgets/donkey_companion_card.dart';

class CompanionSelectorSheet extends StatefulWidget {
  final String selectedMascotId;

  const CompanionSelectorSheet({
    super.key,
    required this.selectedMascotId,
  });

  @override
  State<CompanionSelectorSheet> createState() => _CompanionSelectorSheetState();
}

class _CompanionSelectorSheetState extends State<CompanionSelectorSheet> {
  late String _currentSelectedId;

  @override
  void initState() {
    super.initState();
    _currentSelectedId = widget.selectedMascotId;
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
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderSoft,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Header row with close button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Choose Companion",
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: AppColors.warmBrown,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, color: AppColors.warmBrown, size: 22),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 14),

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

                  return DonkeyCompanionCard(
                    mascot: mascot,
                    isSelected: isSelected,
                    showRadio: true,
                    onTap: () {
                      setState(() {
                        _currentSelectedId = mascot.id;
                      });
                    },
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Select button
          DonkeyButton(
            text: "Select ${selectedMascot.name}",
            height: 52,
            onPressed: () => Navigator.of(context).pop(_currentSelectedId),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

