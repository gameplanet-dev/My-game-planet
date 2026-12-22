import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/session/session_profile_cache.dart';
import 'package:gameplanet/src/shared/models/app_user.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// عقد **وضع التخفي** ومسارات الحضور المرتبطة به.
///
/// **ولماذا اختبار مصدر إلى جانب اختبار السلوك:** «التخفي» ميزة لا تظهر
/// نتيجتها في أي شاشة. عطلها الوحيد هو أن **يرى الآخرون صاحبها** — ولا
/// اختبار واجهة يكشف ذلك، لأنه لا شيء في واجهته يتغيّر. فالفحص هنا يثبت أن
/// الحارس موجود في كل موضع يعلن الحضور أو يكتبه، ويسقط فوراً لو أُزيل.
///
/// **والقراءة تُطبّع `\r\n`:** `readAsStringSync` لا يطبّع أسطر ويندوز،
/// ونصوص الفحص مكتوبة بـ`\n` — فبدون التطبيع تفشل كل الفحوص على ويندوز بلا
/// سبب حقيقي.
String readSource(String relativePath) =>
    File(relativePath).readAsStringSync().replaceAll('\r\n', '\n');

/// يعدّ تكرارات [needle] في [haystack] — لحراسة «الحارس في كل موضع».
int countOccurrences(String haystack, String needle) {
  var count = 0;
  var index = haystack.indexOf(needle);
  while (index != -1) {
    count += 1;
    index = haystack.indexOf(needle, index + needle.length);
  }
  return count;
}

