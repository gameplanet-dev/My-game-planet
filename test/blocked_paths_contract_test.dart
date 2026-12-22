import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/shared/models/block_expiry_firestore.dart';

/// عقد **المسارات المحيطة بالحظر**: الحظر المؤقت، والمعرّفات، والدعوات،
/// والموارد التي تُفتَح ولا تُغلَق.
///
/// **ولماذا اختبار مصدر لا اختبار سلوك فقط:** أكثر هذه الأعطال لا تُنتج
/// استثناءً ولا شاشة حمراء — تُنتج **باباً مغلقاً بعد أن مرّ وقته**، أو **حظراً
/// لا يمكن فكّه**، أو **اتصالاً يتيماً يستهلك البطارية**. ولا شيء من ذلك يظهر
/// في اختبار واجهة. فالفحص هنا يقرأ الملف ويثبت أن الحارس موجود في مكانه —
/// ويسقط فوراً لو أُزيل، وهذا هو المطلوب منه.
///
/// **والقراءة تُطبّع `\r\n`:** `readAsStringSync` لا يطبّع أسطر ويندوز، بينما
/// نصوص الفحص مكتوبة بـ`\n` — فبدون التطبيع تفشل كل الفحوص على ويندوز بلا
/// سبب حقيقي (وهذا حدث فعلاً في هذا المشروع).
String readSource(String relativePath) =>
    File(relativePath).readAsStringSync().replaceAll('\r\n', '\n');

