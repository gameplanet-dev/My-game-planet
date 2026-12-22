import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/voice/voice_storage_service.dart';
import '../../../shared/models/direct_message.dart';

class VoiceMessageCard extends StatefulWidget {
  const VoiceMessageCard({
    super.key,
    required this.message,
    required this.isMine,
    required this.isListened,
    this.onListened,
    this.onReady,
    this.isSelected = false,
    this.isSelectionMode = false,
    this.onLongPress,
    this.onSelectionToggle,
  });

  final DirectMessage message;
  final bool isMine;
  final bool isListened;
  final VoidCallback? onListened;

  /// يُسلّم الأبَ دالّة التشغيل الحقيقية لهذه البطاقة.
  ///
  /// **ولماذا نحتاجها:** البطاقة تُعلن نفسها عقدة دلالية واحدة بفعل واحد
  /// (`excludeSemantics: true` + `onTap`)، فيستحيل على الأب أن يضيف فعل
  /// «اختيار» إلى الصفّ ويبقي «تشغيل» متاحاً. فبدل تكرار مشغّل الصوت في الأب
  /// (نسختان تنحرفان)، تُسلَّم الدالّة الأصلية إليه فيناديها من فعل ثانٍ
  /// (ضغط طويل مثلاً). **وتبقى حالة التشغيل في البطاقة وحدها.**
  final ValueChanged<Future<void> Function()>? onReady;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback? onLongPress;
  final VoidCallback? onSelectionToggle;

  @override
  State<VoiceMessageCard> createState() => _VoiceMessageCardState();
}

class _VoiceMessageCardState extends State<VoiceMessageCard> {
  AudioPlayer? _player;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _isUnavailable = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  StreamSubscription? _posSub;
  StreamSubscription? _stateSub;
  StreamSubscription? _durSub;

