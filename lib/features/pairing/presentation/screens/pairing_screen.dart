import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';
import 'package:donkey/features/pairing/domain/models/pairing_session.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key});

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen> {
  PairingSession? _session;
  bool _isCreatingSession = true;
  int _remainingSeconds = 600; // 10 minutes
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _initSession();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _initSession() async {
    setState(() => _isCreatingSession = true);
    final repo = context.read<PairingRepository>();
    final session = await repo.createPairingSession();
    if (mounted) {
      setState(() {
        _session = session;
        _isCreatingSession = false;
        _remainingSeconds = 600;
      });
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingSeconds > 0) {
        if (mounted) setState(() => _remainingSeconds--);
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

  void _confirmAndConnect(PairingSession targetSession) {
    bool isConnecting = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r24)),
          backgroundColor: AppColors.warmCream,
          title: Text(
            "Connect with ${targetSession.controllerName}? 💙",
            style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: AppColors.warmBrown),
          ),
          content: Text(
            "Joining ${targetSession.controllerName}'s Donkey Circle will allow you to exchange gentle reminders, safety check-ins, and companion cheers.",
            style: GoogleFonts.quicksand(fontSize: 13, color: AppColors.warmBrownLight, fontWeight: FontWeight.w600),
          ),
          actions: [
            TextButton(
              onPressed: isConnecting ? null : () => Navigator.pop(ctx),
              child: Text("Cancel", style: GoogleFonts.quicksand(color: AppColors.warmBrownLight, fontWeight: FontWeight.w700)),
            ),
            DonkeyButton(
              text: isConnecting ? "Connecting..." : "Connect 💙",
              isLoading: isConnecting,
              isFullWidth: false,
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              onPressed: isConnecting
                  ? null
                  : () async {
                      setDialogState(() => isConnecting = true);
                      final repo = context.read<PairingRepository>();
                      final success = await repo.acceptPairingSession(session: targetSession);
                      if (context.mounted) {
                        Navigator.pop(ctx); // Close dialog
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("💙 Connected with ${targetSession.controllerName}! 🎉"),
                              backgroundColor: const Color(0xFF2E7D32),
                            ),
                          );
                          Navigator.of(context).pop(); // Close pairing screen
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Could not connect. The code might have expired."),
                              backgroundColor: Color(0xFFC62828),
                            ),
                          );
                        }
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

  void _showEnterCodeDialog() {
    final codeCtrl = TextEditingController();
    bool isValidating = false;
    String? validationError;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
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
                "Type the 6-digit code or paste pairing token from your friend's screen.",
                style: GoogleFonts.quicksand(fontSize: 13, color: AppColors.warmBrownLight),
              ),
              const SizedBox(height: 16),
              if (validationError != null) ...[
                Text(
                  validationError!,
                  style: GoogleFonts.quicksand(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFFC62828)),
                ),
                const SizedBox(height: 8),
              ],
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.r16),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: TextField(
                  controller: codeCtrl,
                  keyboardType: TextInputType.text,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.fredoka(fontSize: 22, letterSpacing: 3, color: AppColors.donkeyBlue),
                  decoration: const InputDecoration(
                    hintText: "e.g. 849201",
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isValidating ? null : () => Navigator.pop(ctx),
              child: Text("Cancel", style: GoogleFonts.quicksand(color: AppColors.warmBrownLight, fontWeight: FontWeight.w700)),
            ),
            DonkeyButton(
              text: isValidating ? "Checking..." : "Verify Code 💙",
              isLoading: isValidating,
              isFullWidth: false,
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              onPressed: isValidating
                  ? null
                  : () async {
                      final text = codeCtrl.text.trim();
                      if (text.isEmpty) return;

                      setDialogState(() {
                        isValidating = true;
                        validationError = null;
                      });

                      final repo = context.read<PairingRepository>();
                      final check = await repo.validatePairingToken(text);

                      if (check["result"] == PairingValidationResult.valid && check["session"] != null) {
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                        }
                        if (mounted) {
                          _confirmAndConnect(check["session"] as PairingSession);
                        }
                      } else {
                        if (ctx.mounted) {
                          setDialogState(() {
                            isValidating = false;
                            validationError = check["message"] as String? ?? "Invalid code. Please try again.";
                          });
                        }
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

  void _openQrScanner() {
    bool isProcessing = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        height: MediaQuery.of(sheetContext).size.height * 0.75,
        decoration: const BoxDecoration(
          color: AppColors.warmCream,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.r28)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderSoft,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Scan Friend's QR Code 📷",
              style: GoogleFonts.fredoka(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.warmBrown,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Point your camera at the QR code on your friend's screen",
              style: GoogleFonts.quicksand(
                fontSize: 12.5,
                color: AppColors.warmBrownLight,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.r24),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.r24),
                    border: Border.all(color: AppColors.donkeyBlue, width: 2),
                  ),
                  child: MobileScanner(
                    onDetect: (capture) async {
                      if (isProcessing) return;
                      final barcodes = capture.barcodes;
                      for (final barcode in barcodes) {
                        final rawValue = barcode.rawValue;
                        if (rawValue != null && rawValue.isNotEmpty) {
                          isProcessing = true;
                          final repo = context.read<PairingRepository>();
                          final check = await repo.validatePairingToken(rawValue);

                          if (sheetContext.mounted) {
                            Navigator.pop(sheetContext);
                          }

                          if (check["result"] == PairingValidationResult.valid && check["session"] != null) {
                            _confirmAndConnect(check["session"] as PairingSession);
                          } else {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(check["message"] as String? ?? "QR code invalid or expired."),
                                  backgroundColor: const Color(0xFFC62828),
                                ),
                              );
                            }
                          }
                          break;
                        }
                      }
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final code = _session?.token ?? "......";
    final qrData = _session != null
        ? "donkey://circle/connect?token=${_session!.token}&sessionId=${_session!.sessionId}"
        : "donkey://pair";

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
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.donkeyBlueDark),
            tooltip: "Scan QR",
            onPressed: _openQrScanner,
          ),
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
        child: _isCreatingSession
            ? const Center(child: CircularProgressIndicator(color: AppColors.donkeyBlue))
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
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
                      "Your friend scans this QR or enters the 6-digit code to connect instantly 🌸",
                      style: GoogleFonts.quicksand(
                        fontSize: 13,
                        color: AppColors.warmBrownLight,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
                    const SizedBox(height: 20),

                    // QR Card Container
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.r28),
                        border: Border.all(color: AppColors.borderSoft, width: 1.5),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0E4A3728),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.ivorySurface,
                              borderRadius: BorderRadius.circular(AppRadius.r20),
                            ),
                            child: QrImageView(
                              data: qrData,
                              version: QrVersions.auto,
                              size: 190.0,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: Color(0xFF4A3728),
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: Color(0xFF4A3728),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // 6-digit verification code display
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.donkeyBlueLight,
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                              border: Border.all(color: AppColors.donkeyBlue.withValues(alpha: 0.3)),
                            ),
                            child: Text(
                              code,
                              style: GoogleFonts.fredoka(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 4,
                                color: AppColors.donkeyBlueDark,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.timer_outlined, size: 14, color: AppColors.warmBrownLight),
                              const SizedBox(width: 4),
                              Text(
                                "Expires in $_formattedTime",
                                style: GoogleFonts.quicksand(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.warmBrownLight,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ).animate().scale(duration: 400.ms, delay: 150.ms),

                    const SizedBox(height: 24),

                    // Action buttons: Scan Friend's QR / Enter Code
                    DonkeyButton(
                      text: "📷 Scan Friend's QR Code",
                      height: 52,
                      onPressed: _openQrScanner,
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: _showEnterCodeDialog,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.donkeyBlue),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                        minimumSize: const Size.fromHeight(50),
                      ),
                      child: Text(
                        "⌨️ Enter 6-Digit Code Manually",
                        style: GoogleFonts.fredoka(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.donkeyBlueDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
      ),
    );
  }
}
