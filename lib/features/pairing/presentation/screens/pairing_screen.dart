import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key});

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen> {
  late String _pairingCode;
  int _remainingSeconds = 600; // 10 minutes
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pairingCode = _generateRandomCode();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _generateRandomCode() {
    const chars = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
    final rnd = Random();
    final p1 = List.generate(4, (_) => chars[rnd.nextInt(chars.length)]).join();
    final p2 = List.generate(2, (_) => chars[rnd.nextInt(chars.length)]).join();
    return '$p1-$p2';
  }

  void _startTimer() {
    _timer?.cancel();
    _remainingSeconds = 600;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        t.cancel();
      }
    });
  }

  String get _formattedTime {
    final m = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _regenerateCode() {
    setState(() {
      _pairingCode = _generateRandomCode();
    });
    _startTimer();
  }

  void _showEnterCodeDialog() {
    final codeCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r24)),
        backgroundColor: AppColors.warmCream,
        title: Text(
          "Enter Friend's Code 🌸",
          style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: AppColors.warmBrown),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Type the 6-character code shared by your friend.",
              style: GoogleFonts.quicksand(fontSize: 13, color: AppColors.warmBrownLight),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.r16),
                border: Border.all(color: AppColors.borderSoft),
              ),
              child: TextField(
                controller: codeCtrl,
                textCapitalization: TextCapitalization.characters,
                textAlign: TextAlign.center,
                style: GoogleFonts.fredoka(fontSize: 22, letterSpacing: 3, color: AppColors.donkeyBlue),
                decoration: const InputDecoration(
                  hintText: "e.g. 7K4P-92",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Cancel", style: GoogleFonts.quicksand(color: AppColors.warmBrownLight, fontWeight: FontWeight.w700)),
          ),
          DonkeyButton(
            text: "Connect 💙",
            isFullWidth: false,
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Connected with code ${codeCtrl.text.toUpperCase()}! 🌸")),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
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
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: AppColors.warmBrown, size: 18),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _showEnterCodeDialog,
            child: Text(
              "Enter Code",
              style: GoogleFonts.quicksand(
                color: AppColors.donkeyBlueDark,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Title (Mockup Screen #10)
              Text(
                "Invite to your\nDonkey Circle",
                style: GoogleFonts.fredoka(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmBrown,
                  height: 1.25,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 400.ms),
              const SizedBox(height: 6),
              Text(
                "Share this code with someone\nyou trust",
                style: GoogleFonts.quicksand(
                  fontSize: 14,
                  color: AppColors.warmBrownLight,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 400.ms, delay: 150.ms),
              const SizedBox(height: 24),

              // Code Display Card (Soft Sky-Blue card matching Mockup #10)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.donkeyBlueLight,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: const Color(0xFFDCEEFF), width: 1.5),
                ),
                child: Column(
                  children: [
                    Text(
                      _pairingCode,
                      style: GoogleFonts.fredoka(
                        fontSize: 38,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 4.0,
                        color: AppColors.donkeyBlueDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.access_time_rounded, size: 14, color: AppColors.donkeyBlueDark),
                        const SizedBox(width: 4),
                        Text(
                          "Expires in $_formattedTime",
                          style: GoogleFonts.quicksand(
                            fontSize: 13,
                            color: AppColors.donkeyBlueDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
              const SizedBox(height: 20),

              // QR Code Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r24),
                  border: Border.all(color: AppColors.borderSoft, width: 1.3),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A4A3728),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: QrImageView(
                  data: "donkey://pair?code=$_pairingCode",
                  version: QrVersions.auto,
                  size: 160.0,
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Color(0xFF3E2723),
                  ),
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Color(0xFF3E2723),
                  ),
                ),
              ).animate().fadeIn(duration: 500.ms, delay: 250.ms),
              const SizedBox(height: 28),

              // Share Code Button
              DonkeyButton(
                text: "Share Code",
                height: 54,
                fontSize: 16,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Pairing code $_pairingCode copied! Share with your friend. 🌸")),
                  );
                },
              ).animate().fadeIn(duration: 400.ms, delay: 350.ms).slideY(begin: 0.2, end: 0),
              const SizedBox(height: 14),

              // Generate New Code Button
              GestureDetector(
                onTap: _regenerateCode,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "Generate New Code",
                    style: GoogleFonts.quicksand(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warmBrownLight,
                    ),
                  ),
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 450.ms),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
