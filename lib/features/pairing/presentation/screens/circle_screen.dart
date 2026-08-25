import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/pairing/domain/models/circle_connection.dart';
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
    final connections = [
      CircleConnection(
        id: '1',
        name: 'Alex',
        avatarMascotId: 'mimi',
        status: ConnectionStatus.active,
      ),
      CircleConnection(
        id: '2',
        name: 'Riya',
        avatarMascotId: 'bunny',
        status: ConnectionStatus.active,
      ),
      CircleConnection(
        id: '3',
        name: 'Sam',
        avatarMascotId: 'panda',
        status: ConnectionStatus.pending,
      ),
    ];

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
              // Info banner — "People you trust"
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

              // Section header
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

              // Member cards
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: connections.length,
                separatorBuilder: (context2, index2) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = connections[index];
                  final isActive = item.status == ConnectionStatus.active;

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
                          mascotId: item.mascotId,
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
                                item.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              DonkeyBadge(
                                text: isActive ? 'Active' : 'Pending',
                                type: isActive ? DonkeyBadgeType.success : DonkeyBadgeType.warning,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Actions
                        if (isActive)
                          IconButton(
                            icon: const Icon(Icons.send_rounded, color: AppColors.donkeyBlue, size: 20),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => SendRemoteReminderScreen(recipientName: item.name),
                                ),
                              );
                            },
                          ),
                        IconButton(
                          icon: const Icon(Icons.settings_outlined, color: AppColors.warmBrownLight, size: 20),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => CirclePermissionsScreen(userName: item.name),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Connect button
              DonkeyButton.outline(
                text: 'Connect someone new 🌸',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PairingScreen()),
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

