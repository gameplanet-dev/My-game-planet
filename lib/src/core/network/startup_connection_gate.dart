import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;

import 'app_status_client.dart';

enum StartupConnectionResult {
  online,
  noNetwork,
  unavailable,
  firebaseUnavailable,
  maintenance,
  updateRequired,
}

class StartupConnectionCheck {
  const StartupConnectionCheck(this.result, {this.availability});

  final StartupConnectionResult result;
  final AppAvailability? availability;
}

/// بوابة بدء متصلة: تتحقق من الإنترنت ومن حالة Worker والإصدار الأدنى،
/// حتى لا يدخل التطبيق إلى بيانات مخزنة مؤقتًا أثناء الصيانة أو بعد إيقاف
/// دعم نسخة قديمة.
class StartupConnectionGate {
  StartupConnectionGate({Connectivity? connectivity, http.Client? client})
    : _connectivity = connectivity ?? Connectivity(),
      _client = client ?? http.Client(),
      _ownsClient = client == null;

  final Connectivity _connectivity;
  final http.Client _client;
  final bool _ownsClient;

  Future<StartupConnectionCheck> verify({
    Duration timeout = const Duration(seconds: 43),
    String? currentVersion,
  }) async {
    final transports = await _connectivity.checkConnectivity();
    // إصلاح منطق contains(none) الخاطئ: الشبكة معدومة فقط إذا كانت النتيجة الوحيدة هي none
    if (transports.length == 1 && transports.first == ConnectivityResult.none) {
      return const StartupConnectionCheck(StartupConnectionResult.noNetwork);
    }
    final availability = await AppStatusClient(client: _client).fetch(
      currentVersion: currentVersion ?? gamePlanetAppVersion(),
      timeout: timeout,
    );
    return switch (availability.status) {
      AppAvailabilityStatus.online => StartupConnectionCheck(
        StartupConnectionResult.online,
        availability: availability,
      ),
      AppAvailabilityStatus.maintenance => StartupConnectionCheck(
        StartupConnectionResult.maintenance,
        availability: availability,
      ),
      AppAvailabilityStatus.updateRequired => StartupConnectionCheck(
        StartupConnectionResult.updateRequired,
        availability: availability,
      ),
      AppAvailabilityStatus.unavailable => const StartupConnectionCheck(
        StartupConnectionResult.unavailable,
      ),
    };
  }

  void dispose() {
    // لا تغلق العميل المشترك إذا تم تمريره من الخارج
    if (_ownsClient) _client.close();
  }
}
