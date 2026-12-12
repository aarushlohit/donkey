import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/safety/services/voice_care_service.dart';

/// One row of the Circle activity feed. Voice notes get a play button and
/// photo check-ins show a tappable thumbnail.
class CircleActivityTile extends StatelessWidget {
  final Map<String, dynamic> activity;
  const CircleActivityTile({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    final msg = activity['message'] as String? ?? 'Activity updated';
    final audio = activity['audioBase64'] as String?;
    final image = activity['imageBase64'] as String?;
    final id = (activity['id'] as String?) ?? msg;

    Uint8List? imageBytes;
    if (image != null && image.isNotEmpty) {
      try {
        imageBytes = base64Decode(image);
      } catch (_) {}
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.r16),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('✨', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  msg,
                  style: GoogleFonts.quicksand(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
                ),
              ),
              if (audio != null && audio.isNotEmpty)
                Consumer<VoiceCareService>(
                  builder: (context, voice, _) {
                    final playing = voice.isPlaying && voice.currentPlayingId == id;
                    return IconButton(
                      tooltip: playing ? 'Stop' : 'Play voice note',
                      icon: Icon(
                        playing ? Icons.stop_circle_rounded : Icons.play_circle_fill_rounded,
                        color: AppColors.donkeyBlueDark,
                        size: 32,
                      ),
                      onPressed: () => playing ? voice.stopPlayback() : voice.playAudioBase64(id, audio),
                    );
                  },
                ),
            ],
          ),
          if (imageBytes != null) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => showDialog(
                context: context,
                builder: (_) => Dialog(
                  backgroundColor: Colors.black,
                  child: InteractiveViewer(child: Image.memory(imageBytes!)),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.r16),
                child: Image.memory(imageBytes, height: 180, width: double.infinity, fit: BoxFit.cover),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
