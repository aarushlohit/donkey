import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/shared/widgets/donkey_top_bar.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key});

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen> {
  String _pairingCode = "7K4P-92";

  void _regenerateCode() {
    setState(() {
      _pairingCode = "9M2K-48";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: DonkeyTopBar(
        title: "Pair Device",
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.warmBrown),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                "Invite to your\nDonkey Circle",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.warmBrown,
                  letterSpacing: -0.5,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              const Text(
                "Share this code with someone you trust 🌸",
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.warmBrownLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),

              // Code Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.donkeyBlueLight,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.donkeyBlue.withValues(alpha: 0.3), width: 1.5),
                ),
                child: Column(
                  children: [
                    Text(
                      _pairingCode,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                        color: AppColors.donkeyBlue,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.access_time_rounded, size: 14, color: AppColors.warmBrownLight),
                        SizedBox(width: 4),
                        Text(
                          "Expires in 09:48",
                          style: TextStyle(fontSize: 12, color: AppColors.warmBrownLight, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // QR Code Box
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.borderSoft, width: 1.2),
                  boxShadow: AppShadows.soft,
                ),
                child: QrImageView(
                  data: _pairingCode,
                  version: QrVersions.auto,
                  size: 160.0,
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: AppColors.warmBrown,
                  ),
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: AppColors.warmBrown,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Share Code Button
              DonkeyButton(
                text: "Share Code 💙",
                height: 52,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Pairing Code $_pairingCode copied to clipboard!")),
                  );
                },
              ),
              const SizedBox(height: 12),

              DonkeyButton.outline(
                text: "Generate New Code",
                height: 48,
                onPressed: _regenerateCode,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

