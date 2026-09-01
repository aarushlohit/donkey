import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';

class SafetyHistoryScreen extends StatelessWidget {
  const SafetyHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authRepo = context.watch<AuthRepository>();
    final userId = authRepo.currentUser?.id;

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
          "Safety History 📋",
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.warmBrown,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: userId == null || userId.isEmpty || userId == "demo_user"
            ? _buildEmptyView()
            : StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("users")
                    .doc(userId)
                    .collection("safety_history")
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.donkeyBlue),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return _buildEmptyView();
                  }

                  final sortedDocs = docs.toList()
                    ..sort((a, b) {
                      final aData = a.data() as Map<String, dynamic>;
                      final bData = b.data() as Map<String, dynamic>;
                      final aTime = DateTime.tryParse(aData['timestamp'] ?? '') ?? DateTime.now();
                      final bTime = DateTime.tryParse(bData['timestamp'] ?? '') ?? DateTime.now();
                      return bTime.compareTo(aTime);
                    });

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    itemCount: sortedDocs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final data = sortedDocs[index].data() as Map<String, dynamic>;
                      final type = data['type'] as String? ?? 'EVENT';
                      final title = data['title'] as String? ?? 'Safety Event';
                      final timeStr = data['timestamp'] as String?;
                      final timestamp = timeStr != null ? DateTime.tryParse(timeStr) : null;
                      final isSos = type.contains('SOS');

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSos ? const Color(0xFFFFEBEE) : Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.r20),
                          border: Border.all(
                            color: isSos ? const Color(0xFFEF9A9A) : AppColors.borderSoft,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isSos ? "🚨" : (type.contains("LOCATION") ? "📍" : "🛡️"),
                              style: const TextStyle(fontSize: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: GoogleFonts.fredoka(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: isSos ? const Color(0xFFC62828) : AppColors.warmBrown,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    timestamp != null
                                        ? DateFormat("MMM d, y · h:mm a").format(timestamp)
                                        : "Just now",
                                    style: GoogleFonts.quicksand(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isSos ? const Color(0xFFB71C1C) : AppColors.warmBrownLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("🛡️", style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              "No safety events recorded",
              style: GoogleFonts.fredoka(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.warmBrown),
            ),
            const SizedBox(height: 6),
            Text(
              "Your safety check-ins, location sessions, and SOS logs will appear privately here.",
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(fontSize: 13, color: AppColors.warmBrownLight, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
