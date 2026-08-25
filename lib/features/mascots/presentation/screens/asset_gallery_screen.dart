import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/mascots/domain/models/mascot_asset.dart';

class AssetGalleryScreen extends StatelessWidget {
  const AssetGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final allMascots = MascotRegistry.allMascots;
    
    // Background colors to test against
    final testColors = [
      Colors.white,
      AppColors.warmCream,
      Colors.lightBlue.shade50,
      Colors.pink.shade50,
    ];

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: AppColors.warmCream,
        elevation: 0,
        title: const Text(
          'Asset Audit Gallery',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.warmBrown,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.warmBrown),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: allMascots.length,
        itemBuilder: (context, mascotIndex) {
          final mascot = allMascots[mascotIndex];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 20,
                      decoration: BoxDecoration(
                        color: mascot.primaryColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${mascot.name} ${mascot.emoji} — ${mascot.assets.length} assets',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: mascot.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              
              // We want a horizontal scrolling list of asset testing grids
              SizedBox(
                height: 260,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: mascot.assets.length,
                  separatorBuilder: (context2, index2) => const SizedBox(width: 10),
                  itemBuilder: (context, assetIndex) {
                    final asset = mascot.assets[assetIndex];
                    return _AssetTestGrid(asset: asset, testColors: testColors);
                  },
                ),
              ),
              const SizedBox(height: 4),
              Divider(color: AppColors.borderSoft, height: 20),
            ],
          );
        },
      ),
    );
  }
}

class _AssetTestGrid extends StatelessWidget {
  final MascotAsset asset;
  final List<Color> testColors;

  const _AssetTestGrid({required this.asset, required this.testColors});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSoft, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              asset.assetPath.split('/').last,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppColors.warmBrown,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              physics: const NeverScrollableScrollPhysics(),
              children: testColors.map((color) {
                return Container(
                  color: color,
                  padding: const EdgeInsets.all(4),
                  child: Image.asset(
                    asset.assetPath,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stack) => const Icon(
                      Icons.broken_image, color: Colors.red
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
