import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

enum OnlineRoomVisibility { public, private }

/// طريقة الدخول إلى غرفة خاصة. تُعرض للصديق ليُهيّئ نفسه: هذه تُستأذَن
/// (دقّ باب وانتظار)، وتلك تُسأل عن كلمة مرور.
enum OnlineRoomAccessMode { knock, password }

class OnlineRoomSummary {
  const OnlineRoomSummary({
    required this.visibility,
    this.type,
    this.accessMode,
  });

  final OnlineRoomVisibility visibility;
  final String? type;

  /// غائب في الغرف العامة، وفي الاستجابات القديمة من خادم لم يُحدَّث بعد.
  final OnlineRoomAccessMode? accessMode;
}

class DirectoryUser {
  const DirectoryUser({
    required this.id,
    required this.displayName,
    required this.handle,
    required this.presence,
    this.room,
    this.friendRoomId = '',
  });

  final String id;
  final String displayName;
  final String handle;
  final String presence;
  final OnlineRoomSummary? room;
  final String friendRoomId;

  factory DirectoryUser.fromJson(Map<String, dynamic> json) {
    final roomData = json['room'];
    final room = roomData is Map<String, dynamic>
        ? OnlineRoomSummary(
            visibility: roomData['visibility'] == 'private'
                ? OnlineRoomVisibility.private
                : OnlineRoomVisibility.public,
            type: roomData['type'] as String?,
            accessMode: switch (roomData['accessMode']) {
              'password' => OnlineRoomAccessMode.password,
              'knock' => OnlineRoomAccessMode.knock,
              // غياب الحقل ليس خطأً: خادم لم يُحدَّث بعد، أو غرفة عامة.
              // والنموذج يعتبر الغياب «استئذاناً»، فالتوافق مضمون.
              _ => null,
            },
          )
        : null;
    return DirectoryUser(
      id: json['id'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      handle: json['handle'] as String? ?? '',
      presence: json['presence'] as String? ?? 'offline',
      room: room,
      friendRoomId: json['friendRoomId'] as String? ?? '',
    );
  }
}

class UserDirectoryClient {
  UserDirectoryClient({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static const _baseUrl = String.fromEnvironment(
    'USER_DIRECTORY_ENDPOINT',
    defaultValue: 'https://gameplanet-agora-token.oussamma6767.workers.dev',
  );

  void dispose() {
    _client.close();
  }

  Future<List<DirectoryUser>> online({String query = ''}) =>
      _get('/v1/users/online', query);

  Future<List<DirectoryUser>> search(String query) =>
      _get('/v1/users/search', query);

  Future<List<DirectoryUser>> _get(String path, String query) async {
    var token = await FirebaseAuth.instance.currentUser?.getIdToken(false);
    if (token == null || token.isEmpty) throw StateError('unauthenticated');
    final uri = Uri.parse('$_baseUrl$path').replace(
      queryParameters: query.trim().isEmpty ? null : {'q': query.trim()},
    );
    http.Response response = await _client
        .get(uri, headers: {'Authorization': 'Bearer $token'})
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 401) {
      final refreshed = await FirebaseAuth.instance.currentUser?.getIdToken(true);
      if (refreshed != null && refreshed.isNotEmpty && refreshed != token) {
        token = refreshed;
        response = await _client
            .get(uri, headers: {'Authorization': 'Bearer $token'})
            .timeout(const Duration(seconds: 15));
      }
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('directory_unavailable');
    }
    final decoded = jsonDecode(response.body);
    final raw = decoded is Map<String, dynamic> ? decoded['users'] : null;
    return raw is List
        ? raw
              .whereType<Map>()
              .map(
                (item) =>
                    DirectoryUser.fromJson(Map<String, dynamic>.from(item)),
              )
              .where((item) => item.id.isNotEmpty)
              .toList(growable: false)
        : const <DirectoryUser>[];
  }
}

/// فترات الاستطلاع. **لا فترة واحدة.**
///
/// العطل (الجولة 12): كانت الفترة ثابتة 30 ثانية، فقائمة «المستخدمون المتصلون»
/// تتأخّر حتى 30 ثانية عن نقل صديق إلى غرفة — وهي الشكوى نفسها («يجب أن تتغيّر
/// في جزء من الثانية»). والفترة الطويلة كانت مقصودة لتوفير الشبكة، فلا نُلغيها
/// بل نجعلها **متكيّفة**: نستطلع بسرعة عند وجود تغيّر، وببطء عند الاستقرار.
const _fastPollInterval = Duration(seconds: 2);
const _slowPollInterval = Duration(seconds: 5);

final Set<void Function()> _directoryWakeListeners = <void Function()>{};

/// يوقظ دورة استطلاع المتصلين فوراً عند استعادة الشبكة أو العودة للتطبيق
/// أو دخول صديق إلى الغرفة، بدل انتظار المؤقّت حتى 5 ثوانٍ.
void wakeOnlineDirectoryPolling() {
  for (final listener in List<void Function()>.of(_directoryWakeListeners)) {
    listener();
  }
}

/// يحدّد متى نُظهر حالة خطأ بدل الإبقاء على آخر لقطة ناجحة:
/// لا نُسقط القائمة إلى الصفر على تعثّر شبكي أول عابر، لكننا نُعلن الفشل
/// إذا لم تصل أي بيانات بعد أو تكرر الفشل مرتين متتاليتين.
bool shouldEmitDirectoryError({
  required bool hasEmittedData,
  required int consecutiveErrors,
}) => !hasEmittedData || consecutiveErrors >= 2;

/// المصدر السلطوي لحضور التطبيق. لا تعتمد قوائم المتصلين على النسخة المخبأة
/// داخل وثيقة الصداقة لأن الخادم هو من ينهي حالة الاتصال بعد مهلة النبضات.
///
/// **التكيّف:** إن تغيّرت نتيجة الاستطلاع (عضو دخل/خرج، أو انتقل إلى غرفة
/// أخرى) نبقى على الفترة السريعة، لأن التغيّرات غالباً تحدث كسلسلة (لاعب يدخل
/// ثم يتابع أصدقاؤه). وإن استقرّت النتيجة مرّتين متتاليتين (≈6 ثوان) نعود إلى
/// الفترة البطء. النتيجة: زمن التعرّف على الانتقال ≈3 ثوان في السيناريو الحقيقي
/// بدل 30، بلا زيادة استهلاك في الجلسات الساكنة.
final onlineDirectoryProvider = StreamProvider.autoDispose<List<DirectoryUser>>(
  (ref) {
    final client = UserDirectoryClient();
    final controller = StreamController<List<DirectoryUser>>();
    var cancelled = false;
    var wakeRequestedDuringFetch = false;
    Completer<void>? sleepWake;

    void wakeNow() {
      wakeRequestedDuringFetch = true;
      final pending = sleepWake;
      if (pending != null && !pending.isCompleted) {
        pending.complete();
      }
    }

    _directoryWakeListeners.add(wakeNow);
    ref.onDispose(() {
      cancelled = true;
      _directoryWakeListeners.remove(wakeNow);
      wakeNow();
      client.dispose();
      if (!controller.isClosed) {
        unawaited(controller.close());
      }
    });

    unawaited(() async {
      String? previousFingerprint;
      var idleCycles = 0;
      var hasEmittedData = false;
      var consecutiveErrors = 0;
      while (!cancelled && !controller.isClosed) {
        wakeRequestedDuringFetch = false;
        try {
          final users = await client.online();
          if (cancelled || controller.isClosed) break;
          consecutiveErrors = 0;
          hasEmittedData = true;
          controller.add(users);
          final fingerprint = _directoryFingerprint(users);
          if (fingerprint == previousFingerprint) {
            idleCycles++;
          } else {
            idleCycles = 0;
          }
          previousFingerprint = fingerprint;
        } catch (error, stackTrace) {
          if (cancelled || controller.isClosed) break;
          consecutiveErrors++;
          idleCycles = 0;
          // لا نُصدر `[]` أبداً عند فشل الشبكة حتى لا يسقط عداد الأصدقاء إلى 0
          // أو يُعلن خروج جميع الأصدقاء كذباً عند كل فقد اتصال عابر.
          if (shouldEmitDirectoryError(
            hasEmittedData: hasEmittedData,
            consecutiveErrors: consecutiveErrors,
          )) {
            controller.addError(error, stackTrace);
          }
        }
        if (cancelled || controller.isClosed) break;
        if (wakeRequestedDuringFetch) {
          wakeRequestedDuringFetch = false;
          continue;
        }
        // **التكيّف:** استقرار دورتين متتاليتين يعني «لا شيء يحدث» فنُبطئ.
        // أي تغيّر يُعيدنا سريعاً. الفترة البطء موجودة لأن الشاشة قد تبقى مفتوحة
        // ساعات على جهاز لاعب كفيف، والاستطلاع السريع الدائم يستهلك بطاريته.
        final interval = consecutiveErrors == 1 && hasEmittedData
            ? const Duration(seconds: 1)
            : (idleCycles >= 2 ? _slowPollInterval : _fastPollInterval);
        final wake = Completer<void>();
        sleepWake = wake;
        final timer = Timer(interval, () {
          if (!wake.isCompleted) wake.complete();
        });
        await wake.future;
        timer.cancel();
        if (identical(sleepWake, wake)) {
          sleepWake = null;
        }
      }
    }());

    return controller.stream;
  },
);

/// بصمة مُقارَنة للدليل: من متصل، وفي أي غرفة.
///
/// **لماذا لا تُقارَن القائمة كاملة؟** لأن اسم العرض أو الترتيب يتغيّر بلا
/// معنى (إعادة ترتيب أبجدي). البصمة تُقارن **الحقيقة التي تهمّ العارض**:
/// الهوية + الاتصال + الغرفة.
String _directoryFingerprint(List<DirectoryUser> users) {
  final buffer = StringBuffer();
  for (final user in users) {
    buffer
      ..write(user.id)
      ..write('|')
      ..write(user.presence)
      ..write('|')
      ..write(user.friendRoomId)
      ..write('\n');
  }
  return buffer.toString();
}
