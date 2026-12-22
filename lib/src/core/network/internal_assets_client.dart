import 'dart:convert';

import 'package:http/http.dart' as http;

class InternalAssetFile {
  const InternalAssetFile({
    required this.path,
    required this.url,
    required this.sha256,
    required this.size,
  });

  final String path;
  final String url;
  final String sha256;
  final int size;

  factory InternalAssetFile.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('invalid_asset_file');
    }
    final path = value['path'];
    final url = value['url'];
    final sha256 = value['sha256'];
    final size = value['size'];
    if (path is! String ||
        url is! String ||
        sha256 is! String ||
        size is! int) {
      throw const FormatException('invalid_asset_file');
    }
    return InternalAssetFile(
      path: path,
      url: url,
      sha256: sha256.toLowerCase(),
      size: size,
    );
  }
}

class InternalAssetManifest {
  const InternalAssetManifest({required this.version, required this.files});

  final String version;
  final List<InternalAssetFile> files;

  factory InternalAssetManifest.fromJson(Object? value) {
    if (value is! Map<String, dynamic> || value['version'] is! String) {
      throw const FormatException('invalid_assets_manifest');
    }
    final rawFiles = value['files'];
    if (rawFiles is! List) {
      throw const FormatException('invalid_assets_manifest');
    }
    return InternalAssetManifest(
      version: (value['version'] as String).trim(),
      files: rawFiles.map(InternalAssetFile.fromJson).toList(growable: false),
    );
  }
}

class InternalAssetsClient {
  InternalAssetsClient({http.Client? client})
    : _client = client ?? http.Client();

  static const _endpoint = String.fromEnvironment(
    'ASSETS_MANIFEST_ENDPOINT',
    defaultValue: 'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/app/assets-manifest',
  );

  final http.Client _client;

  // حد حجم الاستجابة 10MB لمنع استهلاك الذاكرة
  static const _maxBodyBytes = 10 * 1024 * 1024;

  Future<InternalAssetManifest?> fetch({
    Duration timeout = const Duration(seconds: 15),
  }) async {
    try {
      final response = await _client
          .get(
            Uri.parse(_endpoint),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) return null;
      final contentType = response.headers['content-type']?.toLowerCase() ?? '';
      if (!contentType.contains('application/json')) return null;
      final contentLengthHeader = response.headers['content-length'];
      if (contentLengthHeader != null) {
        final parsedLength = int.tryParse(contentLengthHeader);
        if (parsedLength != null && parsedLength > _maxBodyBytes) return null;
      }
      if (response.bodyBytes.length > _maxBodyBytes) return null;
      return InternalAssetManifest.fromJson(jsonDecode(response.body));
    } on Object {
      return null;
    }
  }

  void dispose() => _client.close();
}
