import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:donkey/core/services/notification_actions.dart';
import 'package:donkey/core/services/notification_service.dart';
import 'package:donkey/features/auth/data/auth_repository.dart';
import 'package:donkey/features/safety/presentation/screens/live_safety_map_screen.dart';
import 'package:donkey/features/safety/services/photo_checkin_service.dart';

/// Full-screen, high-priority message: urgent alerts, screen popups, photo
/// requests and SOS from someone in the Circle.
class IncomingMessageScreen extends StatefulWidget {
  final Map<String, dynamic> data;
  const IncomingMessageScreen({super.key, required this.data});

  @override
  State<IncomingMessageScreen> createState() => _IncomingMessageScreenState();
}

class _IncomingMessageScreenState extends State<IncomingMessageScreen> {
  bool _busy = false;

  String get _kind => widget.data['kind'] as String? ?? NotificationKind.popup;
  String get _from => widget.data['senderName'] as String? ?? 'Your friend';
  String get _senderId => widget.data['senderId'] as String? ?? '';

  Color get _color {
    switch (_kind) {
      case NotificationKind.sos:
        return const Color(0xFFB71C1C);
      case NotificationKind.urgent:
        return const Color(0xFFE65100);
      case NotificationKind.photoRequest:
        return const Color(0xFF00796B);
      default:
        return const Color(0xFF6A1B9A);
    }
  }

  String get _heading {
    switch (_kind) {
      case NotificationKind.sos:
        return '🚨 SOS from $_from';
      case NotificationKind.urgent:
        return '⚡ Urgent from $_from';
      case NotificationKind.photoRequest:
        return '📷 $_from wants a photo';
      default:
        return widget.data['notifTitle'] as String? ?? '✨ Message from $_from';
    }
  }

  String get _message {
    final body = widget.data['notifBody'] as String?;
    final title = widget.data['title'] as String?;
    return (body != null && body.isNotEmpty) ? body : (title ?? '');
  }

  void _close() {
    final id = widget.data['notifId'] as int?;
    if (id != null) NotificationService().cancelById(id);
    if (mounted) Navigator.of(context).maybePop();
  }

  Future<void> _ack(String action) async {
    setState(() => _busy = true);
    await NotificationActionHandler.handle(
      NotificationActionHandlerPayload.encode(widget.data),
      action,
    );
    _close();
  }

  Future<void> _takePhoto() async {
    setState(() => _busy = true);
    final auth = context.read<AuthRepository>();
    final me = auth.currentUser;
    if (me != null) {
      final ok = await PhotoCheckInService.captureAndSend(
        userId: me.id,
        userName: me.displayName,
        recipientIds: [_senderId],
        requestRefId: widget.data['refId'] as String?,
      );
      if (ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('📷 Photo sent to $_from')),
        );
      }
    }
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final white = GoogleFonts.fredoka(color: Colors.white, fontWeight: FontWeight.w700);
    Widget btn(String label, VoidCallback onTap, {bool solid = true}) => SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: solid ? Colors.white : Colors.transparent,
              foregroundColor: solid ? _color : Colors.white,
              side: const BorderSide(color: Colors.white, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
            ),
            onPressed: _busy ? null : onTap,
            child: Text(label, style: GoogleFonts.fredoka(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        );

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: _color,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_heading, textAlign: TextAlign.center, style: white.copyWith(fontSize: 28)),
                const SizedBox(height: 20),
                Text(
                  _message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.quicksand(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 40),
                if (_kind == NotificationKind.photoRequest) ...[
                  btn('📷 Take photo', _takePhoto),
                  const SizedBox(height: 12),
                  btn('Later ⏳', () => _ack('snooze_10'), solid: false),
                ] else if (_kind == NotificationKind.sos) ...[
                  btn('📍 See live location', () {
                    final nav = Navigator.of(context);
                    _close();
                    nav.push(MaterialPageRoute(
                      builder: (_) => LiveSafetyMapScreen(partnerUserId: _senderId, partnerName: _from),
                    ));
                  }),
                  const SizedBox(height: 12),
                  btn('Dismiss', _close, solid: false),
                ] else ...[
                  btn('Got it ✅', () => _ack('done')),
                  const SizedBox(height: 12),
                  btn('Snooze 10 min ⏳', () => _ack('snooze_10'), solid: false),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