void main() {
  // ── ١. الحظر المنتهي: هل يُقرأ كأنه انتهى فعلًا؟ ──────────────────────
  //
  // هذه هي الدالة التي تحكم على وثيقة الصداقة، وهي المنطق الوحيد القابل
  // للاختبار المباشر هنا — والباقي عقود مصدر.
  group('isFriendshipBlockExpired — الحكم على وثيقة الصداقة', () {
    final now = DateTime.utc(2026, 10, 1, 12);

    Map<String, dynamic> blocked({
      String duration = '',
      Object? expiresAt,
      String status = 'blocked',
      String blockedBy = 'u1',
    }) {
      final fields = <String, dynamic>{'status': status};
      if (blockedBy.isNotEmpty) fields['blockedBy'] = blockedBy;
      if (duration.isNotEmpty) fields['blockDuration'] = duration;
      if (expiresAt != null) fields['blockExpiresAt'] = expiresAt;
      return fields;
    }

    test('حظر يوم انتهى قبل الآن ⇒ منتهٍ', () {
      expect(
        isFriendshipBlockExpired(
          blocked(
            duration: 'day',
            expiresAt: Timestamp.fromDate(
              now.subtract(const Duration(minutes: 1)),
            ),
          ),
          now: now,
        ),
        isTrue,
      );
    });

    test('حظر يوم لم ينتهِ بعد ⇒ سارٍ', () {
      expect(
        isFriendshipBlockExpired(
          blocked(
            duration: 'day',
            expiresAt: Timestamp.fromDate(now.add(const Duration(minutes: 1))),
          ),
          now: now,
        ),
        isFalse,
      );
    });

    test('عند لحظة الانتهاء بالضبط ⇒ منتهٍ (لا نافذة زمنية إضافية)', () {
      expect(
        isFriendshipBlockExpired(
          blocked(duration: 'day', expiresAt: Timestamp.fromDate(now)),
          now: now,
        ),
        isTrue,
      );
    });

    test('الحظر الدائم لا ينتهي ولو كان الحقل سالفاً', () {
      // الحقل السالف قد يكون بقايا حظر سابق: المدّة هي الحكم لا الحقل.
      expect(
        isFriendshipBlockExpired(
          blocked(
            duration: 'permanent',
            expiresAt: Timestamp.fromDate(
              now.subtract(const Duration(days: 400)),
            ),
          ),
          now: now,
        ),
        isFalse,
      );
    });

    test('ترحيل: بلا blockDuration ⇒ دائم ⇒ لا ينتهي أبداً', () {
      // كل صداقة حُظرت قبل ميزة المدد يجب أن تبقى محظورة كما كانت.
      expect(
        isFriendshipBlockExpired(
          blocked(
            expiresAt: Timestamp.fromDate(
              now.subtract(const Duration(days: 400)),
            ),
          ),
          now: now,
        ),
        isFalse,
      );
    });

    test('قيمة انتهاء تالفة ⇒ لا يُفكّ الحظر بصمت', () {
      expect(
        isFriendshipBlockExpired(
          blocked(duration: 'day', expiresAt: 'ليس تاريخاً'),
          now: now,
        ),
        isFalse,
      );
    });

    test('مدّة مجهولة ⇒ تُعامَل كدائم لا كمنتهٍ', () {
      expect(
        isFriendshipBlockExpired(
          blocked(
            duration: 'forever',
            expiresAt: Timestamp.fromDate(
              now.subtract(const Duration(days: 1)),
            ),
          ),
          now: now,
        ),
        isFalse,
      );
    });

    test('صداقة مقبولة أو معلّقة أو مرفوضة ⇒ لا شأن لها بالانتهاء', () {
      for (final status in ['accepted', 'pending', 'rejected']) {
        expect(
          isFriendshipBlockExpired(
            blocked(
              status: status,
              duration: 'day',
              expiresAt: Timestamp.fromDate(
                now.subtract(const Duration(days: 1)),
              ),
            ),
            now: now,
          ),
          isFalse,
          reason: 'الحالة $status ليست حظراً',
        );
      }
    });

    test('null ⇒ لا انهيار ولا حكم', () {
      expect(isFriendshipBlockExpired(null, now: now), isFalse);
    });

    test('DateTime مكتوب بدل Timestamp ⇒ يُقرأ', () {
      expect(
        isFriendshipBlockExpired(
          blocked(
            duration: 'week',
            expiresAt: now.subtract(const Duration(hours: 1)),
          ),
          now: now,
        ),
        isTrue,
      );
    });
  });

  // ── ٢. الملف العام: الإخفاء للمحظور وحده ────────────────────────────────
  group('شاشة الملف العام لا تُغلق في وجه من يملك زر «فك الحظر»', () {
    final source = readSource(
      'lib/src/features/profile/presentation/public_profile_screen.dart',
    );

    test('الإخفاء مشروط بـblockedByOther وحده', () {
      // **وُسِّع الفحص بعد إعادة التسمية:** كان الشرط مكتوباً في مكانه داخل
      // `if`، ثم استُخرج إلى متغيّر `isBlockedByOther` يجمع مصدرَي الحالة
      // (علاقة الصداقة وسجلّ الحظر). والقاعدة نفسها: لا إخفاء إلا لمن حُظر،
      // ولا إخفاء على الحاظر — وهو من يملك زر «فك الحظر».
      expect(
        source.contains('if (isBlockedByOther) {'),
        isTrue,
        reason: 'الحجب يجب أن يكون للطرف المحظور وحده',
      );
      expect(
        RegExp(
          r'final isBlockedByOther =\s*relation\?\.status == FriendshipStatus\.blockedByOther',
        ).hasMatch(source),
        isTrue,
        reason: 'مصدر الحالة الأول يجب أن يبقى blockedByOther لا blocked',
      );
      expect(
        source.contains('blockState?.blockedByOther ?? false'),
        isTrue,
        reason: 'ومصدرها الثاني سجلّ الحظر من جهة الطرف الآخر',
      );
    });

    test('لم يبق الشرط المركّب الذي كان يُغلق الصفحة على الحاظر', () {
      // الشرط المركّب المرفوض هو الذي يضمّ `isBlockedByMe` أو `status.blocked`
      // إلى شرط الإخفاء: ذاك يجعل زر «فك الحظر» شيفرة ميتة.
      expect(
        RegExp(r'if \(isBlockedByOther \|\|').hasMatch(source),
        isFalse,
        reason: 'لا يُضمّ شرط ثانٍ إلى إخفاء الصفحة',
      );
      expect(
        RegExp(r'if \(isBlockedByOther &&').hasMatch(source),
        isFalse,
        reason: 'ولا يُقيَّد بشرط إضافي',
      );
      // ونفحص **شرط الإخفاء نفسه** لا جواره: استخراجُ نصّ الشرط ثم البحث فيه
      // عن `isBlockedByMe` هو الفحص الدقيق. وأي مطابقة نصّية عريضة تلتقط
      // التعريف المجاور (`final isBlockedByMe = ...`) فتفشل بلا سبب.
      final guard =
          RegExp(
            r'if \(([^)]*isBlockedByOther[^)]*)\)',
          ).firstMatch(source)?.group(1) ??
          '';
      expect(guard, isNotEmpty, reason: 'لم يُعثر على شرط الإخفاء');
      expect(
        guard.contains('isBlockedByMe'),
        isFalse,
        reason:
            'الشرط المركّب كان يجعل زر «فك الحظر» شيفرة ميتة: '
            'الصفحة تُغلق قبل أن تُبنى الأزرار',
      );
    });

    test('زر فك الحظر ما زال مربوطاً بـ_unblock', () {
      expect(source.contains('_unblock(context, ref)'), isTrue);
    });
  });

  // ── ٣. الصداقة: الحظر المنتهي يُقرأ «مرفوضاً» ─────────────────────────
  group('social_repository يقرأ الحظر المنتهي مرفوضاً في المسارين', () {
    final source = readSource(
      'lib/src/features/social/data/social_repository.dart',
    );

    test('القراءة من Firestore تستعمل حكم الانتهاء', () {
      expect(
        source.contains('isFriendshipBlockExpired(data, now: _blockNow())'),
        isTrue,
      );
    });

    test('switch الحالة يعيد rejected قبل أن يسأل «من الحاظر؟»', () {
      expect(
        source.contains("'blocked' when blockExpired => FriendshipStatus.rejected,"),
        isTrue,
        reason: 'الفرع يجب أن يسبق فرعي blocked/blockedByOther',
      );
    });

    test('البديل في الذاكرة يحكم بالانتهاء كما يحكم الحقيقي', () {
      expect(
        source.contains('status == \'blocked\' && blockExpired'),
        isTrue,
        reason: 'وإلا مرّ فحص أخضر على سلوك لا يوجد في الإنتاج',
      );
    });

    test('إرسال طلب صداقة لا يُمنع بحظر منتهٍ', () {
      expect(source.contains("if (status == 'blocked' && !blockExpired) {"), isTrue);
      expect(
        source.contains("if (data['blockedBy'] != null && !blockExpired) {"),
        isTrue,
      );
    });
  });

  // ── ٤. المعرّف @handle: لا يُنتزَع من لاعب آخر ─────────────────────────
  group('تفرّد @handle مفروض قبل الكتابة', () {
    final source = readSource(
      'lib/src/features/auth/data/user_profile_repository.dart',
    );

    test('الفحص يُنفَّذ قبل كتابة الوثيقة', () {
      final checkAt = source.indexOf(
        'final previousHandle = await _ensureHandleAvailable(user.id, handle);',
      );
      final writeAt = source.indexOf("'handle': handle.toLowerCase(),");
      expect(checkAt, greaterThan(-1), reason: 'النداء مفقود');
      expect(
        writeAt,
        greaterThan(checkAt),
        reason: 'فحص بعد الكتابة لا يمنع شيئاً — الوثيقة كُتبت بالفعل',
      );
    });

    test('الحجز في مجموعة handles داخل معاملة، لا استعلاماً على users', () {
      expect(
        source.contains("collection('handles').doc(normalized)"),
        isTrue,
        reason:
            'التفرّد مفروض بمعرّف الوثيقة في handles — بلاها يعود الفحص استعلاماً',
      );
      expect(
        source.contains('runTransaction'),
        isTrue,
        reason: 'الحجز خارج معاملة يعيد نافذة السباق بين الفحص والكتابة',
      );
      expect(
        source.contains(".where('handle', isEqualTo:"),
        isFalse,
        reason:
            'استعلام handle على users عملية list — عودته تعيد فتح سرد المجموعة',
      );
    });

    test('المعرّف السابق يُحرَّر بعد نجاح الحفظ لا قبله', () {
      final writeAt = source.indexOf("}, SetOptions(merge: true));");
      final releaseAt = source.indexOf(
        'await _releasePreviousHandle(user.id, previousHandle);',
      );
      expect(releaseAt, greaterThan(-1), reason: 'نداء التحرير مفقود');
      expect(
        releaseAt,
        greaterThan(writeAt),
        reason: 'تحرير قبل الكتابة يفقد صاحب المعرّف حجزه إن فشل الحفظ',
      );
    });

    test('الاستثناء يحمل رسالة عربية تشرح المعرّف المرفوض', () {
      expect(source.contains('مستخدم بالفعل'), isTrue);
    });

    test('التفرّد يُفرض على التبديل لا على كل حفظ (حماية البيانات القديمة)', () {
      expect(
        source.contains('if (current == normalized) return null;'),
        isTrue,
        reason:
            'بدونها يتعطّل حفظ الملف عند كل من تشارك معرّفه قبل هذه الميزة',
      );
    });

    test('شاشة استكمال الملف تعرض رسالة الخطأ بدل «تحقق من اتصالك»', () {
      final setup = readSource(
        'lib/src/features/auth/presentation/profile_setup_screen.dart',
      );
      final stateErrorAt = setup.indexOf('on StateError catch (error)');
      final genericAt = setup.indexOf('} catch (_) {');
      expect(stateErrorAt, greaterThan(-1), reason: 'فرع StateError مفقود');
      expect(
        genericAt,
        greaterThan(stateErrorAt),
        reason: 'فرع StateError يجب أن يسبق الفرع العام وإلا ابتُلع النص',
      );
    });
  });

  // ── ٥. دعوة الغرفة: الحظر المنتهي والحظر من الغرفة ─────────────────────
  group('دعوة الغرفة تحترم انتهاء الحظر وحظر الغرفة', () {
    final source = readSource(
      'lib/src/features/rooms/data/room_invitation_repository.dart',
    );

    test('الفحص يستعمل سريان الحظر لا مجرّد وجود الوثيقة', () {
      expect(source.contains('_isBlockActive(senderBlocked, now: now)'), isTrue);
      expect(source.contains('_isBlockActive(recipientBlocked, now: now)'), isTrue);
      expect(
        source.contains('if (senderBlocked.exists || recipientBlocked.exists)'),
        isFalse,
        reason: 'الوجود وحده يمنع الدعوة بعد أن انتهى الحظر فعلاً',
      );
    });

    test('وثيقة bannedMembers تُقرأ داخل المعاملة', () {
      expect(
        source.contains("collection('bannedMembers').doc(recipient.id)"),
        isTrue,
        reason: 'بدونها يُدعى محظور الغرفة فيفشل «القبول» حتماً',
      );
      expect(source.contains('محظور من هذه الغرفة'), isTrue);
    });

    test('الحظر من الغرفة يُفحص قبل كتابة الدعوة', () {
      final banAt = source.indexOf("collection('bannedMembers').doc(recipient.id)");
      final writeAt = source.indexOf('transaction.set(invitationReference, {');
      expect(banAt, greaterThan(-1));
      expect(writeAt, greaterThan(banAt));
    });
  });

  // ── ٦. العملاء: لا يُنشأ عميل لكل نداء ─────────────────────────────────
  group('عملاء HTTP لا تتسرّب', () {
    test('شاشة المتصلين تحتفظ بعميل واحد وتُغلقه', () {
      final source = readSource(
        'lib/src/features/users/presentation/online_users_screen.dart',
      );
      expect(
        source.contains('final UserDirectoryClient _directoryClient = UserDirectoryClient();'),
        isTrue,
        reason: 'عميل لكل تحميل يعني تجمّع اتصالات لكل حرف يكتبه اللاعب',
      );
      expect(
        source.contains('final client = UserDirectoryClient();'),
        isFalse,
        reason: 'الإنشاء داخل _loadUsers كان يُنتج عميلاً لا يُغلق أبداً',
      );
      final disposeAt = source.indexOf('_directoryClient.dispose();');
      final superAt = source.indexOf('super.dispose();');
      expect(disposeAt, greaterThan(-1), reason: 'الإغلاق مفقود');
      expect(disposeAt, lessThan(superAt));
    });

    test('نافذة كلمة مرور الغرفة تُمرّر عميلها إلى العميل الشبكي', () {
      final dialog = readSource(
        'lib/src/shared/widgets/password_room_join_dialog.dart',
      );
      expect(
        dialog.contains('httpClient: _httpClient'),
        isTrue,
        reason: 'العميل كان يُنشأ ويُغلق بلا أن يستعمله أحد',
      );
      final client = readSource('lib/src/core/rooms/room_password_client.dart');
      expect(client.contains('RoomPasswordClient({http.Client? httpClient})'), isTrue);
      expect(
        client.contains('return client.post(uri, headers: headers, body: body);'),
        isTrue,
        reason: 'بلا هذا يبقى العميل المُمرَّر بلا أثر',
      );
    });

    test('رفع الرسالة الصوتية يُغلق عميله بعد الانتهاء', () {
      final source = readSource(
        'lib/src/features/social/data/social_repository.dart',
      );
      // **الإغلاق انتقل من `whenComplete` إلى `finally`.**
      //
      // كان يُغلق بمجرّد انتهاء الرفع — وقبل معاملة Firestore. ولأن الإرسال
      // يرفع المقطع **قبل** المعاملة (المعاملة تحتاج رابطاً جاهزاً)، صار
      // حذف المقطع عند فشل المعاملة على عميل مغلق: لا يحذف شيئاً. فالإغلاق
      // الآن في `finally` بعد كل شيء — والشرط الذي يهمّ لا يتغيّر: كل رسالة
      // صوتية تغلق عميلها ولا تتركه مفتوحاً.
      expect(
        source.contains('.whenComplete(voiceClient.dispose)'),
        isFalse,
        reason: 'الإغلاق المبكر يمنع حذف مقطع الرسالة الفاشلة',
      );
      // **والقصّ من التنفيذ لا من التصريح:** التوقيع موجود في الواجهة
      // المجرّدة أولاً، والبحث الأول يعيدها — فيمرّ الفحص على فراغ.
      final classStart = source.indexOf('class FirestoreSocialRepository');
      final sendStart = source.indexOf(
        'Future<void> sendVoiceMessage(',
        classStart,
      );
      final sendBody = source.substring(
        sendStart,
        source.indexOf('@override', sendStart),
      );
      expect(
        sendBody.contains('voiceClient.dispose();'),
        isTrue,
        reason: 'كل رسالة صوتية كانت تترك وراءها عميلاً مفتوحاً',
      );
      expect(sendBody.contains('finally {'), isTrue);
    });
  });

  // ── ٧. الرسائل الصوتية: الملف المؤقت والحدّ الزمني والتوكن ──────────────
  group('الرسائل الصوتية لا تترك ملفاً ولا تتعلّق بلا نهاية', () {
    test('الملف المؤقت يُحذف بعد قراءة البايتات', () {
      final source = readSource('lib/src/core/audio/voice_recorder_service.dart');
      final readAt = source.indexOf('await file.readAsBytes();');
      final deleteAt = source.indexOf('await file.delete();');
      expect(deleteAt, greaterThan(-1), reason: 'الحذف مفقود — الملف يبقى للأبد');
      expect(
        deleteAt,
        greaterThan(readAt),
        reason: 'الحذف قبل القراءة يفقد التسجيل',
      );
      expect(
        source.contains('required this.path'),
        isFalse,
        reason: 'مسار إلى ملف محذوف أسوأ من غياب المسار',
      );
    });

    test('الرفع له حدّ زمني وتحديث توكن عند 401', () {
      final source = readSource('lib/src/core/voice/voice_message_client.dart');
      expect(source.contains('Duration(seconds: 30)'), isTrue);
      expect(source.contains('response.statusCode == 401'), isTrue);
      expect(source.contains('getIdToken(true)'), isTrue);
      expect(
        source.contains('Future<http.Response> _post(Uri uri, String token, String payload)'),
        isTrue,
        reason: 'إعادة المحاولة تحتاج دالة واحدة تُستدعى مرتين',
      );
    });
  });

  // ── ٨. شاشة تعديل الملف: لا `!` على مستخدم قد يكون غائباً ──────────────
  group('تعديل الملف الشخصي لا يُسقط الشاشة الحمراء', () {
    final source = readSource(
      'lib/src/features/profile/presentation/edit_profile_screen.dart',
    );

    test('لا يوجد `user!` في الملف', () {
      expect(
        source.contains('.user!'),
        isFalse,
        reason:
            'الجلسة قد تنتهي والشاشة مفتوحة (حظر إداري أو خروج من جهاز آخر) '
            'فيسقط التطبيق بـ«Null check operator used on a null value»',
      );
    });

    test('build يعالج غياب المستخدم بمؤشّر انتظار', () {
      expect(source.contains('if (user == null) {'), isTrue);
      expect(source.contains('CircularProgressIndicator()'), isTrue);
    });

    test('_save يخرج مبكراً بدل الحفظ على وهم', () {
      expect(
        source.contains('if (ref.read(authControllerProvider).user == null) {'),
        isTrue,
      );
    });
  });
}
