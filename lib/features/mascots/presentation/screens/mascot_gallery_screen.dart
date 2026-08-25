import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/mascots/domain/models/mascot_profile.dart';
import 'package:donkey/shared/widgets/mascot_avatar.dart';
import 'package:donkey/shared/widgets/rounded_card.dart';
import 'package:donkey/core/constants/app_colors.dart';

class MascotGalleryScreen extends StatefulWidget {
  const MascotGalleryScreen({super.key});

  @override
  State<MascotGalleryScreen> createState() => _MascotGalleryScreenState();
}

class _MascotGalleryScreenState extends State<MascotGalleryScreen> {

  void _showMascotDetails(MascotProfile mascot) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.textMuted.withAlpha(80),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                MascotAvatar(
                  mascotId: mascot.id,
                  size: 70,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${mascot.displayName} ${mascot.emoji}",
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text(
                        mascot.subtitle,
                        style: TextStyle(
                          color: mascot.primaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              mascot.personality,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            Text(
              "Moods & Expressions (${mascot.assets.length})",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: mascot.assets.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (context, idx) {
                  final asset = mascot.assets[idx];
                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: mascot.lightColor.withAlpha(120),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: mascot.primaryColor.withAlpha(80)),
                        ),
                        child: Image.asset(
                          asset.assetPath,
                          width: 50,
                          height: 50,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        asset.category,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                final authRepo = Provider.of<AuthRepository>(context, listen: false);
                authRepo.updateProfile(avatarMascotId: mascot.id);
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("${mascot.displayName} is now your primary companion! 💗")),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: mascot.primaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: Text("Set as Primary Companion ✨"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authRepo = Provider.of<AuthRepository>(context);
    final userMascot = authRepo.currentUser?.avatarMascotId ?? "donkey";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mascot Family 🌸"),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: MascotRegistry.allMascots.length,
        itemBuilder: (context, index) {
          final mascot = MascotRegistry.allMascots[index];
          final isPrimary = mascot.id == userMascot;

          return RoundedCard(
            color: isPrimary ? mascot.lightColor.withAlpha(100) : null,
            borderColor: isPrimary ? mascot.primaryColor : null,
            onTap: () => _showMascotDetails(mascot),
            child: Row(
              children: [
                MascotAvatar(
                  mascotId: mascot.id,
                  size: 64,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            "${mascot.displayName} ${mascot.emoji}",
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          if (isPrimary) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: mascot.primaryColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                "Active",
                                style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        mascot.subtitle,
                        style: TextStyle(
                          color: mascot.primaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        mascot.personality,
                        style: Theme.of(context).textTheme.bodyMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
              ],
            ),
          );
        },
      ),
    );
  }
}
