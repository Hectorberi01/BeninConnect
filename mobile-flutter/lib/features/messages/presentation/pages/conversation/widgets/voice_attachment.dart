import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/messages/presentation/controllers/attachment_url_provider.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/voice_player.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Message vocal : lecture, progression et durée.
class VoiceAttachment extends ConsumerStatefulWidget {
  const VoiceAttachment({super.key, required this.messageId, required this.durationMs, required this.mine});

  final String messageId;
  final int durationMs;
  final bool mine;

  @override
  ConsumerState<VoiceAttachment> createState() => _VoiceAttachmentState();
}

class _VoiceAttachmentState extends ConsumerState<VoiceAttachment> {
  late final _player = VoicePlayer(fallbackDuration: Duration(milliseconds: widget.durationMs));

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    try {
      await _player.toggle(() => ref.read(attachmentUrlProvider(widget.messageId).future));
    } catch (_) {
      AppToast.show('Lecture du message vocal impossible.', kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = widget.mine ? Colors.white : colors.primary;
    return ListenableBuilder(
      listenable: _player,
      builder: (context, _) {
        final playing = _player.isPlaying;
        final shown = playing || _player.position > Duration.zero ? _player.position : _player.duration;
        return SizedBox(
          width: 220,
          child: Row(
            children: [
              Semantics(
                button: true,
                label: playing ? 'Pause' : 'Écouter le message vocal',
                child: GestureDetector(
                  onTap: _toggle,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.mine ? Colors.white.withValues(alpha: 0.22) : colors.primaryLight,
                    ),
                    child: Icon(playing ? Icons.pause : Icons.play_arrow, color: accent),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: _player.progress,
                        minHeight: 4,
                        color: accent,
                        backgroundColor: widget.mine ? Colors.white.withValues(alpha: 0.3) : colors.border,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateFormatter.duration(shown.inMilliseconds),
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 12,
                        color: widget.mine ? const Color(0xFFD1FAE5) : colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
