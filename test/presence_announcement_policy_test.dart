import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/home/application/presence_announcement_policy.dart';

/// عقد إعلان حضور الأصدقاء — **الحارس الذي كان غائباً**.
///
/// ## الشكوى التي وُلد منها هذا الملف
///
/// «شخص من أصدقائي متصل، أدخل إلى القائمة في الأصدقاء، أجد أصدقائي. أرى شخص
/// مثلا كريم متصل — **لا يجب أن تتحدث الحالة بشكل أوتوماتيكي**.»
///
/// ## والسبب الجذري المقيس
///
/// `onlineDirectoryProvider` مُعلَن `StreamProvider.autoDispose`، والمشترك
/// الأخير فيه **شاشتا الأصدقاء والمستخدمين**. فمغادرة إحداهما **تُعدم** المزوّد،
/// والعودة **تُنشئه من جديد** (والمصدر **استطلاع** كل ٢ ثوان · ويُبطأ إلى ٥،
/// لا بثّ حيّ). فأول لقطة بعد الإنشاء قد تُصل **فارغة**، وتُقارَن بالحالة
/// المحفوظة الممتلئة فيُحتسب كريم **داخلًا الآن** — نغمةً وكلاماً، وكل مرة.
///
/// **وقد كان في المشروع صفر اختبار يغطّي هذا الإعلان**، وهذا بالضبط ما سمح
/// للعطل بالبقاء. فهذا الملف يسدّ تلك الثغرة.
void main() {
  SocialAnnouncementDecision decide({
    bool hasPreviousBaseline = true,
    bool previousHasData = true,
    bool nextHasData = true,
    bool viewingPresenceList = false,
  }) => decideSocialAnnouncement(
    hasPreviousBaseline: hasPreviousBaseline,
    previousHasData: previousHasData,
    nextHasData: nextHasData,
    viewingPresenceList: viewingPresenceList,
  );

  group('العطل الأصلي: إعادة فتح القائمة لا تُعلن', () {
    test('اللقطة الأولى في التطبيق — صامتة', () {
      // لا أساس سابق: لا شيء يُقارَن به.
      expect(
        decide(hasPreviousBaseline: false),
        SocialAnnouncementDecision.resetSilently,
      );
    });

    test('إعادة إنشاء المزوّد (خروج من القائمة وعودة) — صامتة', () {
      // **هذا هو العطل المقيس بالضبط.** الدورة أُعدمت ثم أُنشئت، فأول لقطة
      // فارغة تُقارَن بخريطة ممتلئة ⇒ كريم «دخل الآن» وهو لم يدخل.
      // القاعدة: بلا أساس متصل ⇒ إعادة تهيئة بصمت.
      expect(
        decide(hasPreviousBaseline: false, previousHasData: false),
        SocialAnnouncementDecision.resetSilently,
        reason: 'الخروج من القائمة يُعدم المزوّد فيجب ألا يُنتج إعلاناً',
      );
    });

    test('لقطة فارغة من خطأ شبكة عابر — صامتة', () {
      // خطأ عابر يُرجع قائمة فارغة، فيبدو كل صديق «خرج» ثم «دخل» بعده.
      expect(
        decide(nextHasData: false),
        SocialAnnouncementDecision.resetSilently,
      );
    });

    test('اللقطة السابقة بلا بيانات — صامتة', () {
      expect(
        decide(previousHasData: false),
        SocialAnnouncementDecision.resetSilently,
      );
    });
  });

  group('الإعلان الصادق: يبقى يعمل', () {
    test('صديق دخل فعلًا وأنت في الرئيسية — يُعلَن', () {
      // لقطتان متصلتان بلا انقطاع ⇒ الفرق حقيقي.
      expect(
        decide(viewingPresenceList: false),
        SocialAnnouncementDecision.announce,
      );
    });
  });

  group('الكتم داخل القائمة: لا إعلان وأنت تنظر', () {
    test('واقف في قائمة الأصدقاء المتصلين — لا إعلان', () {
      expect(
        decide(viewingPresenceList: true),
        SocialAnnouncementDecision.suppressedInPresenceList,
      );
    });

    test('واقف في قائمة المستخدمين المتصلين — لا إعلان', () {
      expect(
        decide(viewingPresenceList: true),
        SocialAnnouncementDecision.suppressedInPresenceList,
      );
    });

    test('الانقطاع يسبق الكتم — إعادة التهيئة أولاً', () {
      // ترتيب الحكم مقصود: بلا أساس متصل لا معنى للكتم، وإعادة التهيئة
      // هي الأصحّ في الحالتين. فالفحص يثبّت هذا الترتيب لا يجتهد فيه.
      expect(
        decide(hasPreviousBaseline: false, viewingPresenceList: true),
        SocialAnnouncementDecision.resetSilently,
      );
    });
  });

  group('مسارات القوائم', () {
    test('يقبل المسار نفسه', () {
      expect(isPresenceListPath('/friends/online'), isTrue);
      expect(isPresenceListPath('/users/online'), isTrue);
    });

    test('يقبل المسار الأعمق (عنصر فرعي)', () {
      expect(isPresenceListPath('/users/online/abc123'), isTrue);
      expect(isPresenceListPath('/friends/online/xyz'), isTrue);
    });

    test('يرفض ما ليس قائمة حالة', () {
      expect(isPresenceListPath('/'), isFalse);
      expect(isPresenceListPath('/friends'), isFalse);
      expect(isPresenceListPath('/friends/requests'), isFalse);
      expect(isPresenceListPath('/rooms/abc'), isFalse);
      expect(isPresenceListPath('/users/find'), isFalse);
    });

    test('يرفض الفارغ والعدم بلا انهيار', () {
      expect(isPresenceListPath(null), isFalse);
      expect(isPresenceListPath(''), isFalse);
    });

    test('لا يخدع ببادئة مشابهة', () {
      // `/friends/onlineX` ليس `/friends/online` — اللاحقة تمنع الالتباس.
      expect(isPresenceListPath('/friends/onlineX'), isFalse);
      expect(isPresenceListPath('/users/onlineX'), isFalse);
    });
  });

  group('تزامن المسارات مع الموجّه — لا تباعد صامت', () {
    test('كل مسار في القاعدة موجود نصًّا في app_router.dart', () {
      // **لماذا نقرأ الملف؟** لأن المسارات مكتوبة هنا كنصّ **بقصد** ليبقى
      // هذا الملف بلا اعتماد على الموجّه (فيُختبر بلا تطبيق). لكن ذلك يفتح
      // باب **تباعد صامت**: يُغيَّر المسار في الموجّه وتبقى القاعدة قديمة
      // فلا يُكتم شيء ولا يشكو أحد. هذا الفحص يسدّ الباب.
      final router = File('lib/src/core/router/app_router.dart').readAsStringSync();
      for (final route in presenceListRoutes) {
        expect(
          router.contains("'$route'"),
          isTrue,
          reason:
              'المسار $route في presence_announcement_policy غير موجود في '
              'app_router.dart — تَباعَدت القاعدة عن الموجّه.',
        );
      }
    });

    test('المسارات المعلنة في الموجّه هي التي تحرسها القاعدة', () {
      // ونتحقق من الاتجاه المقابل: أن أسماء الثوابت هي المتوقَّعة، فلا
      // يُعاد توجيه `onlineFriends` إلى مسار آخر بلا تحديث القاعدة.
      final router = File('lib/src/core/router/app_router.dart').readAsStringSync();
      expect(router.contains("static const onlineFriends = '/friends/online';"), isTrue);
      expect(router.contains("static const onlineUsers = '/users/online';"), isTrue);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  //  صعود غير المقروء — يحرس مستمع الرسائل الخاصة
  // ═══════════════════════════════════════════════════════════════════════════
  //
  // **العطل الذي يمنعه:** كان الشرط `previous != null && nextUnread > 0` —
  // أي يُعلن بمجرد أن تكون السلة السابقة موجودة وثمّة غير مقروء، **بلا مقارنة
  // أرقام**. و`directConversationsProvider` هو `autoDispose` ومراقبه الوحيد
  // شاشة صندوق الرسائل، فمغادرة الصندوق تُعدمه. فإن عاد وقيمته صاعدة عن قيمة
  // **ما قبل الإعدام**، احتُسبت الزيادة «رسائل وصلت الآن» — وهي لم تصل.
  group('صعود غير المقروء: لا إعلان إلا بصعود حقيقي', () {
    bool rise({
      bool baseline = true,
      bool prevHasData = true,
      bool nextHasData = true,
      int previous = 0,
      int next = 0,
    }) =>
        isGenuineUnreadRise(
          hasPreviousBaseline: baseline,
          previousHasData: prevHasData,
          nextHasData: nextHasData,
          previous: previous,
          next: next,
        );

    test('صعود حقيقي ⇒ يُعلَن', () {
      expect(rise(previous: 2, next: 3), isTrue);
    });

    test('لا صعود (الرقم ثابت) ⇒ لا إعلان', () {
      expect(rise(previous: 3, next: 3), isFalse);
    });

    test('الرقم هابط ⇒ لا إعلان (هذا أثر قراءة لا وصول)', () {
      expect(rise(previous: 5, next: 1), isFalse);
    });

    test('عودة المزوّد من صفر إلى قيمة عالية ⇒ يُعلَن', () {
      // وهذا **تصحيح مقصود للأصل**: حين يُعدَم المزوّد يعود الرقم من صفر إلى
      // قيمته الحقيقية، وهذا **صعود حقيقي** يُعلَن مرة واحدة. والأصل كان يُعلن
      // أيضاً، فلا انحدار — لكن الإعلان الآن **مرة واحدة** لا في كل لقطة.
      expect(rise(previous: 0, next: 4), isTrue);
    });

    test('بلا أساس سابق ⇒ لا إعلان ولو صعد الرقم', () {
      expect(rise(baseline: false, previous: 0, next: 4), isFalse);
    });

    test('اللقطة السابقة بلا بيانات ⇒ لا إعلان', () {
      expect(rise(prevHasData: false, previous: 3, next: 4), isFalse);
    });

    test('اللقطة الجارية بلا بيانات ⇒ لا إعلان', () {
      expect(rise(nextHasData: false, previous: 3, next: 4), isFalse);
    });

    test('لقطة أوّل التطبيق (2 غير مقروءة) ⇒ لا إعلان مزعج', () {
      expect(rise(baseline: false, previous: 0, next: 2), isFalse);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  //  مطابقة المُشغِّلات في الكود — حارس ضدّ التراجع الصامت
  // ═══════════════════════════════════════════════════════════════════════════
  //
  // **لماذا نقرأ الملف نصًّا؟** لأن المستمعات الأربعة مسجونة في `State` تحتاج
  // تطبيقاً كاملاً وFirebase وشبكة حتى تعمل، فاختبارها الوظيفي غير ممكن محليًّا.
  // لكن **التراجع عن الإصلاح** (بإعادة الشرط القديم `previousIds == null`)
  // ممكن جدًّا — وهو لا يظهر في أي اختبار آخر. فهذا الحارس يقرأ الملف ويتأكد
  // أن **كل** مستمع يعتمد على القاعدة الخالصة، لا شرطاً محليًّا.
  group('الكود: كل مشغّل إعلان يعتمد القاعدة الخالصة', () {
    late final String app;

    setUpAll(() {
      app = File('lib/src/app/gameplanet_app.dart').readAsStringSync();
    });

    test('المستمعات الأربعة تستدعي القاعدة', () {
      final calls = RegExp(r'decideSocialAnnouncement\(').allMatches(app).length;
      expect(
        calls,
        4,
        reason:
            'عدد نداءات decideSocialAnnouncement يجب أن يكون ٤ (الرسائل · الصداقة · '
            'الحضور · الدعوات). أي نقص يعني مستمعاً عاد إلى شرط محليّ بلا حارس.',
      );
    });

    test('مستمع الرسائل يستعمل صعود الرقم لا مجرّد وجود غير مقروء', () {
      expect(
        app.contains('isGenuineUnreadRise('),
        isTrue,
        reason:
            'مستمع الرسائل يجب أن يقارن الرقم بالرقم. وغيابه يعني عودة الشرط '
            'القديم `previous != null && nextUnread > 0` ⇒ إعلان كاذب عند كل '
            'إعادة إنشاء المزوّد.',
      );
    });

    test('الشرط القديم الضعيف لم يعد موجوداً في أي مستمع', () {
      // **نستثني أسطر التعليقات:** الشرطان مذكوران نصًّا في تعليقات تشرح
      // العطل (وهذا مقصود ووثيقة). والفحص على **الكود** لا على الشرح.
      final code = app
          .split('\n')
          .where((line) => !line.trimLeft().startsWith('//'))
          .join('\n');
      // العطل الأصلي بصيغتيه. وجود أياً منهما = تراجع صامت.
      expect(
        RegExp(r'if \(previousIds == null\) return;').hasMatch(code),
        isFalse,
        reason:
            'الشرط `previousIds == null` يحمي أول لقطة في عمر التطبيق فقط، '
            'ولا يحمي من إعدام المزوّد (autoDispose).',
      );
      expect(
        RegExp(r'previous != null && nextUnread > \d').hasMatch(code),
        isFalse,
        reason:
            'الشرط `previous != null && nextUnread > 0` يُعلن بلا مقارنة أرقام '
            '⇒ يعود العطل الكاذب في الرسائل الخاصة.',
      );
    });

    test('كل مزوّد يحمل الإعلان مُعلَن autoDispose — وهذا أصل المرض', () {
      // لو صار أحدها غير autoDispose لَتغيّر التبرير، ويجب أن يُراجَع هذا
      // الملف. فالفحص يوثّق **السبب** لا الشكل فقط.
      final repo = File(
        'lib/src/features/social/data/social_repository.dart',
      ).readAsStringSync();
      final invites = File(
        'lib/src/features/rooms/data/room_invitation_repository.dart',
      ).readAsStringSync();
      expect(repo.contains('friendshipsProvider = StreamProvider.autoDispose'), isTrue);
      expect(repo.contains('directConversationsProvider = StreamProvider.autoDispose'), isTrue);
      expect(invites.contains('receivedRoomInvitationsProvider = StreamProvider.autoDispose'), isTrue);
    });
  });
}
