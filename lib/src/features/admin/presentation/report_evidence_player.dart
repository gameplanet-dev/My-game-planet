import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/device/device_id_service.dart';
import '../../../core/l10n/app_strings.dart';
import '../../auth/data/firebase_auth_service.dart';

/// مشغّل مقطع دليل بلاغ — **للمشرف في شاشة إدارة التذكرة**.
///
/// **ولماذا لا نعيد استعمال `VoiceMessageCard`:** تلك البطاقة تبني على
/// `VoiceStorageService.getOrDownloadVoice` الذي يُنزّل بـ`http.get` **بلا
/// رأس مصادقة**، ثم `player.setUrl` الذي لا يضيف رأساً أيضاً. ومقطع الدليل
/// **محميّ**: مسار القراءة يردّ 403 لمن ليس مشرفاً. فالبطاقة العادية كانت
/// ستعطي المشرف «انتهت مدة هذه الرسالة الصوتية» — وهي كذبة: المقطع موجود،
/// والمشكلة أننا لم نُرسل الرمز. ولذلك نُنزّل هنا بـ`Authorization` صريح ثم
/// نُشغّل من الملف المحلي.
///
/// **ولا نستعمل `just_audio` مع رؤوس HTTP:** `AudioPlayer.setUrl` في هذه
/// النسخة يقبل `headers` لكن دعمها يختلف بين المنصات (ويعتمد على المُحرّك
/// الأصلي)، فمسار «نزّل ثم شغّل من ملف» يعمل في كل الحالات. والأهم أن الكائن
/// المحميّ ليس موضعاً لتجربة ميزة محرّك قد تفشل بصمت.
class ReportEvidencePlayer extends ConsumerStatefulWidget {
  const ReportEvidencePlayer({
    super.key,
    required this.evidenceId,
    this.durationMs,
    this.label,
  });

  /// معرّف الدليل في المخزن.
  final String evidenceId;

  /// المدّة المحفوظة مع التذكرة — تُعرض قبل التشغيل فلا ينتظر المشرف صمتاً.
  final int? durationMs;

  /// وصف يظهر بجانب الزر (الجهة والوقت مثلاً).
  final String? label;

  @override
  ConsumerState<ReportEvidencePlayer> createState() =>
      _ReportEvidencePlayerState();
}

class _ReportEvidencePlayerState
    extends ConsumerState<ReportEvidencePlayer> {
  AudioPlayer? _player;
  File? _file;
  bool _isLoading = false;
  bool _isPlaying = false;
  bool _failed = false;

  static const String _base =
      'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/report-evidence';

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  /// يُنزّل المقطع مرة واحدة بحامل الرمز وبصمة الجهاز ويحفظه في مجلد مؤقت خاص بالمشرف.
  ///
  /// **ولماذا مجلد مؤقت لا مجلد الرسائل الدائم:** هذا ملف **اطّلاع إداري** لا
  /// رسالة المستخدم. وحفظه في `voice_messages/` يجعله يظهر في عدّ الرسائل
  /// المحلية وفي `deleteAllLocalVoices`، ويخلط بيانات طرفين مختلفين في مجلد
  /// واحد. فمجلد منفصل يُمسح مع التطبيق ولا يتشابك مع رسائل المشرف الخاصة.
  Future<File?> _download() async {
    if (_file != null && _file!.existsSync()) return _file;
    var token = await ref
        .read(firebaseAuthServiceProvider)
        .currentIdToken();
    if (token == null || token.isEmpty) return null;
    final fingerprint = await DeviceIdService().getDeviceFingerprint();
    final headers = <String, String>{
      'Authorization': 'Bearer $token',
      'X-Device-Fingerprint': fingerprint,
    };
    try {
      var response = await http.get(
        Uri.parse('$_base/${widget.evidenceId}.m4a'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 401 || response.statusCode == 403) {
        final freshToken = await ref
            .read(firebaseAuthServiceProvider)
            .currentIdToken(forceRefresh: true);
        if (freshToken != null && freshToken.isNotEmpty) {
          headers['Authorization'] = 'Bearer $freshToken';
          response = await http.get(
            Uri.parse('$_base/${widget.evidenceId}.m4a'),
            headers: headers,
          ).timeout(const Duration(seconds: 30));
        }
      }

      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        return null;
      }
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/evidence_${widget.evidenceId}.m4a');
      await file.writeAsBytes(response.bodyBytes, flush: true);
      _file = file;
      return file;
    } catch (_) {
      return null;
    }
  }

  Future<void> _toggle() async {
    if (_failed) return;

    if (_isPlaying) {
      await _player?.pause();
      return;
    }

    setState(() => _isLoading = true);
    try {
      final file = await _download();
      if (file == null) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _failed = true;
          });
        }
        return;
      }
      var player = _player;
      if (player == null) {
        player = AudioPlayer();
        _player = player;
        player.playerStateStream.listen((state) {
          if (!mounted) return;
          setState(() {
            _isPlaying = state.playing &&
                state.processingState != ProcessingState.completed;
          });
        });
        await player.setFilePath(file.path);
      }
      if (player.processingState == ProcessingState.completed) {
        await player.seek(Duration.zero);
      }
      await player.play();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final duration = widget.durationMs ?? 0;
    final seconds = (duration / 1000).round();

    return Row(
      children: [
        IconButton.filledTonal(
          onPressed: _failed ? null : _toggle,
          icon: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
          tooltip: strings.text('تشغيل الدليل الصوتي'),
          // **الوصف المنطوق يحمل الطرف والوقت والمدّة:** لقارئ الشاشة، زرّ
          // «تشغيل» يكرّر نفسه لكل مقطع بلا تمييز، فيصير المشرف يضغط على
          // أيّهما شاء. فالوسم يقول أيّ مقطع هذا قبل تشغيله.
          isSelected: _isPlaying,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            _failed
                ? strings.text('تعذر تشغيل الدليل الصوتي.')
                : (widget.label == null || widget.label!.isEmpty
                    ? strings.text('مقطع صوتي · {seconds} ثانية', {
                        'seconds': '$seconds',
                      })
                    : widget.label!),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
