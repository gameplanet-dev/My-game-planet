import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'device_id_service.dart';

final deviceBanCheckProvider = Provider<DeviceBanCheckService>((ref) {
  return DeviceBanCheckService(
    ref.read(deviceIdServiceProvider),
    FirebaseFirestore.instance,
  );
});

class DeviceBanCheckService {
  DeviceBanCheckService(this._deviceIdService, this._firestore);

  final DeviceIdService _deviceIdService;
  final FirebaseFirestore _firestore;

  Future<bool> isDeviceBanned() async {
    try {
      final fingerprint = await _deviceIdService.getDeviceFingerprint();
      final doc = await _firestore.collection('bannedDevices').doc(fingerprint).get();
      return doc.exists;
    } catch (_) {
      return false; // Fail open if error
    }
  }
}
