// v9: البريد وتاريخ الميلاد وبصمة الجهاز خرجت من `users/{uid}` (يقرؤها كل
// مسجّل) إلى `users/{uid}/private/profile` (المالك والمشرف وحدهما).
// القواعد نفسها تُختبر بالمحاكي في `tests/room_security/v9_private_test.mjs`؛
// وهنا منطق العميل: الدمج، وما يُكتب وأين.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/auth/data/user_profile_repository.dart';
import 'package:gameplanet/src/shared/models/app_user.dart';

String _methodBody(String source, String signature) {
  final start = source.indexOf(signature);
  if (start < 0) return '';
  final open = source.indexOf('{', source.indexOf(')', start));
  var depth = 0;
  for (var i = open; i < source.length; i++) {
    if (source[i] == '{') depth++;
    if (source[i] == '}') {
      depth--;
      if (depth == 0) return source.substring(open, i + 1);
    }
  }
  return '';
}

void main() {
  final repo =
      File('lib/src/features/auth/data/user_profile_repository.dart').readAsStringSync();

  group('mergePrivate', () {
    test('الخاص يتقدّم على القديم في الوثيقة العامة', () {
      final merged = FirestoreUserProfileRepository.mergePrivate(
        {'displayName': 'a', 'email': 'old@example.com', 'deviceFingerprint': 'old'},
        {'email': 'new@example.com', 'deviceFingerprint': 'fp-new'},
      );
      expect(merged['email'], 'new@example.com');
      expect(merged['deviceFingerprint'], 'fp-new');
      expect(merged['displayName'], 'a');
    });

    test('بلا وثيقة خاصة يبقى القديم احتياطاً (حساب لم يُرحَّل)', () {
      final merged = FirestoreUserProfileRepository.mergePrivate(
        {'email': 'old@example.com'},
        null,
      );
      expect(merged['email'], 'old@example.com');
    });

    test('لا يُنسخ إلى العام حقل خارج الثلاثة', () {
      final merged = FirestoreUserProfileRepository.mergePrivate(
        {'displayName': 'a'},
        {'email': 'x@example.com', 'role': 'admin', 'updatedAt': 1},
      );
      expect(merged.containsKey('role'), isFalse);
      expect(merged.containsKey('updatedAt'), isFalse);
      expect(merged['email'], 'x@example.com');
    });

    test('AppUser.fromData يقرأ الدمج: البريد والبصمة', () {
      final user = AppUser.fromData(
        id: 'u1',
        data: FirestoreUserProfileRepository.mergePrivate(
          {'displayName': 'a', 'handle': 'a1'},
          {'email': 'x@example.com', 'deviceFingerprint': 'fp9'},
        ),
      );
      expect(user.email, 'x@example.com');
      expect(user.deviceFingerprint, 'fp9');
    });

    test('وثيقة عامة بلا بريد ولا بصمة تُقرأ بلا خطأ (ملف لاعب آخر)', () {
      final user = AppUser.fromData(id: 'u2', data: {'displayName': 'b', 'handle': 'b1'});
      expect(user.email, '');
      expect(user.deviceFingerprint, isNull);
    });
  });

  group('ما يُكتب وأين', () {
    test('save: وثيقة users لا تحمل email ولا deviceFingerprint ولا birthDate', () {
      final body = _methodBody(repo.substring(repo.lastIndexOf('Future<void> save(AppUser user) async')), 'Future<void> save(AppUser user)');
      final usersSet = body.substring(
        body.indexOf("batch.set(_firestore.collection('users')"),
        body.indexOf('batch.set(_privateRef'),
      );
      expect(usersSet.contains("'email'"), isFalse);
      expect(usersSet.contains("'deviceFingerprint'"), isFalse);
      expect(usersSet.contains("'birthDate'"), isFalse);
    });

    test('save: البريد يُكتب في الوثيقة الخاصة ضمن الدفعة نفسها', () {
      final body = _methodBody(repo.substring(repo.lastIndexOf('Future<void> save(AppUser user) async')), 'Future<void> save(AppUser user)');
      expect(body.contains('batch.set(_privateRef(user.id)'), isTrue);
      expect(body.contains('await batch.commit()'), isTrue);
      final priv = body.substring(body.indexOf('batch.set(_privateRef'));
      expect(priv.contains("'email'"), isTrue);
    });

    test('setDeviceFingerprint يكتب في الوثيقة الخاصة لا في users', () {
      final body = _methodBody(repo, 'Future<void> setDeviceFingerprint(String userId, String fingerprint)');
      // أول تعريف هو الواجهة/الذاكرة؛ نأخذ تعريف Firestore (الأخير).
      final last = repo.lastIndexOf('Future<void> setDeviceFingerprint(String userId, String fingerprint) async');
      final fsBody = _methodBody(repo.substring(last), 'Future<void> setDeviceFingerprint(');
      expect(fsBody.contains('_privateRef(userId)'), isTrue);
      expect(fsBody.contains("collection('users').doc(userId).set"), isFalse);
      expect(body, isNotNull);
    });

    test('الوثيقة الخاصة تُقرأ لصاحبها فقط (لا محاولة قراءة وثيقة غيره)', () {
      expect(repo.contains('_isSelf(userId) ? await _readPrivate(userId) : null'), isTrue);
      expect(repo.contains('if (!privateLoaded && _isSelf(userId))'), isTrue);
    });

    test('المشرف يجلب الخاص بـcollectionGroup(private) مرة لا لكل تغيير', () {
      expect(repo.contains("collectionGroup('private')"), isTrue);
      expect(repo.contains('hasUnknown && stale'), isTrue);
    });

    test('AppUser.toData لا يحمل email ولا deviceFingerprint', () {
      final user = AppUser(
        id: 'u',
        email: 'x@example.com',
        displayName: 'n',
        handle: 'h',
        gender: Gender.preferNotToSay,
        bio: '',
        presence: Presence.online,
        deviceFingerprint: 'fp',
      );
      final data = user.toData();
      expect(data.containsKey('email'), isFalse);
      expect(data.containsKey('deviceFingerprint'), isFalse);
      expect(data.containsKey('birthDate'), isFalse);
    });
  });

  group('قواعد Firestore (قراءة المصدر)', () {
    final rules = File('firestore.rules').readAsStringSync();
    test('قاعدة private موجودة وتقصر القراءة على المالك والمشرف', () {
      expect(rules.contains('match /private/{docId}'), isTrue);
      expect(
        rules.contains('allow get: if signedIn() && (request.auth.uid == userId || isAdmin());'),
        isTrue,
      );
    });
    test('لا مسار بريد مشرف في القواعد بعد المرحلة الأمنية الأولى', () {
      // الإشراف بحقل role وحده؛ أي عودة لقائمة بريد أو شرط email_verified
      // في isAdmin تعني إعادة فتح المسار التمهيدي المحذوف.
      expect(rules.contains('email_verified'), isFalse);
      expect(rules.contains("data.role == 'admin'"), isTrue);
    });
  });
}
