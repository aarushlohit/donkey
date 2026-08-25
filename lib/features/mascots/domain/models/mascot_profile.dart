import 'package:flutter/material.dart';
import 'package:donkey/features/mascots/domain/models/mascot_asset.dart';

class MascotProfile {
  final String id;
  final String displayName;
  final String emoji;
  final String subtitle;
  final String personality;
  final Color primaryColor;
  final Color lightColor;
  final List<MascotAsset> assets;
  final List<String> defaultQuotes;

  const MascotProfile({
    required this.id,
    required this.displayName,
    required this.emoji,
    required this.subtitle,
    required this.personality,
    required this.primaryColor,
    required this.lightColor,
    required this.assets,
    this.defaultQuotes = const ["You've got this! 💗"],
  });

  String get name => displayName;
  String get description => personality;
  String get tagline => subtitle;
  String get personalityDescription => personality;
  Color get secondaryColor => primaryColor;
  Color get backgroundColor => lightColor;

  MascotAsset get idleAsset => assets.firstWhere(
        (a) => a.category == "idle" || a.state == "idle",
        orElse: () => assets.first,
      );

  String get avatarAssetPath => "assets/mascots/Avatars/$id.png";

  String assetForState(String state) {
    final s = state.toLowerCase();
    for (final a in assets) {
      if (a.category.toLowerCase() == s || a.state.toLowerCase() == s || a.id.toLowerCase().contains(s)) {
        return a.assetPath;
      }
    }
    return assets.isNotEmpty ? assets.first.assetPath : avatarAssetPath;
  }

  String getAssetByCategory(String cat) {
    return assetForState(cat);
  }
}
