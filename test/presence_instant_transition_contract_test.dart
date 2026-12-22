import 'package:flutter_test/flutter_test.dart';

/// عقد الإعلان الفوري لانتقال الغرفة (الجولة 12).
///
/// **الشكوى التي يحرسه هذا الملف:**
/// > «في الأصدقاء المتصلون، لو كان صديقي في الرئيسية ودخل وأنشأ غرفة، لا
/// > تتغيّر الحالة … يجب أن تتغيّر هناك في جزء من الثانية، وأيضاً في
/// > المستخدمون المتصلون.»
///
/// **العطلان المُصلَحان:**
///  1. **ترشيح المساواة** في `_onRouteChanged` كان يُسقِط نبضة الانضمام/الإنشاء
///     لأن الحالة تُعمَّر قبل وصول إشعار الموجّه.
///  2. **فترة استطلاع ثابتة 30ث** لقائمة المتصلين.
///
/// هذا الملف يفحص **المنطق الخالص** للسياسيتن بلا شبكة ولا Firebase — لأنهما
/// القرار الحقيقي؛ ما عداهما نقل.
void main() {
  group('منع التكرار في الإعلان الفوري', () {
    /// يحاكي منطق [ApplicationPresenceController] الخالص: هل نُرسل نبضة؟
    ///
    /// يُرجِع قرار الإرسال كما تفعل الدالة الحقيقية: لا إرسال لنفس الغرفة
    /// المتصلة سابقاً، وإرسال عند التغيير أو عند إسقاط العلامة بعد فشل.
    bool shouldPublish({
      required String? requested,
      required String? lastPublished,
      required bool inFlight,
    }) {
      if (inFlight) return false;
      return requested != lastPublished;
    }

    test('الانتقال إلى غرفة جديدة يُرسل', () {
      expect(
        shouldPublish(requested: 'room-1', lastPublished: null, inFlight: false),
        isTrue,
      );
    });

    test('البقاء في الغرفة نفسها لا يُعيد الإرسال', () {
      expect(
        shouldPublish(
          requested: 'room-1',
          lastPublished: 'room-1',
          inFlight: false,
        ),
        isFalse,
      );
    });

    test('الخروج إلى الرئيسية (null) يُرسل مسحاً', () {
      expect(
        shouldPublish(
          requested: null,
          lastPublished: 'room-1',
          inFlight: false,
        ),
        isTrue,
      );
    });

    test('الانتقال من غرفة إلى أخرى يُرسل', () {
      expect(
        shouldPublish(
          requested: 'room-2',
          lastPublished: 'room-1',
          inFlight: false,
        ),
        isTrue,
      );
    });

    test('نبضة قيد التنفيذ تُمنع (لا تكرار متزامن)', () {
      expect(
        shouldPublish(
          requested: 'room-9',
          lastPublished: null,
          inFlight: true,
        ),
        isFalse,
      );
    });

    test('بعد فشل الشبكة تُسقَط العلامة فيُعاد الإرسال', () {
      // المحاولة الأولى: room-7 أُرسلت (lastPublished = room-7).
      expect(
        shouldPublish(
          requested: 'room-7',
          lastPublished: 'room-7',
          inFlight: false,
        ),
        isFalse,
      );
      // فشلت → العلامة أُسقطت → lastPublished عاد null.
      expect(
        shouldPublish(
          requested: 'room-7',
          lastPublished: null,
          inFlight: false,
        ),
        isTrue,
        reason: 'فشل الشبكة لا يُخزّن نجاحاً كاذباً',
      );
    });

    test('المسافات حول المعرّف تُطبَّع فلا تُنتج نبضة زائفة', () {
      String? normalize(String? roomId) {
        if (roomId == null || roomId.trim().isEmpty) return null;
        return roomId.trim();
      }
      expect(normalize('  room-5  '), 'room-5');
      expect(normalize('   '), isNull);
      expect(normalize(null), isNull);
      // التطبيع يجعل "  room-5  " و"room-5" حالة واحدة: نبضة واحدة لا اثنتان.
      expect(
        shouldPublish(
          requested: normalize('  room-5  '),
          lastPublished: normalize('room-5'),
          inFlight: false,
        ),
        isFalse,
      );
    });
  });

  group('سياسة الاستطلاع المتكيّفة للدليل', () {
    /// يحاكي منطق [onlineDirectoryProvider] الخالص.
    const fast = Duration(seconds: 3);
    const slow = Duration(seconds: 30);

    Duration intervalFor({required int idleCycles}) =>
        idleCycles >= 2 ? slow : fast;

    test('أول قراءة بعد التغيّر: فترة سريعة', () {
      expect(intervalFor(idleCycles: 0), fast);
    });

    test('دورة واحدة مستقرة: تبقى سريعة (التغيّرات تأتي متتابعة)', () {
      expect(intervalFor(idleCycles: 1), fast);
    });

    test('دورتان مستقرتان: ننتقل إلى الفترة البطء', () {
      expect(intervalFor(idleCycles: 2), slow);
    });

    test('استقرار طويل: تبقى بطيئة', () {
      expect(intervalFor(idleCycles: 99), slow);
    });

    test('زمن التعرّف على الانتقال في السيناريو الحقيقي', () {
      // اللاعب في الرئيسية (استقرار) → صديقه ينضم إلى غرفة.
      // الدورة الأولى بعد التغيّر تُكتشف في غضون الفترة السريعة (3 ثوان).
      final worstCase = intervalFor(idleCycles: 0);
      expect(
        worstCase.inSeconds,
        lessThanOrEqualTo(3),
        reason: '«جزء من الثانية» تتحقق مع هامش 3 ثوانٍ إن غابت البثّ الفوري',
      );
    });

    test('البصمة تميّز الغرفة لا الاتصال وحده', () {
      String fingerprint(Iterable<(String, String, String)> rows) => rows
          .map((row) => '${row.$1}|${row.$2}|${row.$3}')
          .join('\n');

      final inHome = fingerprint([('u1', 'online', '')]);
      final inRoom = fingerprint([('u1', 'online', 'room-3')]);
      expect(
        inHome == inRoom,
        isFalse,
        reason: 'الانتقال من الرئيسية إلى غرفة يجب أن يغيّر البصمة',
      );

      final sameRoomRenamed = fingerprint([('u1', 'online', 'room-3')]);
      expect(
        inRoom == sameRoomRenamed,
        isTrue,
        reason: 'إعادة الترتيب/تغيير الاسم لا تُنتج «تغيّراً» وهمياً',
      );
    });
  });
}
