import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/shared/models/room_join_request.dart';

String _readSrcWithParts(String path) {
  final main = File(path).readAsStringSync();
  final dir = path.substring(0, path.lastIndexOf('/') + 1);
  final buf = StringBuffer(main);
  for (final m in RegExp("^part '([^']+)';", multiLine: true).allMatches(main)) {
    buf
      ..writeln()
      ..write(File(dir + m.group(1)!).readAsStringSync());
  }
  return buf.toString();
}

/// عقد إعلان الدقّ على باب الغرفة.
///
/// **المطلوب من المنتج (محدَّث):**
///
/// * **صوت الطرق يُسمع لكل من في الغرفة** — الغرفة مكان صوتي، ومن فيها يستحقّ
///   أن يعرف أن حركة تحدث على الباب.
/// * **والكلام بالاسم للمالك وحده**، وكذلك زرّ «هناك أحد يدق». من لا يملك فتح
///   الباب لا يُنادى إلى فعل لا يستطيعه: كان الزرّ يظهر للجميع و`onPressed`
///   فيه `null` لغير المالك — أي دعوة معطّلة.
///
/// **وهذا الملف كان يحرس عكس ذلك.** النسخة السابقة منه كانت تحرس أن المراقبة
/// **ليست** محصورة بالمالك، وأن الإعلان يسمّي الداقّ للجميع. وذلك كان صحيحاً
/// لمطلب قديم، ثم تغيّر المطلب فصار الفحص يثبّت السلوك الذي نُريد إزالته:
/// اختبارٌ يمنع الإصلاح. ولذلك أُعيد كتابته على المطلب الجديد.
///
/// **وما بقي محروساً كما كان:** الصوت لا يُحجب، وتسمية الداقّ تصل المالك،
/// والحدث يُسجَّل باسمه، وأول قراءة لا تُعلن دقّات سبقت انضمامنا.
void main() {
  const knockKeys = <String>[
    '{name} يدق الباب.',
    'هناك {count} أشخاص يدقون الباب.',
    'اضغط زر هناك أحد يدق لمراجعة الطلب.',
    'غادر الداقّ الباب.',
    'هناك أحد يدق: {count}. اضغط لفتح الباب.',
    'فتح الباب من صلاحيات مالك الغرفة وحده.',
    '{name} يدق الباب. فتح الباب من صلاحيات مالك الغرفة وحده.',
  ];

  Set<String> placeholders(String text) => RegExp(r'\{(\w+)\}')
      .allMatches(text)
      .map((m) => m.group(1)!)
      .toSet();

  group('الترجمة', () {
    test('كل مفتاح مترجم في en/fr/es ولا يسقط إلى العربية', () {
      for (final code in ['en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(code);
        for (final key in knockKeys) {
          final value = strings.text(key);
          expect(
            value,
            isNot(equals(key)),
            reason: 'المفتاح «$key» يسقط إلى العربية في اللغة $code',
          );
          expect(value.trim(), isNotEmpty);
        }
      }
    });

    test('كل مفتاح يحفظ نفس {placeholders} في اللغات الثلاث', () {
      for (final key in knockKeys) {
        final expected = placeholders(key);
        for (final code in ['en', 'fr', 'es']) {
          final value = AppStrings.forLanguageCode(code).text(key);
          expect(
            placeholders(value),
            equals(expected),
            reason: 'اللغة $code لا تحفظ متغيّرات «$key»: $value',
          );
        }
      }
    });

    test('اسم الداقّ يُستبدل فعلاً بلا بقايا أقواس', () {
      for (final code in ['ar', 'en', 'fr', 'es']) {
        final text = AppStrings.forLanguageCode(code)
            .text('{name} يدق الباب.', {'name': 'سالم'});
        expect(text.contains('{name}'), isFalse, reason: 'لغة $code: متغيّر غير مستبدل');
        expect(text.contains('سالم'), isTrue, reason: 'لغة $code: الاسم غائب عن الإعلان');
      }
    });

    test('عدد الداقّين يُستبدل رقماً في الأربع لغات', () {
      for (final code in ['ar', 'en', 'fr', 'es']) {
        final text = AppStrings.forLanguageCode(code)
            .text('هناك {count} أشخاص يدقون الباب.', {'count': '3'});
        expect(text.contains('3'), isTrue, reason: 'لغة $code: العدد غائب');
        expect(text.contains('{count}'), isFalse, reason: 'لغة $code: متغيّر غير مستبدل');
      }
    });
  });

  group('الكود', () {
    final controller = File(
      'lib/src/features/rooms/application/active_room_controller.dart',
    ).readAsStringSync();
    // حوارات الغرفة مكتبة بأجزاء: العامة في dialogs والأشخاص في people
    // (فصل المرحلة الثانية)، والعقد يقرأ الاثنين معاً.
    final dialogs =
        File(
          'lib/src/features/rooms/presentation/room_detail/room_detail_dialogs.dart',
        ).readAsStringSync() +
        File(
          'lib/src/features/rooms/presentation/room_detail/room_detail_people.dart',
        ).readAsStringSync();
    final repository = _readSrcWithParts('lib/src/features/rooms/data/firestore_rooms_repository.dart');

    test('الصوت للجميع والاسم للمالك — الفصل قائم لا محذوف', () {
      // المراقبة تُنادى للجميع (لا شرط isOwner عند النداء)…
      expect(
        controller.contains('if (room.isOwner(currentUserId)) {\n        final requests'),
        isFalse,
        reason: 'حجب المراقبة عن غير المالك يُسكته ولا يجعله يسمع الطرق',
      );
      // … لكن الدور يُمرَّر إليها لتفرّق بين الصوت والكلام.
      expect(
        RegExp(r'_trackJoinRequests\(requests,\s*currentUserId\)').hasMatch(controller),
        isTrue,
        reason: 'الدور لازم ليعرف المُعلن أيّهما: الصوت للجميع والاسم للمالك',
      );
      // وصوت الطرق **قبل** حارس المالك — وإلا سُكِت غير المالك.
      expect(
        controller.contains('await ref.read(audioFeedbackProvider).play(AppSound.doorKnock)'),
        isTrue,
        reason: 'صوت الطرق شرط لسماع الحاضرين، فلا يسقط مع حجب الأسماء',
      );
      expect(
        RegExp(r'if \(announceNames\) \{').hasMatch(controller),
        isTrue,
        reason: 'الإعلان بالاسم مشروط بالدور، والصوت خارجه',
      );
    });

    test('زرّ «هناك أحد يدق» للمالك وحده لا لكل الحاضرين', () {
      final screen = File(
        'lib/src/features/rooms/presentation/room_detail_screen.dart',
      ).readAsStringSync();
      // كان يُمرَّر للجميع، فيرى كل حاضر زرّاً لا يملك فتحه.
      expect(
        screen.contains('pendingRequestCount: isOwner ? pendingRequests.length : 0'),
        isTrue,
        reason: 'العدّ لغير المالك يُنتج زرّاً معطّلاً على شاشة من لا يملك الفتح',
      );
    });

    test('خبر الباب (دقّ وتراجع) لا يُنطَق لغير المالك', () {
      expect(
        RegExp(r'if \(isDoorNews && !_isCurrentUserOwner\(currentUserId\)\) return;')
            .hasMatch(controller),
        isTrue,
        reason: 'أخبار الباب دعوة إلى فعل يملكه المالك وحده',
      );
      // **والاستثناء مقصود ومحدود:** بقية أحداث الإشراف (طرد، حظر، نقل ملكية،
      // تغيير خصوصية) تخصّ الغرفة كلها ولا تُحجب.
      expect(
        controller.contains('RoomModerationEventType.joinRequestKnocked ||'),
        isTrue,
      );
      expect(
        controller.contains('RoomModerationEventType.joinRequestWithdrawn;'),
        isTrue,
      );
    });

    test('الإعلان يسمّي الداقّ من اسم الطلب لا بصيغة مبهمة', () {
      expect(controller.contains("'{name} يدق الباب.'"), isTrue);
      expect(controller.contains('request.displayName'), isTrue);
    });

    test('الدقّ يُسجَّل حدثاً على وثيقة الغرفة باسم الداقّ', () {
      expect(repository.contains('RoomModerationEventType.joinRequestKnocked'), isTrue);
      expect(repository.contains("details: {'name': user.displayName}"), isTrue);
    });

    test('التراجع يُسجَّل حدثاً ويُسحب الطلب فعلاً في الخادم', () {
      // **`joinRequestWithdrawn` كان معرَّفاً في النموذج ومُعالَجاً في الواجهة
      // ولا يُكتب في أي موضع** — ميزة مصمَّمة غير موصولة. فكان المالك يرى
      // «هناك أحد يدق» على بابٍ خالٍ حتى تنتهي المهلة.
      expect(
        repository.contains('RoomModerationEventType.joinRequestWithdrawn'),
        isTrue,
        reason: 'بلا كتابة الحدث يبقى الزر في شاشة المالك بعد تراجع الداقّ',
      );
      expect(
        repository.contains('Future<void> withdrawJoinRequest('),
        isTrue,
        reason: 'السحب يجب أن يكون دالة حقيقية لا إغلاقاً محلياً',
      );
      expect(
        repository.contains('RoomJoinRequestStatus.cancelled.name'),
        isTrue,
        reason: 'الغياب لا يحمل سبباً: الحالة تُكتب صراحةً',
      );
    });

    test('الطلب المسحوب يسقط من قائمة المالك في النسختين', () {
      // نسختان للتنفيذ (Firestore وذاكرة)، وكانتا تختلفان: الذاكرية تفلتر
      // `!isExpired` وحدها فلا تُسقط المسحوب ولا المقبول ولا المرفوض.
      expect(
        RegExp(r'isActionable').allMatches(repository).length,
        greaterThanOrEqualTo(2),
        reason: 'الفلتر المشترك يجب أن يُستعمل في النسختين',
      );
    });

    test('أول قراءة للطلبات لا تُعلن دقّات سبقت انضمامنا', () {
      // الحارس: `if (previousIds == null) { return; }` قبل أي إعلان، وإلا سمع
      // الداخل الجديد كل الطلبات القديمة كأنها دقّت الآن.
      expect(
        RegExp(r'if \(previousIds == null\) \{[\s\S]{0,120}?return;')
            .hasMatch(controller),
        isTrue,
        reason: 'الداخل الجديد سيسمع طلبات قديمة كأنها جديدة',
      );
    });

    test('ورقة الطلبات تعرف دور المستخدم فلا تفتح لغير المالك', () {
      expect(dialogs.contains('bool canOpen = false'), isTrue);
      expect(dialogs.contains('canOpen: isOwner'), isTrue);
      // من لا يملك الفتح يسمع السبب صراحةً بدل زرّ مسدود صامت.
      expect(dialogs.contains('فتح الباب من صلاحيات مالك الغرفة وحده.'), isTrue);
    });

    test('لا حدّ لعدد أعضاء الغرفة', () {
      for (final term in ['maxMembers', 'memberLimit', 'capacity']) {
        expect(
          repository.contains(term),
          isFalse,
          reason: 'عُثر على قيد عدد أعضاء «$term» والغرف يجب أن تبقى بلا حد',
        );
      }
    });
  });

  group('سلوك النموذج فعلاً — لا نصّ المصدر', () {
    /// **لماذا قسم سلوكي؟** ما قبله يقرأ الملفات، وهو يثبت البنية لا القرار.
    /// وهذه الحالات الثلاث هي ما شكا منه المستخدم بالضبط، فتُختبر على النموذج
    /// نفسه: أيّهما يستحقّ زرّ «افتح الباب» وأيّهما يسقط.
    RoomJoinRequest request({
      RoomJoinRequestStatus status = RoomJoinRequestStatus.pending,
      DateTime? requestedAt,
    }) => RoomJoinRequest(
      roomId: 'room-1',
      userId: 'knocker-1',
      displayName: 'طارق الباب',
      handle: 'knocker',
      status: status,
      requestedAt: requestedAt ?? DateTime.now().toUtc(),
    );

    test('الطلب المنتظر حديثاً يستحقّ فتحاً — الزر يظهر للمالك', () {
      expect(request().isActionable, isTrue);
    });

    test('**طلب مسحوب يسقط فوراً** — وهو عطل «بقي قليلاً ثم خرج»', () {
      // كان السحب يُغلق النافذة محلياً فقط، فيبقى الطلب `pending` في الخادم
      // حتى تنتهي المهلة، ويرى المالك زرّ «هناك أحد يدق» على بابٍ خالٍ.
      final cancelled = request(status: RoomJoinRequestStatus.cancelled);
      expect(
        cancelled.isActionable,
        isFalse,
        reason: 'المسحوب يجب ألّا يُنتج زرّاً ولا قائمة انتظار',
      );
      expect(cancelled.isClosed, isTrue);
    });

    test('المقبول والمرفوض لا يُعرضان كطلب قائم', () {
      for (final status in [
        RoomJoinRequestStatus.accepted,
        RoomJoinRequestStatus.rejected,
      ]) {
        expect(
          request(status: status).isActionable,
          isFalse,
          reason: '$status حُكم فيه فلا يُعاد إلى المالك كأنه ينتظر',
        );
      }
    });

    test('الطلب المنتهي مهلةً يسقط ولو بقي pending في الخادم', () {
      final stale = request(
        requestedAt: DateTime.now().toUtc().subtract(const Duration(minutes: 3)),
      );
      expect(stale.isExpired, isTrue);
      expect(
        stale.isActionable,
        isFalse,
        reason: 'المهلة تسدّ الباب، والمهلة أطول من أن ينتظرها المالك للتنظيف',
      );
      expect(stale.isClosed, isTrue);
    });

    test('سقوط المسحوب والمُهلة في `isClosed` معاً', () {
      // نهايتان مختلفتان في السبب، وواحدة في الأثر: لا شخص على الباب.
      expect(request(status: RoomJoinRequestStatus.cancelled).isClosed, isTrue);
      expect(
        request(
          requestedAt: DateTime.now().toUtc().subtract(
            const Duration(minutes: 5),
          ),
        ).isClosed,
        isTrue,
      );
      expect(request().isClosed, isFalse, reason: 'داقٌّ حقيقي على الباب');
    });
  });

  group('سياسة كلمة المرور', () {
    final worker = File('agora_token_worker/src/password_rooms.js').readAsStringSync();

    test('ثلاث محاولات كل ثماني دقائق', () {
      expect(worker.contains('const MAX_FAILED_ATTEMPTS = 3;'), isTrue);
      expect(
        RegExp(r'const ATTEMPT_WINDOW_MS = 8 \* 60 \* 1000;').hasMatch(worker),
        isTrue,
      );
    });

    test('العدّاد مربوط بالمستخدم أيضاً لا بالشبكة وحدها', () {
      expect(worker.contains('user:\${userId}'), isTrue);
    });

    test('الرسائل المعروضة للاعب تطابق السياسة (ثلاث/ثماني)', () {
      for (final code in ['ar', 'en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(code);
        final message = strings.text(
          'بلغت الحد الأقصى: ثلاث محاولات خلال ثماني دقائق. انتظر ثم حاول لاحقاً.',
        );
        expect(message.trim(), isNotEmpty);
        expect(message, isNot(contains('{')), reason: 'لغة $code: متغيّر غير مستبدل');
      }
    });
  });
}
