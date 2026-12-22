import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

enum AppAvailabilityStatus { online, maintenance, updateRequired, unavailable }

class AppAvailability {
  const AppAvailability({
    required this.status,
    this.message,
    this.updateUrl,
    this.minimumSupportedVersion,
    this.latestVersion,
  });

  const AppAvailability.online({
    this.updateUrl,
    this.minimumSupportedVersion,
    this.latestVersion,
  }) : status = AppAvailabilityStatus.online,
       message = null;

  final AppAvailabilityStatus status;
  final String? message;
  final String? updateUrl;
  final String? minimumSupportedVersion;
  final String? latestVersion;

  bool get isUsable => status == AppAvailabilityStatus.online;
}

class AppStatusClient {
  AppStatusClient({http.Client? client}) : _client = client ?? http.Client();

  // endpoint افتراضي: يُستخدم عند عدم تمرير APPLICATION_STATUS_ENDPOINT عبر --dart-define.
  // القيمة الافتراضية تشير إلى Worker الخاص بحالة التطبيق وقد يحتوي على ?key للتحقق.
  static const _endpoint = String.fromEnvironment(
    'APPLICATION_STATUS_ENDPOINT',
    defaultValue:
        'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/app/status',
  );

  final http.Client _client;

  static const _maxBodyBytes = 10 * 1024 * 1024;

  Future<AppAvailability> fetch({
    required String currentVersion,
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final baseUri = Uri.parse(_endpoint);
    final uri = baseUri.replace(
      queryParameters: <String, String>{
        ...baseUri.queryParameters,
        'appVersion': currentVersion,
      },
    );
    try {
      final response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const AppAvailability(status: AppAvailabilityStatus.unavailable);
      }
      final contentType = response.headers['content-type']?.toLowerCase() ?? '';
      if (contentType.isNotEmpty && !contentType.contains('application/json')) {
        return const AppAvailability(status: AppAvailabilityStatus.unavailable);
      }
      final contentLengthHeader = response.headers['content-length'];
      if (contentLengthHeader != null) {
        final parsedLength = int.tryParse(contentLengthHeader);
        if (parsedLength != null && parsedLength > _maxBodyBytes) {
          return const AppAvailability(status: AppAvailabilityStatus.unavailable);
        }
      }
      if (response.bodyBytes.length > _maxBodyBytes) {
        return const AppAvailability(status: AppAvailabilityStatus.unavailable);
      }
      Map<String, dynamic> data = const {};
      if (response.body.trim().isNotEmpty) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) data = decoded;
      }
      final status = data['status'] as String?;
      final parsed = switch (status) {
        'maintenance' => AppAvailability(
          status: AppAvailabilityStatus.maintenance,
          message: data['message'] as String?,
          updateUrl: data['updateUrl'] as String?,
          minimumSupportedVersion: data['minimumSupportedVersion'] as String?,
          latestVersion: data['latestVersion'] as String?,
        ),
        'updateRequired' => AppAvailability(
          status: AppAvailabilityStatus.updateRequired,
          message: data['message'] as String?,
          updateUrl: data['updateUrl'] as String?,
          minimumSupportedVersion: data['minimumSupportedVersion'] as String?,
          latestVersion: data['latestVersion'] as String?,
        ),
        'online' => AppAvailability.online(
          updateUrl: data['updateUrl'] as String?,
          minimumSupportedVersion: data['minimumSupportedVersion'] as String?,
          latestVersion: data['latestVersion'] as String?,
        ),
        _ => null,
      };
      if (parsed != null) return parsed;
      return const AppAvailability(status: AppAvailabilityStatus.unavailable);
    } on TimeoutException {
      return const AppAvailability(status: AppAvailabilityStatus.unavailable);
    } on http.ClientException {
      return const AppAvailability(status: AppAvailabilityStatus.unavailable);
    } on FormatException {
      return const AppAvailability(status: AppAvailabilityStatus.unavailable);
    }
  }

  void dispose() => _client.close();
}

// مصدر الحقيقة الوحيد لنسخة التطبيق كما يراها الخادم.
// يجب أن يبقى مطابقاً لـ version في pubspec.yaml.
// عند رفع النسخة: عدّل pubspec.yaml ثم هذا الثابت، ثم GAMEPLAN_LATEST_VERSION في wrangler.toml.
const String gamePlanetPublishedVersion = '1.0.6';

String gamePlanetAppVersion() =>
    const String.fromEnvironment(
      'APP_VERSION',
      defaultValue: gamePlanetPublishedVersion,
    );