  @override
  void initState() {
    super.initState();
    final ms = widget.message.durationMs ?? 0;
    if (ms > 0) {
      _duration = Duration(milliseconds: ms);
    }
    // **التسليم بعد الإطار الأول:** لا نستدعي `onReady` داخل `initState`
    // لأن الأب قد يبني بوّابةً من `setState` في أثناء بناء الابن، وهو ما
    // يرمي «setState during build». فيُسلَّم بعد أن يستقرّ الإطار.
    final ready = widget.onReady;
    if (ready != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ready(_togglePlay);
      });
    }
  }

  Future<void> _initPlayerIfNeeded() async {
    if (_player != null) return;
    final url = widget.message.audioUrl;
    if (url == null || url.isEmpty) {
      if (mounted) setState(() => _isUnavailable = true);
      return;
    }

    final player = AudioPlayer();
    _player = player;

    _posSub = player.positionStream.listen((pos) {
      if (mounted) setState(() => _position = pos);
    });

    _durSub = player.durationStream.listen((dur) {
      if (dur != null && mounted) setState(() => _duration = dur);
    });

    _stateSub = player.playerStateStream.listen((state) {
      if (!mounted) return;
      final playing =
          state.playing && state.processingState != ProcessingState.completed;
      setState(() => _isPlaying = playing);

      if (state.processingState == ProcessingState.completed) {
        player.seek(Duration.zero);
        player.pause();
      }
    });

    if (mounted) setState(() => _isLoading = true);
    try {
      final localPath = await VoiceStorageService.getOrDownloadVoice(
        messageId: widget.message.id,
        audioUrl: url,
      );

      if (localPath != null && File(localPath).existsSync()) {
        await player.setFilePath(localPath);
        if (mounted) setState(() => _isUnavailable = false);
      } else {
        await player.setUrl(url);
      }
    } catch (_) {
      try {
        await player.setUrl(url);
      } catch (_) {
        if (mounted) setState(() => _isUnavailable = true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _togglePlay() async {
    final strings = AppStrings.of(context);
    final url = widget.message.audioUrl;
    if (url == null || url.isEmpty || _isUnavailable) {
      Accessibility.announce(
        context,
        strings.text('انتهت مدة هذه الرسالة الصوتية ولم تعد متوفرة.'),
      );
      return;
    }

    await _initPlayerIfNeeded();
    if (!mounted) return;
    if (_isUnavailable) {
      Accessibility.announce(
        context,
        strings.text('انتهت مدة هذه الرسالة الصوتية ولم تعد متوفرة.'),
      );
      return;
    }
    final player = _player;
    if (player == null) return;

    try {
      if (_isPlaying) {
        await player.pause();
      } else {
        widget.onListened?.call();
        Accessibility.announce(
          context,
          strings.text('جارٍ تشغيل الرسالة الصوتية...'),
        );
        if (player.processingState == ProcessingState.completed) {
          await player.seek(Duration.zero);
        }
        await player.play();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isUnavailable = true);
        Accessibility.announce(
          context,
          strings.text('انتهت مدة هذه الرسالة الصوتية ولم تعد متوفرة.'),
        );
      }
    }
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _stateSub?.cancel();
    _durSub?.cancel();
    _player?.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final totalSeconds = d.inSeconds;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  Widget _buildStatusBadge(
    BuildContext context,
    AppStrings strings,
    ColorScheme colorScheme,
  ) {
    if (widget.isMine) {
      final status = widget.message.status;
      // ألوان دلالية من الثيم بدل `Colors.teal` و`Colors.grey`، لأن الأخضر
      // الرمادي الافتراضي يسقط إلى ‎2.8:1‎ على الخلفية الفاتحة.
      final gp = context.gp;
      final (label, icon, color) = switch (status) {
        MessageDeliveryStatus.listened => (
          strings.text('تم الاستماع إليها'),
          Icons.headphones,
          gp.online,
        ),
        MessageDeliveryStatus.read => (
          strings.text('تمت القراءة'),
          Icons.done_all,
          colorScheme.primary,
        ),
        MessageDeliveryStatus.delivered => (
          strings.text('تم التسليم'),
          Icons.done_all,
          gp.offline,
        ),
        MessageDeliveryStatus.sent => (
          strings.text('تم الإرسال'),
          Icons.check,
          gp.offline,
        ),
      };

      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      );
    } else {
      final listened = widget.isListened || widget.message.isListened;
      if (listened) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.headphones, size: 14, color: context.gp.offline),
            const SizedBox(width: 4),
            Text(
              strings.text('تم الاستماع'),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: context.gp.offline,
                  ),
            ),
          ],
        );
      } else {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.fiber_manual_record,
              size: 10,
              color: colorScheme.primary,
            ),
            const SizedBox(width: 4),
            Text(
              strings.text('غير مشغلة'),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final name = widget.isMine
        ? strings.text('أنت')
        : widget.message.senderDisplayName;

    final effectiveListened = widget.isListened || widget.message.isListened;
    final statusLabel = widget.isMine
        ? switch (widget.message.status) {
            MessageDeliveryStatus.listened => strings.text('تم الاستماع إليها'),
            MessageDeliveryStatus.read => strings.text('تمت القراءة'),
            MessageDeliveryStatus.delivered => strings.text('تم التسليم'),
            MessageDeliveryStatus.sent => strings.text('تم الإرسال'),
          }
        : (effectiveListened
            ? strings.text('تم الاستماع')
            : strings.text('غير مشغلة'));

    final durationStr = _formatDuration(_duration);

    final baseLabel = widget.isMine
        ? strings.text(
            'رسالة صوتية مرسلة، المدة: {duration}، الحالة: {status}',
            {
              'duration': durationStr,
              'status': statusLabel,
            },
          )
        : strings.text(
            'رسالة صوتية من {name}، المدة: {duration}، {status}، اضغط للاستماع',
            {
              'name': name,
              'duration': durationStr,
              'status': statusLabel,
            },
          );
    final semanticLabel = widget.isSelectionMode
        ? '${widget.isSelected ? strings.text('الرسالة محددة') : strings.text('الرسالة غير محددة')}. $baseLabel'
        : baseLabel;

    final maxMs = _duration.inMilliseconds > 0
        ? _duration.inMilliseconds.toDouble()
        : 1.0;
    final currentMs = _position.inMilliseconds.clamp(0, maxMs.toInt()).toDouble();
    final handleTap = widget.isSelectionMode && widget.onSelectionToggle != null
        ? () => widget.onSelectionToggle!()
        : _togglePlay;

    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      selected: widget.isSelectionMode ? widget.isSelected : null,
      onTap: handleTap,
      onLongPress: widget.onLongPress,
      label: semanticLabel,
      child: Card(
        elevation: 0.5,
        color: widget.isSelected
            ? colorScheme.primaryContainer.withAlpha(110)
            : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: widget.isSelected
                ? colorScheme.primary
                : colorScheme.outlineVariant.withAlpha(80),
            width: widget.isSelected ? 1.8 : 1.0,
          ),
        ),
        child: InkWell(
          onTap: handleTap,
          onLongPress: widget.onLongPress,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (widget.isSelectionMode) ...[
                  Icon(
                    widget.isSelected
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: widget.isSelected
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                ],
                IconButton.filledTonal(
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          _isUnavailable
                              ? Icons.cloud_off
                              : _isPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                        ),
                  tooltip: _isPlaying
                      ? strings.text('إيقاف مؤقت للرسالة الصوتية')
                      : strings.text('تشغيل الرسالة الصوتية'),
                  onPressed: handleTap,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                          _buildStatusBadge(context, strings, colorScheme),
                        ],
                      ),
                      const SizedBox(height: 2),
                      IgnorePointer(
                        ignoring: widget.isSelectionMode,
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 3.5,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 5,
                            ),
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 10,
                            ),
                            activeTrackColor: colorScheme.primary,
                            inactiveTrackColor:
                                colorScheme.primary.withAlpha(50),
                            thumbColor: colorScheme.primary,
                          ),
                          child: Slider(
                            value: currentMs,
                            max: maxMs,
                            onChanged: (val) async {
                              if (_player != null &&
                                  _duration.inMilliseconds > 0) {
                                final seekPos =
                                    Duration(milliseconds: val.toInt());
                                await _player?.seek(seekPos);
                              }
                            },
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.mic,
                                size: 14,
                                color: colorScheme.secondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _isPlaying
                                    ? '${_formatDuration(_position)} / $durationStr'
                                    : durationStr,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
