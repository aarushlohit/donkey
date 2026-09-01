import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/safety/services/safety_location_service.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class LiveSafetyMapScreen extends StatelessWidget {
  final String partnerUserId;
  final String partnerName;

  const LiveSafetyMapScreen({
    super.key,
    required this.partnerUserId,
    required this.partnerName,
  });

  @override
  Widget build(BuildContext context) {
    final mascot = MascotRegistry.getById('donkey');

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
        title: Text(
          "$partnerName's Live Safety Radar 🛡️",
          style: GoogleFonts.fredoka(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.warmBrown,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection("users")
              .doc(partnerUserId)
              .collection("liveLocation")
              .doc("current")
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator(color: AppColors.donkeyBlue));
            }

            final data = snapshot.data!.data() as Map<String, dynamic>?;
            final isLive = data?['isLive'] == true;
            final lat = (data?['latitude'] as num?)?.toDouble();
            final lng = (data?['longitude'] as num?)?.toDouble();
            final accuracy = (data?['accuracy'] as num?)?.toDouble();
            final speed = (data?['speed'] as num?)?.toDouble() ?? 0.0;
            final updatedAt = (data?['updatedAt'] as Timestamp?)?.toDate();

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // ── Radar Status Banner ──
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isLive ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(AppRadius.r20),
                      border: Border.all(
                        color: isLive ? const Color(0xFF81C784) : const Color(0xFFFFB74D),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isLive ? const Color(0xFF2E7D32) : const Color(0xFFE65100),
                          ),
                        ).animate(target: isLive ? 1 : 0).scale(duration: 800.ms, curve: Curves.easeInOut),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isLive
                                ? "LIVE BEACON ACTIVE · Real-time GPS Sharing"
                                : "BEACON INACTIVE · Showing last recorded location",
                            style: GoogleFonts.fredoka(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: isLive ? const Color(0xFF1B5E20) : const Color(0xFFBF360C),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Animated Radar Visualizer Card ──
                  Container(
                    width: double.infinity,
                    height: 260,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFE1F5FE),
                          Colors.white,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.r28),
                      border: Border.all(color: const Color(0xFFB3E5FC), width: 1.5),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0A0288D1),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Concentric radar rings
                        for (int i = 1; i <= 3; i++)
                          Container(
                            width: (i * 75).toDouble(),
                            height: (i * 75).toDouble(),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.donkeyBlue.withValues(alpha: 0.15 * (4 - i)),
                                width: 1.2,
                              ),
                            ),
                          ),

                        // Center Mascot Pin
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x20000000),
                                    blurRadius: 10,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: CircleAvatar(
                                radius: 28,
                                backgroundColor: mascot.lightColor,
                                child: Image.asset(mascot.assetForState('idle'), fit: BoxFit.contain),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.donkeyBlueDark,
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                              ),
                              child: Text(
                                "$partnerName 📍",
                                style: GoogleFonts.fredoka(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Coordinates & Accuracy Info Card ──
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.r24),
                      border: Border.all(color: AppColors.borderSoft, width: 1.2),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Text("🌐", style: TextStyle(fontSize: 18)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "GPS Coordinates",
                                    style: GoogleFonts.fredoka(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.warmBrown,
                                    ),
                                  ),
                                  Text(
                                    lat != null && lng != null
                                        ? "${lat.toStringAsFixed(6)}°, ${lng.toStringAsFixed(6)}°"
                                        : "Coordinates unavailable",
                                    style: GoogleFonts.quicksand(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24, color: AppColors.borderSoft),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _statBadge(
                              "Accuracy",
                              accuracy != null ? "±${accuracy.toStringAsFixed(0)}m" : "Good",
                              "🎯",
                            ),
                            _statBadge(
                              "Speed",
                              "${(speed * 3.6).toStringAsFixed(1)} km/h",
                              "⚡",
                            ),
                            _statBadge(
                              "Updated",
                              updatedAt != null ? DateFormat("hh:mm a").format(updatedAt) : "Just now",
                              "🕒",
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Open in Google Maps Button ──
                  DonkeyButton(
                    text: "🗺️ Open in Google Maps Navigation",
                    height: 52,
                    fontSize: 15,
                    onPressed: (lat != null && lng != null)
                        ? () => SafetyLocationService.openInGoogleMaps(lat, lng)
                        : () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("No live location coordinates available right now.")),
                            );
                          },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _statBadge(String title, String value, String icon) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 2),
        Text(
          title,
          style: GoogleFonts.quicksand(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.warmBrownLight,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.fredoka(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }
}
