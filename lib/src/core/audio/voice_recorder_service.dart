import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

final voiceRecorderServiceProvider = Provider<VoiceRecorderService>((ref) {
  final service = VoiceRecorderService();
  ref.onDispose(service.dispose);
  return service;
});

class RecordedVoice {
  const RecordedVoice({required this.durationMs, required this.bytes});

  final int durationMs;

  /// البايتات وحدها هي ما يُرسَل ويُخزَّن. ولا يُعاد المسار: الملف المؤقت
  /// يُحذف قبل العودة (انظر `stop`)، فمسارٌ إلى ملف غير موجود أسوأ من غيابه.
  final List<int> bytes;
}

class VoiceRecorderService {
  VoiceRecorderService() : _recorder = AudioRecorder();

  final AudioRecorder _recorder;
  DateTime? _startTime;

  static const RecordConfig defaultRecordConfig = RecordConfig(
    encoder: AudioEncoder.aacLc,
    bitRate: 64000,
    sampleRate: 48000,
    numChannels: 1,
    autoGain: false,
    echoCancel: false,
    noiseSuppress: true,
    androidConfig: AndroidRecordConfig(
      audioSource: AndroidAudioSource.mic,
    ),
  );

  Future<bool> start() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) return false;

    final tempDir = await getTemporaryDirectory();
    final filePath =
        '${tempDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    _startTime = DateTime.now();

    await _recorder.start(defaultRecordConfig, path: filePath);
    return true;
  }

  Future<RecordedVoice?> stop() async {
    final path = await _recorder.stop();
    final startTime = _startTime;
    _startTime = null;
    if (path == null) return null;
    final file = File(path);
    if (!await file.exists()) return null;
    final bytes = await file.readAsBytes();
    final durationMs = startTime != null
        ? DateTime.now().difference(startTime).inMilliseconds
        : 0;
    // **الحذف هنا لا عند المرسل.** الملف في مجلد مؤقت بنظام التشغيل، ولا
    // يمسحه النظام إلا عند ضغط مساحة — فقد يبقى شهوراً. وكل تسجيل يُضاف إلى
    // سابقه: عشرات الميغابايتات من صوت لم يعد له قارئ. والبايتات صارت في
    // الذاكرة، فلم يبق للملف فائدة. ويُحذف في كل مسار خروج من هذه الدالة،
    // بما فيه التسجيل القصير الذي يُلغى بعدها في الشاشة — وهو أكثر ما يُترك.
    //
    // والفشل صامت: نظام ملفات يرفض الحذف (ملف مقفل، أو صلاحية) لا يجوز أن
    // يُفشل إرسال رسالة صوتية نجح تسجيلها.
    try {
      await file.delete();
    } catch (_) {}
    return RecordedVoice(durationMs: durationMs, bytes: bytes);
  }

  Future<void> cancel() async {
    final path = await _recorder.stop();
    _startTime = null;
    if (path != null) {
      final file = File(path);
      if (await file.exists()) {
        await file.delete().catchError((_) => file);
      }
    }
  }

  void dispose() {
    _recorder.dispose();
  }
}
