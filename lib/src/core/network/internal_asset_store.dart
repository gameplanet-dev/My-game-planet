import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'internal_assets_client.dart';

class InternalAssetStore {
  static const _installedVersionKey = 'gameplanet.internal_assets.version';
  static const _directoryName = 'internal-assets';

  Future<String?> installedVersion() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_installedVersionKey);
  }

  Future<bool> needsUpdate(InternalAssetManifest manifest) async {
    if (manifest.files.isEmpty) return false;
    return await installedVersion() != manifest.version;
  }

  Future<String?> resolveLocalPath(String assetPath) async {
    final file = await _fileFor(assetPath);
    return await file.exists() ? file.path : null;
  }

  Future<bool> install(
    InternalAssetManifest manifest, {
    void Function(int completed, int total)? onProgress,
  }) async {
    final directory = await _assetDirectory();
    final installedFiles = <File>[];
    var completed = 0;
    try {
      for (final asset in manifest.files) {
        final target = await _fileFor(asset.path, directory: directory);
        final temporary = File('${target.path}.download');
        try {
          final client = http.Client();
          late final int statusCode;
          late final List<int> bytes;
          try {
            final response = await client
                .get(Uri.parse(asset.url))
                .timeout(const Duration(minutes: 2));
            statusCode = response.statusCode;
            bytes = response.bodyBytes;
          } finally {
            client.close();
          }
          if (statusCode < 200 || statusCode >= 300) throw StateError('bad_status');
          if (bytes.length != asset.size ||
              sha256.convert(bytes).toString() != asset.sha256) {
            throw StateError('mismatch');
          }
          await temporary.writeAsBytes(bytes, flush: true);
          await target.parent.create(recursive: true);
          if (await target.exists()) await target.delete();
          await temporary.rename(target.path);
          installedFiles.add(target);
          completed++;
          onProgress?.call(completed, manifest.files.length);
        } catch (_) {
          // فشل تثبيت ملف واحد: احذف كل ما تم تثبيته سابقاً لتجنب تسريب نصف تثبيت
          for (final f in installedFiles) {
            try {
              if (await f.exists()) await f.delete();
            } catch (_) {}
          }
          return false;
        } finally {
          if (await temporary.exists()) await temporary.delete();
        }
      }
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_installedVersionKey, manifest.version);
      return true;
    } catch (_) {
      // تراجع شامل في حال أي خطأ غير متوقع: احذف الملفات المثبتة جزئياً
      for (final f in installedFiles) {
        try {
          if (await f.exists()) await f.delete();
        } catch (_) {}
      }
      return false;
    }
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_installedVersionKey);
    final directory = await _assetDirectory();
    if (await directory.exists()) await directory.delete(recursive: true);
  }

  Future<Directory> _assetDirectory() async {
    final root = await getApplicationSupportDirectory();
    final directory = Directory('${root.path}/$_directoryName');
    await directory.create(recursive: true);
    return directory;
  }

  Future<File> _fileFor(String assetPath, {Directory? directory}) async {
    final root = directory ?? await _assetDirectory();
    // base64Url بلا حشو "=" لتجنب مشاكل أسماء الملفات
    final safeName = base64Url.encode(utf8.encode(assetPath)).replaceAll('=', '');
    return File('${root.path}/$safeName.asset');
  }
}
