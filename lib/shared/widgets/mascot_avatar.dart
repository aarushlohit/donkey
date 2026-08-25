import 'package:flutter/material.dart';
import 'package:donkey/features/mascots/domain/models/mascot_profile.dart';
import 'package:donkey/shared/widgets/donkey_avatar.dart';

class MascotAvatar extends StatelessWidget {
  final MascotProfile? mascot;
  final String? mascotId;
  final double size;
  final String state;
  final String? category;
  final bool showBadge;

  const MascotAvatar({
    super.key,
    this.mascot,
    this.mascotId,
    this.size = 80,
    this.state = "idle",
    this.category,
    this.showBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return DonkeyAvatar(
      mascot: mascot,
      mascotId: mascotId,
      size: size,
      state: category ?? state,
    );
  }
}

