import 'package:flutter_test/flutter_test.dart';

import 'package:gameplanet/src/core/rooms/room_password_client.dart';

// ---------------------------------------------------------------------------
// عقد حدّ محاولات كلمة المرور — وجه العميل.
//
// الخادم يفصل بين سببين للرفض، ولكل سبب رسالة مختلفة للاعب:
//   `password_attempt_limit` → «أنت» تجاوزتَ حدّك (٣ محاولات كل ٨ دقائق).
//   `room_attempt_limit`     → «الغرفة» مزدحمة بمحاولات كثيرة (سقف ٣٠).
// خلطهما يعني أن نقول للاعب «تجاوزتَ الحدّ» وهو لم يجرّب أصلاً — إساءة اتهام
// لا مجرد رسالة خاطئة. هذه الاختبارات تمنع عودة الخلط.
//
// الدالة المختبَرة خالصة (`mapPasswordRoomJoinStatus`) كي لا يحتاج الفحص إلى
// شبكة ولا إلى FirebaseAuth، ويبقى الاختبار سريعاً وحتمياً.
// ---------------------------------------------------------------------------

void main() {
  group('تحويل رموز الانضمام إلى حالات', () {
    test('النجاح و«عضو أصلاً» كلاهما joined', () {
      expect(mapPasswordRoomJoinStatus('joined'), PasswordRoomJoinStatus.joined);
      expect(
        mapPasswordRoomJoinStatus('alreadyMember'),
        PasswordRoomJoinStatus.joined,
        reason: 'من كان في الغرفة فعلاً لا يُطرد من دخولها بحجة أنه فيها',
      );
    });

    test('كلمة المرور الخاطئة حالة مستقلة', () {
      expect(
        mapPasswordRoomJoinStatus('incorrect_password'),
        PasswordRoomJoinStatus.incorrectPassword,
      );
    });

    test('نفاد حدّ اللاعب → attemptLimit (رسالة: أنت تجاوزتَ حدّك)', () {
      expect(
        mapPasswordRoomJoinStatus('password_attempt_limit'),
        PasswordRoomJoinStatus.attemptLimit,
      );
    });

    test('نفاد سقف الغرفة → roomAttemptLimit (لا يُتّهم اللاعب)', () {
      final status = mapPasswordRoomJoinStatus('room_attempt_limit');
      expect(status, PasswordRoomJoinStatus.roomAttemptLimit);
      expect(
        status == PasswordRoomJoinStatus.attemptLimit,
        isFalse,
        reason: 'خلط السببين يجعل الرسالة تتّهم اللاعب بما لم يفعله',
      );
    });

    test('الحجب والطرد والصداقة والعدم حالات مميّزة', () {
      expect(mapPasswordRoomJoinStatus('blockedByOwner'), PasswordRoomJoinStatus.blocked);
      expect(mapPasswordRoomJoinStatus('blocked'), PasswordRoomJoinStatus.blocked);
      expect(mapPasswordRoomJoinStatus('banned'), PasswordRoomJoinStatus.banned);
      expect(
        mapPasswordRoomJoinStatus('ownerFriendsOnly'),
        PasswordRoomJoinStatus.ownerFriendsOnly,
      );
      expect(mapPasswordRoomJoinStatus('notFound'), PasswordRoomJoinStatus.notFound);
      expect(mapPasswordRoomJoinStatus('room_full'), PasswordRoomJoinStatus.roomFull);
    });

    test('رمز مجهول أو غائب يسقط إلى unavailable لا إلى نجاح', () {
      expect(mapPasswordRoomJoinStatus(null), PasswordRoomJoinStatus.unavailable);
      expect(
        mapPasswordRoomJoinStatus('something_new_in_the_future'),
        PasswordRoomJoinStatus.unavailable,
        reason: 'الافتراض يجب أن يكون الرفض لا القبول',
      );
    });
  });

  group('أسباب الرفض لا تتصادم', () {
    test('الرموز الثلاثة تنتج ثلاث حالات مختلفة', () {
      final mapped = {
        'incorrect_password': mapPasswordRoomJoinStatus('incorrect_password'),
        'password_attempt_limit': mapPasswordRoomJoinStatus('password_attempt_limit'),
        'room_attempt_limit': mapPasswordRoomJoinStatus('room_attempt_limit'),
      };
      expect(
        mapped.values.toSet().length,
        3,
        reason: 'تكرار حالة واحدة لسببين يعني أن رسالة ستصل في غير موضعها',
      );
    });
  });
}
