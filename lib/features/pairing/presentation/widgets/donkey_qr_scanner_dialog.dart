import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:provider/provider.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';

class DonkeyQrScannerDialog extends StatefulWidget {
  final Function(String code) onCodeScanned;

  const DonkeyQrScannerDialog({
    super.key,
    required this.onCodeScanned,
  });

  static Future<void> show(BuildContext context, {required Function(String code) onCodeScanned}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DonkeyQrScannerDialog(onCodeScanned: onCodeScanned),
    );
  }

  @override
  State<DonkeyQrScannerDialog> createState() => _DonkeyQrScannerDialogState();
}

class _DonkeyQrScannerDialogState extends State<DonkeyQrScannerDialog>
    with TickerProviderStateMixin {
  late MobileScannerController _scannerController;
  late AnimationController _laserAnimController;
  late AnimationController _pulseAnimController;
  late Animation<double> _laserAnimation;
  late Animation<double> _pulseAnimation;

  bool _isProcessing = false;
  bool _isTorchOn = false;
  int _selectedTab = 0; // 0: Scan QR, 1: My QR Code

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );

    _laserAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _pulseAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _laserAnimation = Tween<double>(begin: 0.05, end: 0.95).animate(
      CurvedAnimation(parent: _laserAnimController, curve: Curves.easeInOut),
    );

    _pulseAnimation = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(parent: _pulseAnimController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    _laserAnimController.dispose();
    _pulseAnimController.dispose();
    super.dispose();
  }

  void _onBarcodeDetected(BarcodeCapture capture) {
    if (_isProcessing) return;

    for (final barcode in capture.barcodes) {
      final rawValue = barcode.rawValue;
      if (rawValue != null && rawValue.isNotEmpty) {
        setState(() => _isProcessing = true);
        Navigator.pop(context);
        widget.onCodeScanned(rawValue);
        break;
      }
    }
  }

  void _showEnterCodeDialog() {
    final codeCtrl = TextEditingController();
    bool isValidating = false;
    String? validationError;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.r24)),
          backgroundColor: AppColors.warmCream,
          title: Text(
            "Enter 6-Digit Code 🌸",
            style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: AppColors.warmBrown),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Type the 6-digit connection code from your friend's Donkey app.",
                style: GoogleFonts.quicksand(fontSize: 13, color: AppColors.warmBrownLight),
              ),
              const SizedBox(height: 14),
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
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.donkeyBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
              ),
              onPressed: isValidating
                  ? null
                  : () async {
                      final text = codeCtrl.text.trim();
                      if (text.isEmpty) return;

                      setDialogState(() {
                        isValidating = true;
                        validationError = null;
                      });

                      Navigator.pop(ctx);
                      Navigator.pop(context);
                      widget.onCodeScanned(text);
                    },
              child: Text(isValidating ? "Checking..." : "Verify Code 💙", style: GoogleFonts.fredoka(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scanBoxSize = size.width * 0.72;

    final pairingRepo = context.watch<PairingRepository>();
    final session = pairingRepo.activeSession;
    final myCode = session?.token ?? "DONKEY";
    final qrData = session != null
        ? "donkey://circle/connect?token=${session.token}&sessionId=${session.sessionId}"
        : "donkey://pair";

    return Container(
      width: double.infinity,
      height: size.height * 0.88,
      decoration: const BoxDecoration(
        color: Color(0xFF141211),
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.r32)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          // Drag indicator handle
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 14),

          // Header Tab Pill Switcher
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedTab = 0),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: _selectedTab == 0 ? AppColors.donkeyBlue : Colors.transparent,
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    "Scan Code",
                                    style: GoogleFonts.fredoka(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedTab = 1),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: _selectedTab == 1 ? AppColors.donkeyBlue : Colors.transparent,
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.qr_code_2_rounded, color: Colors.white, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    "My QR Code",
                                    style: GoogleFonts.fredoka(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.white10,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 22),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── TAB CONTENT ──
          if (_selectedTab == 0) ...[
            // ── CAMERA SCANNER TAB ──
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: SizedBox(
                      width: scanBoxSize,
                      height: scanBoxSize,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.r28),
                        child: Stack(
                          children: [
                            // Live Camera Viewport
                            MobileScanner(
                              controller: _scannerController,
                              onDetect: _onBarcodeDetected,
                            ),

                            // Pulsing Corner Frame Overlay
                            AnimatedBuilder(
                              animation: _pulseAnimation,
                              builder: (context, child) {
                                return CustomPaint(
                                  size: Size(scanBoxSize, scanBoxSize),
                                  painter: _ScannerReticlePainter(pulseFactor: _pulseAnimation.value),
                                );
                              },
                            ),

                            // Animated Vertical Laser Line Sweep
                            AnimatedBuilder(
                              animation: _laserAnimation,
                              builder: (context, child) {
                                return Positioned(
                                  top: scanBoxSize * _laserAnimation.value,
                                  left: 12,
                                  right: 12,
                                  child: Container(
                                    height: 4.0,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Colors.transparent,
                                          Color(0xFF64B5F6),
                                          Color(0xFF00E5FF),
                                          Color(0xFF64B5F6),
                                          Colors.transparent,
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF00E5FF).withValues(alpha: 0.95),
                                          blurRadius: 16,
                                          spreadRadius: 3,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Controls Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Flash Toggle
                  GestureDetector(
                    onTap: () async {
                      await _scannerController.toggleTorch();
                      setState(() => _isTorchOn = !_isTorchOn);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: _isTorchOn ? AppColors.donkeyBlue : Colors.white12,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Row(
                        children: [
                          Icon(_isTorchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded, color: Colors.white, size: 16),
                          const SizedBox(width: 6),
                          Text(_isTorchOn ? "Flash On" : "Flash", style: GoogleFonts.fredoka(fontSize: 12, color: Colors.white)),
                        ],
                      ),
                    ),
                  ),

                  // Camera Flip
                  GestureDetector(
                    onTap: () async {
                      await _scannerController.switchCamera();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.cameraswitch_rounded, color: Colors.white, size: 16),
                          const SizedBox(width: 6),
                          Text("Flip", style: GoogleFonts.fredoka(fontSize: 12, color: Colors.white)),
                        ],
                      ),
                    ),
                  ),

                  // Enter 6-digit code manually
                  GestureDetector(
                    onTap: _showEnterCodeDialog,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.donkeyBlueLight.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: AppColors.donkeyBlue),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.keyboard_rounded, color: AppColors.donkeyBlue, size: 16),
                          const SizedBox(width: 6),
                          Text("Enter Code", style: GoogleFonts.fredoka(fontSize: 12, color: AppColors.donkeyBlue, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            // ── MY QR CODE TAB ──
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.r28),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.donkeyBlue.withValues(alpha: 0.25),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            QrImageView(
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
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.donkeyBlueLight,
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                              ),
                              child: Text(
                                myCode,
                                style: GoogleFonts.fredoka(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 4,
                                  color: AppColors.donkeyBlueDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        "Ask your Donkey Friend to scan this QR code or type your 6-digit code 💙",
                        style: GoogleFonts.quicksand(fontSize: 12.5, color: Colors.white70, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],

          // Mascot Helper Banner at Bottom
          Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppRadius.r20),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              children: [
                Image.asset(
                  'assets/characters/donkey/donkey_happy.png',
                  width: 36,
                  height: 36,
                  errorBuilder: (context, error, stackTrace) => const Text("🐴", style: TextStyle(fontSize: 24)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Connecting enables Live GPS, Voice Notes, Photo Check-In & Emergency SOS with your Donkey Friends 💙",
                    style: GoogleFonts.quicksand(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Glowing Reticle Painter with Pulse Support ──
class _ScannerReticlePainter extends CustomPainter {
  final double pulseFactor;

  _ScannerReticlePainter({this.pulseFactor = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 4.5;
    final cornerLength = 30.0 * pulseFactor;
    final radius = const Radius.circular(16);

    final paint = Paint()
      ..color = const Color(0xFF00E5FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;

    // Top-Left Corner
    final tlPath = Path()
      ..moveTo(0, cornerLength)
      ..lineTo(0, 16)
      ..arcToPoint(const Offset(16, 0), radius: radius)
      ..lineTo(cornerLength, 0);
    canvas.drawPath(tlPath, paint);

    // Top-Right Corner
    final trPath = Path()
      ..moveTo(w - cornerLength, 0)
      ..lineTo(w - 16, 0)
      ..arcToPoint(Offset(w, 16), radius: radius)
      ..lineTo(w, cornerLength);
    canvas.drawPath(trPath, paint);

    // Bottom-Left Corner
    final blPath = Path()
      ..moveTo(0, h - cornerLength)
      ..lineTo(0, h - 16)
      ..arcToPoint(Offset(16, h), radius: radius)
      ..lineTo(cornerLength, h);
    canvas.drawPath(blPath, paint);

    // Bottom-Right Corner
    final brPath = Path()
      ..moveTo(w - cornerLength, h)
      ..lineTo(w - 16, h)
      ..arcToPoint(Offset(w, h - 16), radius: radius)
      ..lineTo(w, h - cornerLength);
    canvas.drawPath(brPath, paint);
  }

  @override
  bool shouldRepaint(covariant _ScannerReticlePainter oldDelegate) {
    return oldDelegate.pulseFactor != pulseFactor;
  }
}
