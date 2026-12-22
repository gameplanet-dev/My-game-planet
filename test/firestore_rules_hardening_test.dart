import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// عقد **تصلّب القواعد** — ثغرتان تُغلقان في `firestore.rules`.
///
/// **لماذا اختبار مصدر:** القواعد لا تُنفَّذ إلا على خادم Firestore (أو
/// محاكيه)، ولا محاكي في هذا المستودع. لكن العطل الذي نطارده **سطر محذوف**
/// أو شرط منزوع، لا سلوك غامض — فقراءة النصّ بعينٍ آلية تكفي لكشفه، وتكفي
/// لكي يسقط الاختبار فور إعادة الثغرة.
///
/// **وحدّ هذا الأسلوب يجب أن يُقال:** لا يثبت أن Firestore سيقبل الطلب
/// الشرعي؛ يثبت فقط أن الشرط موجود. ومن يريد اليقين الكامل فعليه بمحاكي
/// القواعد. أما هنا فنحرس ما نستطيع حراسته.
String readSource(String relativePath) =>
    File(relativePath).readAsStringSync().replaceAll('\r\n', '\n');

/// يستخرج نصّ الأقواس من أول `(` بعد [from] حتى قوسه المُغلق.
///
/// **ولماذا لا `indexOf` للنهاية:** الشروط متداخلة (`hasOnly([...])` داخل
/// `(` داخل `(`)، والبحث عن `)` يعيد أول واحد فيقطع الشرط في منتصفه.
String balancedFrom(String source, String from) {
  final start = source.indexOf(from);
  if (start < 0) return '';
  final open = source.indexOf('(', start);
  if (open < 0) return '';
  var depth = 0;
  for (var index = open; index < source.length; index += 1) {
    final char = source[index];
    if (char == '(') depth += 1;
    if (char == ')') {
      depth -= 1;
      if (depth == 0) return source.substring(open, index + 1);
    }
  }
  return source.substring(open);
}

/// أسماء الحقول المذكورة بين `hasOnly([` و`])` في [block].
List<String> fieldsIn(String block) {
  final match = RegExp(r'hasOnly\(\[(.*?)\]\)', dotAll: true).firstMatch(block);
  if (match == null) return const [];
  return RegExp(r"'([^']+)'")
      .allMatches(match.group(1)!)
      .map((found) => found.group(1)!)
      .toList();
}

/// فرعا الإنشاء والتحديث في `match /users/{userId}`.
///
/// **القطع بالعلامات لا بالأقواس:** أول `(` بعد `allow create` هي قوس
/// `signedIn()` نفسها، فيعيد المستخرج `()` فارغاً. والحدّ الفاصل بين
/// الفرعين هو `allow update:` — وهو ثابت في هذا الملف.
({String create, String update}) usersBranches(String rules) {
  final usersBlock = rules.substring(rules.indexOf('match /users/{userId}'));
  final createStart = usersBlock.indexOf('allow create:');
  final updateStart = usersBlock.indexOf('allow update:');
  final deleteStart = usersBlock.indexOf('allow delete:');
  if (createStart < 0 || updateStart <= createStart || deleteStart <= updateStart) {
    return (create: '', update: '');
  }
  return (
    create: usersBlock.substring(createStart, updateStart),
    update: usersBlock.substring(updateStart, deleteStart),
  );
}

