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
import 'package:donkey/features/pairing/domain/models/remote_permissions.dart';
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

  void _showEnterCodeDialog() {
    final codeCtrl = TextEditingController();
    bool isSubmitting = false;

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
                "Type the 6-digit code or paste the pairing code from your friend's screen.",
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
              onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
              child: Text("Cancel", style: GoogleFonts.quicksand(color: AppColors.warmBrownLight, fontWeight: FontWeight.w700)),
            ),
            DonkeyButton(
              text: isSubmitting ? "Connecting..." : "Connect 💙",
              isLoading: isSubmitting,
              isFullWidth: false,
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      final text = codeCtrl.text.trim().replaceAll('-', '').replaceAll(' ', '');
                      if (text.isEmpty) return;

                      setDialogState(() => isSubmitting = true);
                      final repo = context.read<PairingRepository>();
                      final rootNav = Navigator.of(context);
                      final dialogNav = Navigator.of(ctx);
                      final messenger = ScaffoldMessenger.of(context);

                      final success = await repo.acceptPairingSession(
                        tokenOrSessionId: text,
                        permissions: const RemotePermissions(
                          canCreateRemoteTasks: true,
                          canSendReminders: true,
                          canScheduleReminders: true,
                          canSendCustomMessages: true,
                          canSeeCompletionStatus: true,
                        ),
                      );

                      dialogNav.pop();
                      if (mounted) {
                        if (success) {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text("Connected successfully to Donkey Circle! 🎉🌸"),
                              backgroundColor: Color(0xFF2E7D32),
                            ),
                          );
                          rootNav.pop();
                        } else {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text("Invalid or expired code. Please verify and try again."),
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
                          String code = rawValue;
                          if (code.contains("code=")) {
                            code = code.split("code=").last.split("&").first;
                          }

                          final repo = context.read<PairingRepository>();
                          final rootNav = Navigator.of(context);
                          final sheetNav = Navigator.of(sheetContext);
                          final messenger = ScaffoldMessenger.of(context);

                          final success = await repo.acceptPairingSession(
                            tokenOrSessionId: code,
                            permissions: const RemotePermissions(
                              canCreateRemoteTasks: true,
                              canSendReminders: true,
                              canScheduleReminders: true,
                              canSendCustomMessages: true,
                              canSeeCompletionStatus: true,
                            ),
                          );

                          sheetNav.pop();
                          if (mounted) {
                            if (success) {
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text("Connected successfully via QR Code! 🎉🌸"),
                                  backgroundColor: Color(0xFF2E7D32),
                                ),
                              );
                              rootNav.pop();
                            } else {
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text("QR Code is invalid or has expired."),
                                  backgroundColor: Color(0xFFC62828),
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
        ? "donkey://pair?code=${_session!.token}&sessionId=${_session!.sessionId}"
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
                      "Share this code or let your friend scan the QR code to connect.",
                      style: GoogleFonts.quicksand(
                        fontSize: 14,
                        color: AppColors.warmBrownLight,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(duration: 400.ms, delay: 150.ms),
                    const SizedBox(height: 24),

                    // Code Display Card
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
                            code,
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
                        data: qrData,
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
                    const SizedBox(height: 24),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: DonkeyButton(
                            text: "📷 Scan QR Code",
                            height: 52,
                            fontSize: 15,
                            onPressed: _openQrScanner,
                          ),
                        ),
                      ],
                    ).animate().fadeIn(duration: 400.ms, delay: 350.ms).slideY(begin: 0.2, end: 0),
                    const SizedBox(height: 12),

                    GestureDetector(
                      onTap: _initSession,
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
