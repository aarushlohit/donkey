import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/shared/widgets/donkey_top_bar.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';
import 'package:donkey/features/pairing/presentation/widgets/revoke_access_dialog.dart';

class CirclePermissionsScreen extends StatefulWidget {
  final String userName;

  const CirclePermissionsScreen({super.key, required this.userName});

  @override
  State<CirclePermissionsScreen> createState() => _CirclePermissionsScreenState();
}

class _CirclePermissionsScreenState extends State<CirclePermissionsScreen> {
  bool _canSendReminders = true;
  bool _canScheduleReminders = true;
  bool _canSendCustomMessages = true;
  bool _canSeeCompletionStatus = false;
  bool _canSeeReminderHistory = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: DonkeyTopBar(
        title: "Permissions",
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.warmBrown),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header note
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(AppRadius.r20),
                  border: Border.all(color: AppColors.borderSoft, width: 1.2),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined, color: AppColors.donkeyBlue, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${widget.userName}'s Access",
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.textDark),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            "Choose what your friend is allowed to do.",
                            style: TextStyle(fontSize: 12, color: AppColors.warmBrownLight),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              _PermissionSwitchTile(
                title: "Send reminders",
                subtitle: "Allow ${widget.userName} to send you reminders",
                value: _canSendReminders,
                onChanged: (v) => setState(() => _canSendReminders = v),
              ),
              _PermissionSwitchTile(
                title: "Schedule reminders",
                subtitle: "Allow ${widget.userName} to schedule reminders",
                value: _canScheduleReminders,
                onChanged: (v) => setState(() => _canScheduleReminders = v),
              ),
              _PermissionSwitchTile(
                title: "Send custom messages",
                subtitle: "Allow ${widget.userName} to send custom messages",
                value: _canSendCustomMessages,
                onChanged: (v) => setState(() => _canSendCustomMessages = v),
              ),
              _PermissionSwitchTile(
                title: "See completion status",
                subtitle: "Allow ${widget.userName} to see when you complete",
                value: _canSeeCompletionStatus,
                onChanged: (v) => setState(() => _canSeeCompletionStatus = v),
              ),
              _PermissionSwitchTile(
                title: "See reminder history",
                subtitle: "Allow ${widget.userName} to see your reminder history",
                value: _canSeeReminderHistory,
                onChanged: (v) => setState(() => _canSeeReminderHistory = v),
              ),
              const SizedBox(height: 24),

              DonkeyButton.danger(
                text: "Remove from Circle",
                height: 50,
                onPressed: () async {
                  final result = await showDialog<bool>(
                    context: context,
                    builder: (_) => RevokeAccessDialog(userName: widget.userName),
                  );
                  if (result == true && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionSwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PermissionSwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(AppRadius.r20),
        border: Border.all(color: AppColors.borderSoft, width: 1.2),
        boxShadow: AppShadows.soft,
      ),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textDark),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppColors.warmBrownLight),
        ),
        value: value,
        onChanged: onChanged,
        activeTrackColor: AppColors.donkeyBlueLight,
        activeThumbColor: AppColors.donkeyBlue,
      ),
    );
  }
}