void main() {
  // ── ١. الكاش المحلي: الخصوصية لا تعود إلى الافتراضي ────────────────────
  //
  // هذه هي النقطة السلوكية الوحيدة القابلة للاختبار المباشر بلا Firebase،
  // وهي أخطر نقطة في الميزة: الكاش يُقرأ **قبل** وصول Firestore عند الإقلاع
  // البارد — أي في أسوأ لحظة ممكنة لظهور من طلب ألّا يظهر.
  group('SessionProfileCache — الخصوصية تُستعاد كما كُتبت', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    AppUser user({
      bool invisible = true,
      PlayerPrivacy messagePrivacy = PlayerPrivacy.friendsOnly,
      PlayerPrivacy roomJoinPrivacy = PlayerPrivacy.friendsOnly,
    }) => AppUser(
      id: 'u1',
      email: 'player@example.test',
      displayName: 'أسامة',
      handle: 'oussa',
      gender: Gender.male,
      bio: 'نبذة',
      presence: Presence.offline,
      country: 'تونس',
      invisibleMode: invisible,
      messagePrivacy: messagePrivacy,
      roomJoinPrivacy: roomJoinPrivacy,
      joinedAt: DateTime.utc(2026, 1, 2, 3, 4),
      deviceFingerprint: 'fp-abc',
    );

    test('وضع التخفي يبقى مفعّلاً بعد إعادة القراءة', () async {
      final cache = SessionProfileCache();
      await cache.save(user());
      final restored = await cache.load('u1');
      expect(restored, isNotNull);
      expect(
        restored!.invisibleMode,
        isTrue,
        reason: 'ضاع التخفي من الكاش ⇒ يظهر صاحبه في أول إقلاع بارد',
      );
    });

    test('خصوصية الرسائل والانضمام تُستعاد لا تُصفَّر إلى everyone', () async {
      final cache = SessionProfileCache();
      await cache.save(user());
      final restored = await cache.load('u1');
      expect(restored!.messagePrivacy, PlayerPrivacy.friendsOnly);
      expect(restored.roomJoinPrivacy, PlayerPrivacy.friendsOnly);
    });

    test('joinedAt و deviceFingerprint يُحفظان', () async {
      final cache = SessionProfileCache();
      await cache.save(user());
      final restored = await cache.load('u1');
      expect(restored!.joinedAt, DateTime.utc(2026, 1, 2, 3, 4));
      expect(restored.deviceFingerprint, 'fp-abc');
    });

    test('كاش قديم بلا الحقول الجديدة ⇒ لا إخفاء بالخطأ ولا انفجار', () async {
      // **الفحص المضاد للاتجاه الآخر:** الغياب يعني «لم يكن متخفياً»، لا
      // «أخفِه». لو عُومل الغياب كتخفي لاختفى كل مستخدم قديم من قوائم
      // المتصلين بعد التحديث — وهو عطل أوسع من الذي نُصلحه.
      SharedPreferences.setMockInitialValues({
        'gameplanet.session_profile.u1':
            '{"id":"u1","email":"a@b.test","displayName":"قديم","handle":"old",'
            '"gender":"male","bio":"","presence":"offline","country":"تونس"}',
      });
      final restored = await SessionProfileCache().load('u1');
      expect(restored, isNotNull);
      expect(restored!.invisibleMode, isFalse);
      expect(restored.messagePrivacy, PlayerPrivacy.everyone);
      expect(restored.roomJoinPrivacy, PlayerPrivacy.everyone);
      expect(restored.joinedAt, isNull);
      expect(restored.deviceFingerprint, isNull);
    });
  });

  // ── ٢. الكتابة في Firestore: الحقل الناقص والحضور المتناقض ─────────────
  group('حفظ الملف الشخصي — التخفي يُكتب ولا يُنقض', () {
    test('حقل invisibleMode موجود في خريطة الحفظ', () {
      final source = readSource(
        'lib/src/features/auth/data/user_profile_repository.dart',
      );
      expect(
        source.contains("'invisibleMode': user.invisibleMode,"),
        isTrue,
        reason:
            'الحقل غائب عن `save` ⇒ التخفي يعيش في الذاكرة ثم يضيع، '
            'ويستمر الظهور في «المتصلون الآن»',
      );
    });

    test('الحضور المكتوب يتبع التخفي لا الحالة المحلية وحدها', () {
      final source = readSource(
        'lib/src/features/auth/data/user_profile_repository.dart',
      );
      expect(
        source.contains(
          "'presence': user.invisibleMode ? Presence.offline.name : user.presence.name,",
        ),
        isTrue,
        reason:
            'كتابة `user.presence.name` وحدها تعني أن من فعّل التخفي '
            'يُكتب حضوره `online` في نفس اللحظة',
      );
    });
  });

  // ── ٣. الجلسة: التهيئة، والخصوصية، وتغيير الحضور ───────────────────────
  group('session_controller — كل مسار حضور يمرّ بحارس التخفي', () {
    final source = readSource(
      'lib/src/features/auth/application/session_controller.dart',
    );

    test('التهيئة تستعيد المتخفي بحضور offline', () {
      expect(
        source.contains(
          'presence: profile.invisibleMode ? Presence.offline : profile.presence,',
        ),
        isTrue,
      );
    });

    test('التهيئة تُبلّغ عن الانقطاع لا الاتصال لمن هو متخفٍ', () {
      expect(source.contains('if (isInvisible) {'), isTrue);
      expect(
        source.contains('await ApplicationPresenceClient().disconnected();'),
        isTrue,
      );
    });

    test('تغيير الخصوصية يضبط الحضور مع التخفي في الكائن نفسه', () {
      expect(
        source.contains('presence: effectivePresence,'),
        isTrue,
        reason:
            'بدون هذا يُنفَّذ disconnected ثم تُكتب presence: online في '
            'الوثيقة — ترتيب صحيح ومحتوى كاذب',
      );
      expect(
        source.contains('final effectivePresence = invisibleMode'),
        isTrue,
      );
    });

    test('markPresence لا يحوّل المتخفي إلى online', () {
      expect(
        source.contains(
          '(currentUser.invisibleMode && presence == Presence.online)',
        ),
        isTrue,
        reason:
            'كل مسارات «عدت إلى التطبيق» تنادي markPresence(online) — '
            'فبدون هذا الشرط يُكشف المتخفي في أول تفاعل',
      );
    });

    test('تغيير الخصوصية يُحفظ أولاً ثم يُعلن الحضور', () {
      // ── السباق الذي كان بين الكتابتين ──────────────────────────────────
      //
      // `disconnected()`/`connected()` يكتبان `users/{uid}.presence` على
      // الخادم، و`save` تكتبه من العميل. كان النداء يُطلق **بالتوازي** مع
      // `save`، فالفائز من يصل أخيراً لا من يعبّر عن نيّة المستخدم — وقد
      // يبقى «متصل» لمن طلب التخفي. والأسوأ أن فشل الحفظ كان يُبقي الخادم
      // وقد أعلن انقطاع مستخدم لم تتغيّر خصوصيته، والواجهة تُرجع الحالة
      // السابقة. فالترتيب جزء من الصحة.
      final body = source.substring(
        source.indexOf('Future<void> updatePrivacy('),
      );
      final saveIndex = body.indexOf(
        'await ref.read(userProfileRepositoryProvider).save(updatedUser);',
      );
      final announceIndex = body.indexOf(
        'if (currentUser.invisibleMode != invisibleMode) {',
      );
      expect(saveIndex, greaterThan(-1), reason: 'لم يبقَ حفظ صريح للخصوصية');
      expect(
        announceIndex,
        greaterThan(saveIndex),
        reason:
            'الإعلان يعود إلى التوازي مع الحفظ، فتتسابق كتابتان على '
            'الحقل نفسه (`presence`)',
      );
    });

    test('completeProfile لا يخرج صامتاً بلا مستخدم', () {
      expect(
        source.contains('state.user ?? _userFromCurrentAuthIdentity()'),
        isTrue,
        reason:
            '`return;` الصامت يجعل شاشة الاستكمال تنقل المستخدم إلى splash '
            'بلا أن تحفظ حرفاً',
      );
      expect(
        source.contains('_userFromCurrentAuthIdentity'),
        isTrue,
      );
    });
  });

  // ── ٤. الحضور اللحظي: الغرفة لا تُعلَن لمن هو متخفٍ ────────────────────
  group('الحضور اللحظي — لا نبضة تُكشف المتخفي', () {
    test('publishActiveRoom يكتفي بالحالة المحلية', () {
      final source = readSource(
        'lib/src/core/presence/application_presence_controller.dart',
      );
      expect(
        source.contains(
          'if (ref.read(authControllerProvider).user?.invisibleMode == true)',
        ),
        isTrue,
        reason:
            'النبضة عند دخول الغرفة تُعلن «متصل» **مع اسم الغرفة** — '
            'أي أن الإخفاء يُنقض بأول غرفة يدخلها صاحبه',
      );
    });

    test('دورة حياة التطبيق تحرس كل فروعها بحارس واحد', () {
      final source = readSource('lib/src/app/gameplanet_app.dart');
      expect(
        source.contains(
          'final isInvisible = ref.read(authControllerProvider).user?.invisibleMode ?? false;',
        ),
        isTrue,
      );
      expect(
        source.contains('if (!isInvisible) {\n          ref.read(authControllerProvider.notifier).markPresence(Presence.online);'),
        isTrue,
        reason: 'فرع resumed كان يعلن العودة بلا فحص',
      );
    });

    test('نبضة الخلفية (المهمة الأمامية) محروسة أيضاً', () {
      final source = readSource('lib/src/app/gameplanet_app.dart');
      final foreground = source.substring(
        source.indexOf('void _onForegroundTaskData'),
      );
      final guardIndex = foreground.indexOf('invisibleMode == true');
      final heartbeatIndex = foreground.indexOf(
        'ApplicationPresenceClient().heartbeat(activeRoomId: roomId)',
      );
      expect(guardIndex, greaterThanOrEqualTo(0));
      expect(
        heartbeatIndex,
        greaterThan(guardIndex),
        reason: 'الحارس يجب أن يسبق النبضة لا يتبعها',
      );
    });

    test('الخروج من الغرفة لا يُبلَّغ به من هو متخفٍ', () {
      final source = readSource(
        'lib/src/features/rooms/presentation/room_detail/room_detail_presence.dart',
      );
      // **العدد صار ثلاثة لا أربعة — لأن الموضع الرابع أُزيل بنفسه (ع١٨).**
      //
      // كان هنا مؤقّت دوري يُرسل نبضتَي الحضور معاً (الغرفة والحساب)، فكان
      // لحارس التخفي موضع رابع فيه. وقد حُذف الإرسال الشبكي من ذلك المؤقّت
      // كلّه: مُرسِل نبضة الغرفة صار `ActiveRoomController` وحده، ومُرسِل نبضة
      // حضور الحساب `gameplanet_app` (كل ١٠ ثوانٍ). فلم يبق في هذه الوحدة إلا
      // إعلانات حضور الحساب الثلاثة: المغادرة، وفقد العضوية، وإعلان الاتصال.
      //
      // **والفحص صار أقوى لا أضعف:** يُقارن عدد حرّاس التخفي بعدد نداءات
      // `ApplicationPresenceClient().heartbeat` نفسها، فلا يمرّ حارسٌ زائد عن
      // حاجة ولا يبقى نداء بلا حارس — أيّاً كان العدد.
      final guards = countOccurrences(source, 'user?.invisibleMode != true');
      final calls = countOccurrences(
        source,
        'ApplicationPresenceClient().heartbeat(',
      );
      expect(
        guards,
        calls,
        reason:
            'كل إعلان حضور/خروج في هذه الوحدة يجب أن يمرّ بحارس التخفي — '
            'وإعلان خروج لمن لم يُعلن دخولاً كشفٌ بذاته. '
            '(حرّاس=$guards، نداءات=$calls)',
      );
      expect(
        calls,
        3,
        reason:
            'المواضع الثلاثة: المغادرة · فقد العضوية · إعلان الاتصال. وأي موضع '
            'رابع يعني عودة إرسالٍ من موضع ثانٍ',
      );
    });
  });

  // ── ٥. دردشة الغرف: blockAllText والأخطاء غير الملتقطة ─────────────────
  group('دردشة الغرف — الحقل المفتوح والاستثناء الصامت', () {
    test('صندوق الرسائل يفحص blockAllText مثل لوحة الغرفة', () {
      final source = readSource(
        'lib/src/features/messages/presentation/messages_inbox_screen.dart',
      );
      expect(
        source.contains('|| room.blockAllText)'),
        isTrue,
        reason:
            'بدونها يبقى الحقل مفتوحاً بعد أن يغلق المالك الكتابة على '
            'الجميع، فيرمي الإرسال `permission-denied`',
      );
    });

    test('حدّ الـ300 حرف معلن في الحقل', () {
      final source = readSource(
        'lib/src/features/messages/presentation/messages_inbox_screen.dart',
      );
      expect(source.contains('maxLength: 300,'), isTrue);
    });

    test('صندوق الرسائل يلتقط FirebaseException وأي خطأ آخر', () {
      final source = readSource(
        'lib/src/features/messages/presentation/messages_inbox_screen.dart',
      );
      expect(source.contains('on FirebaseException catch (_)'), isTrue);
      expect(
        source.contains('تعذر إرسال الرسالة. تحقق من الاتصال'),
        isTrue,
      );
    });

    test('لوحة الغرفة تلتقط FirebaseException وأي خطأ آخر', () {
      final source = readSource(
        'lib/src/features/rooms/presentation/room_chat_panel.dart',
      );
      expect(source.contains('on FirebaseException catch (_)'), isTrue);
      expect(
        source.contains('تعذر إرسال الرسالة. تحقق من الاتصال'),
        isTrue,
      );
    });
  });

  // ── ٦. رابط تفعيل البريد ───────────────────────────────────────────────
  group('app_router — التوجيه بعد التفعيل يهيّئ الجلسة', () {
    test('completeVerificationAndHydrate تُنادى قبل التوجيه', () {
      final source = readSource('lib/src/core/router/app_router.dart');
      expect(
        source.contains('completeVerificationAndHydrate()'),
        isTrue,
        reason:
            'applyActionCode تُثبت البريد في Auth وحدها؛ وبدون التهيئة '
            'تُفتح شاشة الاستكمال بلا مستخدم فلا يُحفظ شيء',
      );
    });
  });

  // ── ٧. عميل أدلة البلاغ ────────────────────────────────────────────────
  group('report_evidence_client — الإغلاق والتوكن', () {
    final source = readSource(
      'lib/src/features/support/data/report_evidence_client.dart',
    );

    test('العميل يملك إغلاقاً صريحاً', () {
      expect(source.contains('void dispose() => _client.close();'), isTrue);
      expect(source.contains('ref.onDispose(client.dispose);'), isTrue);
    });

    test('401 يُجدَّد لها التوكن ويُعاد الإرسال', () {
      expect(source.contains('if (response.statusCode == 401) {'), isTrue);
      expect(source.contains('getIdToken(true)'), isTrue);
      expect(
        source.contains('var token = await FirebaseAuth.instance.currentUser?.getIdToken();'),
        isTrue,
        reason: 'توكن `final` لا يمكن تحديثه بعد الرفض',
      );
    });

    test('المستودع يستعمل المزوّد المُدار لا عميلاً جديداً', () {
      final repository = readSource(
        'lib/src/features/support/data/support_ticket_repository.dart',
      );
      expect(
        repository.contains('evidenceDeleter: ref.watch(reportEvidenceClientProvider),'),
        isTrue,
        reason:
            '`ReportEvidenceClient()` هنا يعني عميلاً ثانياً بلا مالك '
            'يُغلقه — وهو المستعمل فعلاً عند حذف تذكرة',
      );
    });
  });

  // ── ٨. الخادم: الدليل على أن الحارس على الطرفين ────────────────────────
  group('الخادم — دفاع ثانٍ لا يُترك لسلوك العميل', () {
    test('دليل المتصلين يستثني من أعلن التخفي', () {
      final source = readSource('agora_token_worker/src/user_directory.js');
      expect(
        source.contains('if (isHiddenFromDirectory(document)) continue;'),
        isTrue,
        reason:
            'وثيقة قديمة قد تحمل حضوراً online مع تخفي true — والخصوصية '
            'لا تُترك لسلوك طرف آخر',
      );
      expect(
        source.contains('export function isHiddenFromDirectory'),
        isTrue,
        reason: 'الحكم يجب أن يكون دالة مستقلة قابلة للاختبار بلا Firestore',
      );
      // والحكم نفسه مُختبَر سلوكياً في `user_directory_presence_test.mjs`
      // (يستثني `true`، ويُظهر الغياب و`false` والقيمة التالفة).
      expect(
        source.contains('document?.fields?.invisibleMode?.booleanValue === true'),
        isTrue,
      );
    });

    test('حذف الحساب يمسح مقاطع الصوت وينقل ملكية الغرف', () {
      final source = readSource('agora_token_worker/src/account_deletion.js');
      expect(source.contains('deleteVoiceBlobs(env, [...voiceBlobIds])'), isTrue);
      expect(source.contains('findRoomSuccessor'), isTrue);
      expect(source.contains('transferRoomOwnership'), isTrue);
    });
  });
}
