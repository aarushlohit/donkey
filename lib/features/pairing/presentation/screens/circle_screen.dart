import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';
import 'package:donkey/features/pairing/domain/models/pairing_session.dart';
import 'package:donkey/features/pairing/presentation/screens/pairing_screen.dart';
import 'package:donkey/features/pairing/presentation/screens/circle_permissions_screen.dart';
import 'package:donkey/features/controller/presentation/screens/send_remote_reminder_screen.dart';
import 'package:donkey/shared/widgets/donkey_top_bar.dart';
import 'package:donkey/shared/widgets/donkey_avatar.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';
import 'package:donkey/shared/widgets/donkey_badge.dart';

class CircleScreen extends StatelessWidget {
  const CircleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pairingRepo = context.watch<PairingRepository>();
    final connections = pairingRepo.activePairings;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: const DonkeyTopBar(
        title: 'Donkey Circle',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Info Banner ───────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.donkeyBlueLight,
                  borderRadius: BorderRadius.circular(AppRadius.r20),
                  border: Border.all(
                    color: AppColors.donkeyBlue.withValues(alpha: 0.2),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 64,
                      height: 72,
                      child: Image.asset(
                        MascotRegistry.donkey.assetForState('idle'),
                        fit: BoxFit.contain,
                        semanticLabel: 'Donkey mascot illustration',
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'People you trust 💙',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.warmBrown,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Friends in your circle can send gentle reminders and cheer messages directly to your screen.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.warmBrownLight,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Section Header ─────────────────────────────────────────
              const Text(
                'ACTIVE CIRCLE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(height: 10),

              // ── Empty State ─────────────────────────────────────────────
              if (connections.isEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(AppRadius.r20),
                    border: Border.all(
                      color: AppColors.borderSoft,
                      width: 1.2,
                    ),
                    boxShadow: AppShadows.soft,
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: 100,
                        height: 100,
                        child: Image.asset(
                          MascotRegistry.mimi.assetForState('idle'),
                          fit: BoxFit.contain,
                          semanticLabel: 'Mimi cat mascot — looking for friends',
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Your circle is empty!',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.warmBrown,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Share your pairing code with someone\ntrusted to add them to your circle. 🌸',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.warmBrownLight,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // ── Live Connection Cards ─────────────────────────────────
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: connections.length,
                  separatorBuilder: (context2, index2) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final session = connections[index];
                    return _CircleConnectionCard(session: session);
                  },
                ),
              ],
              const SizedBox(height: 24),

              // ── Connect Button ─────────────────────────────────────────
              DonkeyButton.outline(
                text: '+ Connect someone new 🌸',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PairingScreen(),
                    ),
                  );
                },
                height: 52,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Single Connection Card ─────────────────────────────────────────────────

class _CircleConnectionCard extends StatelessWidget {
  final PairingSession session;

  const _CircleConnectionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final isActive = session.isActive;
    // Use a default mascot for pairing sessions that don't track mascot choice
    const mascotId = 'mimi';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(AppRadius.r20),
        border: Border.all(color: AppColors.borderSoft, width: 1.2),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        children: [
          DonkeyAvatar(
            mascotId: mascotId,
            size: 50,
            borderRadius: AppRadius.r16,
          ),
          const SizedBox(width: 12),

          // Name + status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  session.controllerName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                DonkeyBadge(
                  text: isActive ? 'ACTIVE' : session.status,
                  type: isActive
                      ? DonkeyBadgeType.success
                      : DonkeyBadgeType.warning,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Send reminder button (active only)
          if (isActive)
            IconButton(
              icon: const Icon(Icons.send_rounded, color: AppColors.donkeyBlue, size: 20),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SendRemoteReminderScreen(
                      recipientName: session.controllerName,
                    ),
                  ),
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppColors.warmBrownLight, size: 20),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CirclePermissionsScreen(
                    userName: session.controllerName,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
