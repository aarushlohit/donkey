import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/mascots/domain/models/mascot_profile.dart';

class DonkeyAvatar extends StatelessWidget {
  final MascotProfile? mascot;
  final String? mascotId;
  final double size;
  final String? state;
  final bool useFullArtwork;
  final double borderRadius;
  final Color? customBackground;
  final Color? customBorderColor;

  const DonkeyAvatar({
    super.key,
    this.mascot,
    this.mascotId,
    this.size = 52,
    this.state,
    this.useFullArtwork = false,
    this.borderRadius = AppRadius.r16,
    this.customBackground,
    this.customBorderColor,
  });

  @override
  Widget build(BuildContext context) {
    final m = mascot ?? MascotRegistry.getById(mascotId ?? 'donkey');
    final assetPath = useFullArtwork || state != null
        ? m.assetForState(state ?? 'idle')
        : m.avatarAssetPath;

    final bg = customBackground ?? m.backgroundColor;
    final border = customBorderColor ?? m.primaryColor.withValues(alpha: 0.25);

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        semanticLabel: '${m.name} avatar',
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Text(
              m.emoji,
              style: TextStyle(fontSize: size * 0.5),
            ),
          );
        },
      ),
    );
  }
}