void main() {
  final rules = readSource('firestore.rules');

  // ── ١. إنشاء وثيقة المستخدم لا يرفع الصلاحية ───────────────────────────
  group('users — الإنشاء يفرض قائمة الحقول', () {
    final branches = usersBranches(rules);
    final createBlock = branches.create;
    final updateBlock = branches.update;

    test('فرع الإنشاء يقيّد الحقول بـhasOnly', () {
      expect(
        createBlock.contains('request.resource.data.keys().hasOnly(['),
        isTrue,
        reason:
            'بلا هذا الشرط يستطيع حساب جديد أن يُنشئ وثيقته وفيها '
            "role: 'admin' — فيصير مشرفاً كاملاً في القواعد وفي الوكيل",
      );
    });

    test("الحقول الإدارية ممنوعة صراحةً في الإنشاء", () {
      final fields = fieldsIn(createBlock);
      expect(fields, isNotEmpty);
      for (final forbidden in ['role', 'isAdmin', 'isBanned', 'adminDevices']) {
        expect(
          fields.contains(forbidden),
          isFalse,
          reason: 'الحقل `$forbidden` يُكتب من الخادم أو من مسار المسؤول فقط',
        );
      }
    });

    test('قائمة الإنشاء تطابق قائمة التحديث', () {
      // **الاتساق هو الحارس:** قائمة أضيق تمنع عميلاً شرعياً من أول حفظ
      // (فتبدو الميزة معطّلة بلا سبب)، وقائمة أوسع تفتح باباً أُغلق.
      final updateFields = fieldsIn(updateBlock).toSet();
      final createFields = fieldsIn(createBlock).toSet();
      expect(
        createFields,
        updateFields,
        reason:
            'اختلاف القائمتين يعني إما ثغرة جديدة في الإنشاء أو فشلاً صامتاً '
            'عند أول حفظ للملف الشخصي',
      );
    });

    test('الحقول التي يكتبها العميل فعلاً موجودة في القائمة', () {
      // مصدر الحقيقة: `save` في `user_profile_repository` — وهو
      // `set(..., merge: true)`، أي أنه يُنشئ الوثيقة إن لم توجد.
      final repository = readSource(
        'lib/src/features/auth/data/user_profile_repository.dart',
      );
      const written = [
        'displayName',
        'handle',
        'gender',
        'bio',
        'presence',
        'country',
        'messagePrivacy',
        'roomJoinPrivacy',
        'callPrivacy',
        'invisibleMode',
        'activeRoomId',
        'updatedAt',
        'joinedAt',
      ];
      // v9: email/deviceFingerprint/birthDate لم تعد تُكتب في users/{uid}
      // بل في users/{uid}/private/profile.
      const movedToPrivate = ['email', 'deviceFingerprint', 'birthDate'];
      for (final field in movedToPrivate) {
        expect(fieldsIn(createBlock).contains(field), isFalse,
            reason: '`$field` يجب ألّا يكون في قائمة users العامة');
      }
      final fields = fieldsIn(createBlock).toSet();
      for (final field in written) {
        expect(
          repository.contains("'$field'"),
          isTrue,
          reason: 'الحقل `$field` لم يعد مكتوباً — حدّث الاختبار',
        );
        expect(
          fields.contains(field),
          isTrue,
          reason: 'العميل يكتب `$field` والقاعدة سترفض أول حفظ بصمت',
        );
      }
    });
  });

  // ── ٢. المحظور لا يستولي على الحظر ولا يفكّه عن نفسه ────────────────────
  group('friendships — الحظر لا يُنتزع من صاحبه', () {
    final updateStart = rules.indexOf(
      'allow update: if signedIn() && request.auth.uid in resource.data.participants',
    );
    final updateBlock = rules.substring(updateStart);
    // **المقارنة بعد تسوية المسافات:** الشرط يُكتب على عدّة أسطر، والبحث
    // الحرفي بنصّ متعدّد الأسطر يهترئ بأول إعادة تنسيق. والمسافات ليست
    // جزءاً من المعنى هنا.
    final squashed = updateBlock.replaceAll(RegExp(r'\s+'), ' ');

    test('فرع الحظر يشترط ألّا تكون الوثيقة محظورة بيد غيرك', () {
      expect(updateStart, greaterThan(-1), reason: 'تغيّر رأس فرع التحديث');
      expect(
        squashed.contains(
          "(request.resource.data.status == 'blocked' && "
          'request.resource.data.blockedBy == request.auth.uid && '
          "(!resource.data.keys().hasAll(['blockedBy']) || "
          'resource.data.blockedBy == null || '
          'resource.data.blockedBy == request.auth.uid))',
        ),
        isTrue,
        reason:
            'بدونه يكتب المحظور `blockedBy` باسمه فوق حظر خصمه، ثم يستعمل '
            'فرع `rejected` (الذي يقرأ الحقل نفسه) فيفكّ الحظر عن نفسه',
      );
    });

    test('فكّ الحظر لا يمرّ إلا على حظر فرضه صاحبه', () {
      expect(
        squashed.contains(
          "(resource.data.status == 'blocked' && "
          'resource.data.blockedBy == request.auth.uid && '
          "request.resource.data.status == 'rejected')",
        ),
        isTrue,
        reason: 'هذا هو الشرط الذي كان يُستغل بعد الاستيلاء على blockedBy',
      );
    });
  });
}
