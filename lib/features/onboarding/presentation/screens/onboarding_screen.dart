import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';
import 'package:donkey/shared/widgets/donkey_companion_card.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String _selectedMascotId = 'mimi';

  @override
  Widget build(BuildContext context) {
    final mascots = MascotRegistry.allMascots;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert_rounded, color: AppColors.warmBrown),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Heading
              const Text(
                'Meet your\nDonkey friends',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.warmBrown,
                  letterSpacing: -0.5,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                "They'll help you remember\nthe little things in a cute way!",
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.warmBrownLight,
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Vertical list of horizontal companion cards
              Expanded(
                child: ListView.separated(
                  itemCount: mascots.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final mascot = mascots[index];
                    final isSelected = mascot.id == _selectedMascotId;
                    return DonkeyCompanionCard(
                      mascot: mascot,
                      isSelected: isSelected,
                      showRadio: false,
                      onTap: () {
                        setState(() {
                          _selectedMascotId = mascot.id;
                        });
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),
              DonkeyButton(
                text: 'Next',
                onPressed: widget.onComplete,
                height: 54,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

