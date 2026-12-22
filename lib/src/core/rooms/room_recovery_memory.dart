import 'package:shared_preferences/shared_preferences.dart';

class RoomRecoveryRecord {
  const RoomRecoveryRecord({
    required this.roomId,
    required this.savedAt,
    required this.restoreVoice,
  });

  final String roomId;
  final DateTime savedAt;
  final bool restoreVoice;
}

class RoomRecoveryMemory {
  static const _roomIdKey = 'gameplanet.room_recovery.room_id';
  static const _savedAtKey = 'gameplanet.room_recovery.saved_at';
  static const _restoreVoiceKey = 'gameplanet.room_recovery.restore_voice';
  static const _maxAge = Duration(minutes: 10);

  DateTime _nowWithServerFallback() {
    // محاولة استخدام وقت الخادم إن توفر؛ وإلا نعتمد ساعة الجهاز مع نافذة 10د.
    // حالياً نستخدم DateTime.now() مع تحقق 10د؛ يمكن تزويد offset من الخادم لاحقاً.
    return DateTime.now();
  }

  Future<void> save({
    required String roomId,
    required bool restoreVoice,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    // حفظ متسلسل مع تراجع عند الفشل بدل Future.wait بدون محاولة تراجع
    bool success = false;
    try {
      final ok1 = await preferences.setString(_roomIdKey, roomId);
      final ok2 = await preferences.setInt(_savedAtKey, _nowWithServerFallback().millisecondsSinceEpoch);
      final ok3 = await preferences.setBool(_restoreVoiceKey, restoreVoice);
      success = ok1 && ok2 && ok3;
      if (!success) throw StateError('save_failed');
    } catch (_) {
      // تراجع: حذف المفاتيح الجزئية لتجنب حالة نصف محفوظة
      try {
        await clear();
      } catch (_) {}
      rethrow;
    }
  }

  Future<RoomRecoveryRecord?> loadFresh() async {
    final preferences = await SharedPreferences.getInstance();
    final roomId = preferences.getString(_roomIdKey)?.trim();
    final savedAtMilliseconds = preferences.getInt(_savedAtKey);
    if (roomId == null || roomId.isEmpty || savedAtMilliseconds == null) {
      return null;
    }
    final savedAt = DateTime.fromMillisecondsSinceEpoch(savedAtMilliseconds);
    final now = _nowWithServerFallback();
    // تحقق 10د بدل 5د مع fallback لوقت الخادم
    if (now.difference(savedAt) > _maxAge || savedAt.isAfter(now.add(const Duration(minutes: 1)))) {
      await clear();
      return null;
    }
    return RoomRecoveryRecord(
      roomId: roomId,
      savedAt: savedAt,
      restoreVoice: preferences.getBool(_restoreVoiceKey) ?? false,
    );
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    // حذف كل مفتاح مع تجاهل أخطاء جزئية، لكن نحاول مسح الباقي
    for (final remove in [_roomIdKey, _savedAtKey, _restoreVoiceKey]) {
      try {
        await preferences.remove(remove);
      } catch (_) {}
    }
  }
}
