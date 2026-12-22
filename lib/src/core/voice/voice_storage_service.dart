import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

typedef VoiceDeviceDownloadHandler =
    Future<String?> Function({
      required String sourcePath,
      required String fileName,
    });

/// خدمة التخزين المحلي للرسائل الصوتية على جهاز المستخدم (على غرار تيليجرام وواتساب).
/// تحفظ المقاطع في مجلد التطبيق المحلي؛ وعند مسح بيانات التطبيق من الهاتف،
/// يتم مسح هذا المجلد تلقائياً وتنعدم الرسائل الصوتية من الجهاز تماماً.
class VoiceStorageService {
  static const MethodChannel _downloadChannel = MethodChannel(
    'gameplanet/voice_download',
  );

  @visibleForTesting
  static VoiceDeviceDownloadHandler? debugDownloadToDeviceHandler;

  @visibleForTesting
  static Directory? debugVoiceDirectoryOverride;

  static Directory? _cachedVoiceDir;

  static Future<Directory> getVoiceDirectory() async {
    final override = debugVoiceDirectoryOverride;
    if (override != null) {
      if (!override.existsSync()) {
        override.createSync(recursive: true);
      }
      return override;
    }
    if (_cachedVoiceDir != null && _cachedVoiceDir!.existsSync()) {
      return _cachedVoiceDir!;
    }
    final appDocDir = await getApplicationDocumentsDirectory();
    final voiceDir = Directory('${appDocDir.path}/voice_messages');
    if (!voiceDir.existsSync()) {
      voiceDir.createSync(recursive: true);
    }
    _cachedVoiceDir = voiceDir;
    return voiceDir;
  }

  static Future<File> getLocalFile(String messageId) async {
    final dir = await getVoiceDirectory();
    return File('${dir.path}/$messageId.m4a');
  }

  static Future<bool> hasLocalFile(String messageId) async {
    try {
      final file = await getLocalFile(messageId);
      return file.existsSync() && file.lengthSync() > 0;
    } catch (_) {
      return false;
    }
  }

  static Future<File?> saveLocalVoiceBytes(String messageId, List<int> bytes) async {
    try {
      final file = await getLocalFile(messageId);
      file.writeAsBytesSync(bytes, flush: true);
      return file;
    } catch (_) {
      return null;
    }
  }

  /// يتحقق مما إذا كان الملف موجوداً محلياً، وإذا لم يكن ينزله مرة واحدة فقط ويحفظه في الجهاز
  static Future<String?> getOrDownloadVoice({
    required String messageId,
    required String? audioUrl,
  }) async {
    final file = await getLocalFile(messageId);
    if (file.existsSync() && file.lengthSync() > 0) {
      return file.path;
    }
    if (audioUrl == null || audioUrl.isEmpty) return null;
    try {
      final response = await http
          .get(Uri.parse(audioUrl))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
        file.writeAsBytesSync(response.bodyBytes, flush: true);
        return file.path;
      }
    } catch (_) {}
    return null;
  }

  static Future<void> deleteLocalVoice(String messageId) async {
    try {
      final file = await getLocalFile(messageId);
      if (file.existsSync()) {
        file.deleteSync();
      }
    } catch (_) {}
  }

  /// ينزّل رسالة صوتية ويحفظ نسخة منها في مجلد التنزيلات الظاهر على هاتف المستخدم.
  /// يُعيد مسار/اسم الوجهة عند النجاح، أو `null` إذا تعذّر جلب الصوت (مثلاً انتهت مدّته).
  static Future<String?> downloadVoiceToDevice({
    required String messageId,
    required String? audioUrl,
    DateTime? sentAt,
  }) async {
    final localPath = await getOrDownloadVoice(
      messageId: messageId,
      audioUrl: audioUrl,
    );
    if (localPath == null) return null;

    final stamp = (sentAt ?? DateTime.now().toUtc())
        .toIso8601String()
        .replaceAll(RegExp(r'[^0-9T]'), '')
        .replaceAll('T', '_');
    final safeId = messageId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final shortId = safeId.length > 8 ? safeId.substring(0, 8) : safeId;
    final fileName = 'GamePlanet_voice_${stamp}_$shortId.m4a';

    final handler = debugDownloadToDeviceHandler;
    if (handler != null) {
      return handler(sourcePath: localPath, fileName: fileName);
    }

    if (Platform.isAndroid) {
      try {
        final saved = await _downloadChannel.invokeMethod<String>(
          'saveVoiceToDownloads',
          <String, Object?>{
            'sourcePath': localPath,
            'fileName': fileName,
          },
        );
        return saved;
      } catch (_) {
        return null;
      }
    }

    final downloadsDir = await getDownloadsDirectory();
    if (downloadsDir == null) return null;
    final appDownloads = Directory('${downloadsDir.path}/GamePlanet');
    if (!await appDownloads.exists()) {
      await appDownloads.create(recursive: true);
    }
    final destFile = File('${appDownloads.path}/$fileName');
    await File(localPath).copy(destFile.path);
    return destFile.path;
  }

  static Future<void> deleteAllLocalVoices() async {
    try {
      final dir = await getVoiceDirectory();
      if (await dir.exists()) {
        await dir.delete(recursive: true);
        _cachedVoiceDir = null;
      }
    } catch (_) {}
  }
}
