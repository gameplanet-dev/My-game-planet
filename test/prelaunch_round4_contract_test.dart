// عقد «الدفعة العاشرة» — عشرون ثغرة أُغلقت قبل الإطلاق.
//
// **لماذا هذا الملف موجود؟**
//
// كل بند هنا كان عطلاً **صامتاً**: لا استثناء ولا سجلّ ولا اختبار أحمر — فقط
// ميزة لا تعمل، أو تعمل في اتجاه واحد. ولهذا لا يكفي أن تُصلَح مرة: لا شيء
// يمنع عودتها إن أُعيد بناء الدالة التي تحملها.
//
// **وطريقة الفحص مقصودة:** تُقرأ **البنية** التي تحمل السلوك (أي دالّة تنادي
// ماذا، وأي حقل يُمرَّر، وأي شرط يُفحص) لا القيمة الحرفية. فإعادة تسمية متغيّر
// لا تُسقط الاختبار، وإعادة بناء العطل تُسقطه.
//
// **وما لا يُقرأ هنا يُقرأ في موضعه:** سلوك الخادم الحقيقي (كتابة السجل،
// وطرد العضو، وتبديل الصلاحية) مغطّى في `agora_token_worker/test/`، وهذا
// الملف يحرس **الربط** بين الطبقات: أن الطبقة العليا تنادي الطبقة السفلى فعلاً.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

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

/// جسم دالّة بمطابقة الأقواس — **لا ذيل الملف، ولا تصريحاً مجرّداً**.
///
/// ثلاث دقائق لازمة هنا، وكلها أخطاء وقعت فعلاً في هذا الملف:
///
/// 1. **قراءة «من رمز الدالّة إلى نهاية الملف»** تُدخل كل ما بعدها في الفحص،
///    فأي دالّة تالية تُسقط فحصاً على ملف سليم.
/// 2. **أول `{` بعد الاسم ليس دائماً جسم الدالة:** `signOut({bool banned})`
///    و`_roomFromData({required …})` معاملاتهما داخل أقواس معقوفة، فالبحث عن
///    `{` يلتقط قوس المعاملات ويقيس عمقاً خاطئاً. لا بدّ من مطابقة `)` أولاً.
/// 3. **التصريح المجرّد في الواجهة يسبق التنفيذ** (`Future<Room?> getRoom(…)؛`
///    في `RoomsRepository` ثم تنفيذه في `FirestoreRoomsRepository`)، فالبحث عن
///    أول تطابق يقع على تصريح بلا جسم. ولذلك يُعاد البحث عند الفشل.
///
/// والتعليقات تُتخطّى: قوس `{` داخل تعليق عربي يُفسد العمق بلا سبب.
String _body(String source, String signature) {
  var from = 0;
  while (from < source.length) {
    final start = source.indexOf(signature, from);
    if (start < 0) return '';
    from = start + signature.length;

    final open = source.indexOf('(', start);
    if (open < 0) return '';
    // مطابقة قوسَي المعاملات — تتجاوز `{…}` و`[…]` و`()` المتداخلة.
    var depth = 0;
    var i = open;
    for (; i < source.length; i++) {
      final c = source[i];
      if (c == '(') depth++;
      if (c == ')') {
        depth--;
        if (depth == 0) break;
      }
    }
    if (i >= source.length) return '';
    // بعد المعاملات: `{` مباشرة، أو `async {`، أو `;` (تصريح مجرّد).
    var j = i + 1;
    while (j < source.length && source[j].trim().isEmpty) {
      j++;
    }
    if (source.startsWith('async', j)) {
      j += 5;
      while (j < source.length && source[j].trim().isEmpty) {
        j++;
      }
    }
    if (j >= source.length || source[j] != '{') continue; // تصريح مجرّد

    var brace = 0;
    var quote = '';
    var lineComment = false;
    for (var k = j; k < source.length; k++) {
      final c = source[k];
      if (lineComment) {
        if (c == '\n') lineComment = false;
        continue;
      }
      if (quote.isNotEmpty) {
        if (c == r'\') {
          k++;
          continue;
        }
        if (c == quote) quote = '';
        continue;
      }
      if (c == '/' && k + 1 < source.length && source[k + 1] == '/') {
        lineComment = true;
        k++;
        continue;
      }
      if (c == "'" || c == '"' || c == '`') {
        quote = c;
        continue;
      }
      if (c == '{') brace++;
      if (c == '}') {
        brace--;
        if (brace == 0) return source.substring(j, k + 1);
      }
    }
    return source.substring(j);
  }
  return '';
}

/// يحذف سطور التعليق الكاملة.
///
/// **لازم هنا لا تجميلاً:** الشرح يوثّق ما حُذف بذكر الشيفرة المحذوفة نفسها —
/// «كان هنا `Navigator.of(context).pop()`». فالفحص النصّي الخام يجد النداء
/// **في التعليق** فيظنّ العطل قائماً. والفحص يخصّ الشيفرة المنفَّذة وحدها.
String _withoutCommentLines(String source) => source
    .split('\n')
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

void main() {
  const repo = 'lib/src/features/rooms/data/firestore_rooms_repository.dart';
  const agora = 'lib/src/core/voice/agora_voice_service.dart';
  const voiceRoom = 'lib/src/features/rooms/application/voice_room_controller.dart';
  const presenceJs = 'agora_token_worker/src/room_presence.js';
  const permissionsJs = 'agora_token_worker/src/game_permissions.js';
  const goalballJs = 'agora_token_worker/src/goalball_match.js';
  const ninetyNineJs = 'agora_token_worker/src/ninety_nine_match.js';
  const darkIslandJs =
      'agora_token_worker/src/imported_games/dark-island/match.js';
  const cogJs =
      'agora_token_worker/src/imported_games/clash-of-geniuses/match.js';
  const rpsJs =
      'agora_token_worker/src/imported_games/rock-paper-scissors/match.js';
  // شاشة الغرفة بأجزائها كلها (dialogs + people بعد فصل المرحلة الثانية):
  // _readSrcWithParts يجمع الأجزاء، فالعقود تقرأ المكتبة كاملة كما كانت.
  const dialogs =
      'lib/src/features/rooms/presentation/room_detail_screen.dart';
  const goalballPanel =
      'lib/src/features/rooms/presentation/room_detail/room_detail_goalball.dart';
  const ninetyNinePanel =
      'lib/src/features/rooms/presentation/room_detail/room_detail_ninety_nine.dart';
  const moderation =
      'lib/src/features/rooms/presentation/room_moderation_screen.dart';
  const phoneDialog =
      'lib/src/features/rooms/presentation/room_detail/phone_audio_share_dialog.dart';
  const scaffold = 'lib/src/shared/widgets/gameplanet_scaffold.dart';
  const roomSwitch = 'lib/src/features/rooms/application/room_switch.dart';
  const presenceUi =
      'lib/src/features/rooms/presentation/room_detail/room_detail_presence.dart';
  const session = 'lib/src/features/auth/application/session_controller.dart';
  const app = 'lib/src/app/gameplanet_app.dart';
  const rpsPanel =
      'lib/src/features/games/imported/rock-paper-scissors/game_panel.dart';

  late Map<String, String> src;

  setUpAll(() {
    const paths = [
      repo,
      agora,
      voiceRoom,
      presenceJs,
      permissionsJs,
      goalballJs,
      ninetyNineJs,
      darkIslandJs,
      cogJs,
      rpsJs,
      dialogs,
      goalballPanel,
      ninetyNinePanel,
      moderation,
      phoneDialog,
      scaffold,
      roomSwitch,
      presenceUi,
      session,
      app,
      rpsPanel,
    ];
    src = {for (final path in paths) path: _readSrcWithParts(path)};
  });

  // ── ١–٣: بناء الغرفة من الوثيقة لا يُسقط حقلاً ────────────────────────────
  //
  // **العطل الأم:** `_roomFromData` تبني `Room` يدوياً، و`Room.fromData` تفعل
  // الشيء نفسه. فكل حقل جديد يُضاف إلى النموذج يُضاف إلى إحداهما ويُنسى في
  // الأخرى — **بلا خطأ ترجمة**، لأن الحقل اختياري. وثلاث ميزات كاملة ماتت
  // بهذا: إدارة المباريات، ومشاركة صوت الهاتف، وإعلان المالك الجديد.
  group('١–٣ بناء الغرفة من الوثيقة', () {
    test('الحقول الثلاثة التي كانت تُسقَط تُمرَّر الآن', () {
      final body = _body(src[repo]!, 'Room _roomFromData(');
      expect(body, isNotEmpty, reason: 'الدالّة غابت أو غُيّر اسمها');
      for (final field in [
        'gameManagerId',
        'phoneAudioSharerId',
        'phoneAudioRequest',
      ]) {
        expect(
          body.contains('$field: $field'),
          isTrue,
          reason:
              'الحقل `$field` لا يُمرَّر إلى `Room(...)` — والميزة المرتبطة به '
              'تعمل في النموذج ولا تصل من الوثيقة أبداً',
        );
        expect(
          body.contains("data['$field']"),
          isTrue,
          reason: 'الحقل `$field` لا يُقرأ من الوثيقة أصلاً',
        );
      }
    });

    test('حدث الإشراف يُبنى بـ`fromData` لا يدوياً', () {
      final body = _body(src[repo]!, 'Room _roomFromData(');
      expect(
        body.contains('RoomModerationEvent.fromData'),
        isTrue,
        reason:
            'بُني الحدث يدوياً فسقط `details` — ومنه اسم المالك الجديد، فلا '
            'يُعلَن انتقال الملكية أبداً',
      );
    });
  });

  // ── ٤: نافذة صوت الهاتف تبقى مفتوحة ──────────────────────────────────────
  group('٤ مشاركة صوت الهاتف', () {
    test('النافذة لا تُغلق نفسها بعد بدء المشاركة', () {
      final source = _withoutCommentLines(src[phoneDialog]!);
      // نقطة البدء الناجح: هي الموضع الذي صار فيه الحوار «مشاركاً».
      final startBranch = source.indexOf('_isSharing = true');
      expect(
        startBranch,
        isNonNegative,
        reason: 'لا موضع يعلن نجاح البدء — الفحص بلا معنى',
      );
      expect(
        source.indexOf('Navigator.of(context).pop()', startBranch),
        -1,
        reason:
            'النافذة تُغلق بعد البدء، فيصير شريط مستوى الصوت غير قابل للوصول — '
            'والمشاركة تعمل بلا تحكّم',
      );
    });

    test('بلاطة الإجراءات تفتح النافذة حتى أثناء المشاركة', () {
      final body = _body(
        src[dialogs]!,
        'List<Widget> _buildPhoneAudioSharingTiles(',
      );
      expect(body, isNotEmpty, reason: 'بلاطة صوت الهاتف غابت');
      expect(
        body.contains('PhoneAudioShareDialog'),
        isTrue,
        reason: 'لا مسار من الإجراءات إلى نافذة مشاركة صوت الهاتف',
      );
      expect(
        body.contains('isOwnerBlocked && !isPhoneSharing'),
        isTrue,
        reason:
            'الشرط يمنع فتح النافذة أثناء المشاركة، فيبقى إيقافها أو تعديل '
            'مستواها متعذّراً',
      );
    });
  });

  // ── ٥ و٧: مغادرة الغرفة تُنظّف المحرّك لا الراية ──────────────────────────
  group('٥ و٧ تنظيف محرّك الصوت عند المغادرة', () {
    test('التقاط صوت الهاتف يُوقف فعلاً قبل مغادرة القناة', () {
      final body = _body(src[agora]!, 'Future<void> leave() async');
      expect(body, isNotEmpty);
      final rollback = body.indexOf('_rollbackPhoneAudioSharing()');
      final leaveChannel = body.indexOf('leaveChannel()');
      expect(
        rollback,
        isNonNegative,
        reason: 'الراية تُصفَّر وحدها — و`MediaProjection` يبقى يلتقط',
      );
      expect(
        leaveChannel,
        isNonNegative,
        reason: 'مغادرة القناة غابت — الفحص بلا معنى',
      );
      expect(
        rollback,
        lessThan(leaveChannel),
        reason: 'بعد `leaveChannel` لا يبقى ما يُوقف عليه الالتقاط',
      );
    });

    test('مواضع المتحدثين تُمسح من المحرّك قبل تفريغ الجدول', () {
      final body = _body(src[agora]!, 'Future<void> leave() async');
      expect(
        body.contains('clearRemotePositions'),
        isTrue,
        reason:
            'الجدول المحلي يُفرَّغ والمحرّك يحتفظ بمواضع من غادروا — فاللاعب '
            'التالي يرث جهة سلفه',
      );
    });

    test('`resetEngine` يُصفّر المحرّك بعد التراجع لا قبله', () {
      // **نافذة نصّية حول الدالّة لا جسمها:** التراجع مذكور في تعليق طويل
      // داخل `resetEngine` نفسه، وجسم الدالّة يُقرأ هشّاً. والترتيب هو
      // المسألة: أيّهما يقع أولاً في هذه النافذة.
      final source = src[agora]!;
      final start = source.indexOf('resetEngine() async');
      expect(start, isNonNegative, reason: '`resetEngine` غابت');
      final region = source.substring(start, (start + 4000).clamp(0, source.length));
      final rollback = region.indexOf('_rollbackPhoneAudioSharing()');
      final clear = region.indexOf('_engine = null');
      expect(rollback, isNonNegative, reason: 'لا تراجع في `resetEngine`');
      expect(clear, isNonNegative, reason: 'لا تصفير للمحرّك');
      expect(
        clear,
        greaterThan(rollback),
        reason:
            'المحرّك يُصفَّر قبل التراجع، فيصير التراجع على محرّك ميت — أي '
            'أن الالتقاط لا يُوقف',
      );
    });
  });

  // ── ٦: الإسكات الشخصي يصل إلى الواجهة ────────────────────────────────────
  group('٦ حالة الإسكات الشخصي', () {
    test('كل بناء لحالة الغرفة يحمل قائمة المُسكتين', () {
      // **العدّ على البناءات الحقيقية لا على أي ذكر:** `personalMutedUserIds`
      // يظهر في تعريف الحقل وفي `copyWith` أيضاً، فعدّ الذكر كله يمرّ حتى لو
      // سقط من بناء واحد. والمصدر الوحيد للقائمة هو `_voiceService`، فعدّ
      // نسبةِ الإسناد إليه يساوي عدد مواضع البناء التي مرّرتها.
      final constructions = 'personalMutedUserIds: _voiceService.personalMutedUids'
          .allMatches(src[voiceRoom]!)
          .length;
      expect(
        constructions,
        3,
        reason:
            'بناءٌ من الثلاثة (connect · joined · failed) يسقط القائمة — '
            'والواجهة تقرأ مجموعة فارغة فتُظهر «إسكات» لعضو مُسكت أصلاً',
      );
    });

    test('قطع الاتصال يُلغي الإسكات الشخصي ويردّ المستويات', () {
      final service = _body(src[agora]!, 'Future<void> clearPersonalMuted()');
      expect(service, isNotEmpty, reason: 'لا دالّة لإلغاء الإسكات الشخصي');
      expect(
        service.contains('volume'),
        isTrue,
        reason: 'القائمة تُفرَّغ والمستوى يبقى منخفضاً — صمت دائم بلا سبب',
      );
      final controller = _body(src[voiceRoom]!, 'Future<void> disconnect(');
      expect(
        controller.contains('clearPersonalMuted'),
        isTrue,
        reason: 'قطع الاتصال لا يستدعي الإلغاء',
      );
    });
  });

  // ── ٨: سجل الاتصال يُكتب من الخادم وحده ─────────────────────────────────
  group('٨ سجل الاتصال على الخادم', () {
    test('الكائن يكتب الحدثين ويُحدّث `roomLogSeq`', () {
      final log = _body(src[presenceJs]!, 'async appendConnectionLogEvent(');
      expect(log, isNotEmpty, reason: 'لا دالّة لكتابة حدث الاتصال');
      expect(log.contains('roomLogSeq'), isTrue);
      expect(log.contains('roomLog'), isTrue);
      expect(
        src[presenceJs]!.contains("appendConnectionLogEvent(roomId, userId, 'memberConnectionLost')"),
        isTrue,
        reason: 'لا أحد يكتب فقد الاتصال',
      );
      expect(
        src[presenceJs]!.contains("appendConnectionLogEvent(roomId, userId, 'memberConnectionRestored')"),
        isTrue,
        reason: 'لا أحد يكتب استعادة الاتصال',
      );
    });
  });

  // ── ٩: أهداف الإشراف الجماعي ────────────────────────────────────────────
  group('٩ أهداف الإشراف', () {
    test('البوتات ليست هدفاً، و«إلغاء كتم الكل» يبقى متاحاً', () {
      expect(
        src[moderation]!.contains('!member.isBot'),
        isTrue,
        reason:
            'البوت هدف للإسكات والكتم — والنتيجة فشل الكتابة على وثيقة غير '
            'موجودة، أو إسكات بوت لا يسمع',
      );
      expect(
        src[moderation]!.contains('targets.isEmpty && !allEnabled'),
        isTrue,
        reason:
            'الزر يُعطَّل متى كانت القائمة فارغة — فلا سبيل إلى «إلغاء كتم '
            'الكل» بعد أن صار الجميع مكتومين',
      );
    });
  });

  // ── ١٠: قراءة الغرفة بلا صلاحية على الأعضاء ─────────────────────────────
  group('١٠ سقوط قراءة الأعضاء', () {
    test('`permission-denied` يُسقط إلى عضو واحد بدل إسقاط الغرفة', () {
      // **بلا تعليقات:** الشرح هنا يذكر `permission-denied` نصّاً، فالبحث
      // الخام يجده في التعليق ويظنّ المعالجة قائمة بعد إزالتها.
      final body = _withoutCommentLines(_body(src[repo]!, 'Future<Room?> getRoom('));
      expect(body, isNotEmpty);
      expect(
        body.contains('permission-denied'),
        isTrue,
        reason: 'أي فشل صلاحية على `members` يُسقط الغرفة كلها',
      );
      expect(
        body.contains('RoomMember('),
        isTrue,
        reason: 'لا بديل: يجب بناء عضو المالك وحده',
      );
    });
  });

  // ── ١١: وضع المتفرج الذاتي يُبلَّغ اللعبة ────────────────────────────────
  group('١١ وضع المتفرج من القائمة', () {
    test('المفتاح يُبلّغ خادم اللعبة المستوردة أيضاً', () {
      final body = _body(src[scaffold]!, 'void _MainDrawer(');
      final source = body.isEmpty ? src[scaffold]! : body;
      expect(
        source.contains('setMemberSpectator'),
        isTrue,
        reason:
            'الكتابة في Firestore وحدها: كائن المباراة يعرف المتفرّج من رسالة '
            '`set_spectator` لا من الوثيقة، فيُدخله في التشكيل وينتظر دوره',
      );
    });
  });

  // ── ١٢: الطرد والحظر يُبلَّغان خادم اللعبة ───────────────────────────────
  group('١٢ الطرد والحظر', () {
    test('العملاء يملكون أمر `removePlayer`', () {
      for (final path in [
        'lib/src/features/games/data/goalball_live_client.dart',
        'lib/src/features/games/data/ninety_nine_live_client.dart',
      ]) {
        final source = _readSrcWithParts(path);
        final body = _body(source, 'void notifyMemberRemoved(');
        expect(body, isNotEmpty, reason: 'لا دالّة إبلاغ في $path');
        expect(
          body.contains("'removePlayer'"),
          isTrue,
          reason: 'الدالّة لا ترسل الأمر الذي يفهمه الخادم في $path',
        );
      }
    });

    test('واجهة الغرفة تُبلّغ قبل الطرد وقبل الحظر', () {
      final body = _body(
        src[dialogs]!,
        'Future<void> _showParticipantProfile(',
      );
      expect(body, isNotEmpty, reason: 'ورقة ملف العضو غابت');
      final notify = body.indexOf('_notifyGameServerMemberRemoved');
      final kick = body.indexOf('kickMember(');
      final ban = body.indexOf('banMember(');
      expect(notify, isNonNegative, reason: 'لا إبلاغ لخادم اللعبة');
      expect(kick, isNonNegative, reason: 'مسار الطرد غاب');
      expect(ban, isNonNegative, reason: 'مسار الحظر غاب');
      expect(
        notify,
        lessThan(kick),
        reason:
            'الإبلاغ بعد الطرد: العضو يُطرد من قاعدة البيانات ثم تُرفض رسالته '
            'على الخادم اللعبي — فيبقى في التشكيل',
      );
      expect(
        '_notifyGameServerMemberRemoved('.allMatches(body).length,
        greaterThanOrEqualTo(2),
        reason: 'الإبلاغ يقع في مسار واحد فقط (طرد أو حظر)',
      );
    });

    test('خادم كرة الهدف يفحص العضوية قبل كل أمر', () {
      // **بلا تعليقات:** اسم الفحص مذكور في شرح فوقه، فالبحث الخام يمرّ
      // بعد إزالة النداء نفسه.
      final body = _withoutCommentLines(
        _body(src[goalballJs]!, 'async handleMessage('),
      );
      expect(body, isNotEmpty);
      expect(
        body.contains('isStillRoomMember'),
        isTrue,
        reason:
            'المطرود يبقى يرسل أوامر على مقبس مفتوح — والطرد قرار قاعدة '
            'بيانات لا يعرفه الكائن',
      );
    });
  });

  // ── ١٣: الصلاحية تُقرأ من المصدر عند الشك ───────────────────────────────
  group('١٣ شيخوخة الصلاحيات', () {
    test('وحدة الصلاحيات تُصدّر الفحصين وتقرأ الوثيقة', () {
      expect(src[permissionsJs]!.contains('refreshGamePermissions'), isTrue);
      expect(src[permissionsJs]!.contains('ensureManagePermission'), isTrue);
      expect(src[permissionsJs]!.contains('ensureOwnerPermission'), isTrue);
      expect(
        src[permissionsJs]!.contains('gameManagerId'),
        isTrue,
        reason: 'الصلاحية تُستنتج من `ownerId` و`gameManagerId` في الوثيقة',
      );
    });

    test('كائنات الألعاب الخمسة تستعملها', () {
      for (final entry in {
        'كرة الهدف': goalballJs,
        '٩٩': ninetyNineJs,
        'الجزيرة المظلمة': darkIslandJs,
        'عباقرة الاشتباك': cogJs,
        'حجر ورقة مقص': rpsJs,
      }.entries) {
        final source = src[entry.value]!;
        expect(
          source.contains('game_permissions.js') ||
              source.contains('refreshGamePermissions'),
          isTrue,
          reason: 'كائن ${entry.key} يحكم بالصلاحية المخزَّنة وحدها',
        );
      }
    });

    test('الجزيرة المظلمة تعرف غرفتها وتقرأ الصلاحية', () {
      // **النصّ الكامل لا البادئة:** `x-gameplanet-room-id-legacy` يحتوي
      // `x-gameplanet-room-id`، ففحص البادئة يمرّ على ترويسة أخرى تماماً.
      expect(
        src[darkIslandJs]!.contains(
          'request.headers.get("x-gameplanet-room-id")',
        ),
        isTrue,
        reason:
            'بلا معرّف الغرفة لا يمكن سؤال Firestore — وهذا الملف كان الوحيد '
            'الذي لا يعرف غرفته',
      );
      expect(
        src[darkIslandJs]!.contains('refreshGamePermissions'),
        isTrue,
      );
    });

    test('أوامر البوتات للمالك وحده', () {
      for (final path in [goalballJs, ninetyNineJs, darkIslandJs]) {
        final source = src[path]!;
        final botCommands = [
          'addBot',
          'kickBot',
          'banBot',
          'unbanBot',
          'replacePlayer',
          'removeBot',
        ];
        final owners = 'ensureOwnerPermission'.allMatches(source).length +
            'isCallerOwner'.allMatches(source).length;
        expect(
          owners,
          greaterThan(0),
          reason: 'في $path: لا فحص مالك — فمدير المباريات يملك تشكيل الغرفة',
        );
        expect(
          botCommands.any(source.contains),
          isTrue,
          reason: 'في $path: لا أمر بوت أصلاً — الفحص بلا معنى',
        );
      }
    });
  });

  // ── ١٤: استبدال اللاعب ──────────────────────────────────────────────────
  group('١٤ استبدال اللاعب', () {
    test('كرة الهدف تُحدّث الفرق وتُرسل الاسم', () {
      final body = _body(src[goalballJs]!, 'async replacePlayer(');
      expect(body, isNotEmpty);
      expect(
        body.contains("'teamA', 'teamB'"),
        isTrue,
        reason:
            'الخانات تُحدَّث والفرق لا — فيعود الاسم القديم عند تبديل الدور '
            'ويُحسب الهدف لشخص غادر',
      );
      expect(
        body.contains('outgoingPlayerName'),
        isTrue,
        reason: 'الواجهة تعرض معرّف Firebase الخام بدل الاسم',
      );
    });

    test('٩٩ تُعيد جدولة الدور البشري بعد الاستبدال', () {
      final body = _body(src[ninetyNineJs]!, 'async replacePlayer(');
      expect(body, isNotEmpty);
      expect(
        body.contains('scheduleHumanTurnTimeout'),
        isTrue,
        reason:
            'إلغاء المؤقّت ثم جدولة البوت وحدها: اللاعب البشري الجديد لا '
            'يُمنح مهلة دوره، فتُعلَّق المباراة',
      );
    });

    test('الواجهتان تقرآن الاسم الوارد من الخادم', () {
      for (final path in [goalballPanel, ninetyNinePanel]) {
        expect(
          src[path]!.contains('outgoingPlayerName'),
          isTrue,
          reason: 'في $path: الجملة تُبنى من المعرّف الخام',
        );
      }
    });
  });

  // ── ١٥: مفتاح تبديل الفريق ومؤقّت الدفاع ────────────────────────────────
  group('١٥ تبديل الفريق ومؤقّت الدفاع', () {
    test('`teamDuelSwitched` يحمل المفتاحين', () {
      final source = src[goalballJs]!;
      expect(
        source.contains('newHolderId'),
        isTrue,
        reason: 'الخادم يرسل `newHolderId` والواجهة تقرأ `holderId`',
      );
      expect(
        source.contains('holderId'),
        isTrue,
      );
    });

    test('الواجهة تقرأ البديلين', () {
      expect(
        src[goalballPanel]!.contains("event.data['newHolderId'] ?? event.data['holderId']"),
        isTrue,
        reason: 'قراءة مفتوح واحد تُسقط الحدث عند اختلاف الاسم',
      );
    });

    test('رمية الدفاع لا تمحو مهلة الهدف', () {
      final source = src[goalballJs]!;
      expect(
        source.contains("armPending('goal'"),
        isTrue,
        reason:
            '`armPending(\'botDefense\')` يستبدل المعلّق الوحيد، فتُلغى مهلة '
            'الهدف عند كل رمية دفاعية',
      );
    });
  });

  // ── ١٦: طلبات الانضمام في كل الألعاب ────────────────────────────────────
  group('١٦ طلبات الانضمام', () {
    test('اللوحتان تعرضان «هناك أحد يدق»', () {
      for (final path in [goalballPanel, ninetyNinePanel]) {
        final source = src[path]!;
        expect(
          source.contains('pendingRequests'),
          isTrue,
          reason: 'في $path: الطلبات لا تصل إلى الشاشة، فلا يرى المالك الدقّ',
        );
        expect(
          source.contains('_joinRequestTiles'),
          isTrue,
          reason: 'في $path: لا يستعمل البلاطة المشتركة',
        );
      }
    });

    test('النافذة تُمرّر الطلبات إلى اللوحتين', () {
      final source = src[dialogs]!;
      expect(source.contains('_joinRequestTiles'), isTrue);
      expect(
        RegExp(r'pendingRequests:\s*pendingRequests').hasMatch(source),
        isTrue,
        reason: 'الطلب يُقرأ ولا يُمرَّر — نفس عطل المتغيّر غير المستعمل',
      );
    });
  });

  // ── ١٧: الانتقال بين الغرف والخروج من الحساب ────────────────────────────
  group('١٧ الانتقال بين الغرف', () {
    test('المنسّق موجود ويقطع الصوت والذاكرة والحضور والعضوية', () {
      final source = src[roomSwitch]!;
      for (final anchor in [
        'disconnect()',
        'RoomRecoveryMemory().clear()',
        'RoomPresenceClient().leave',
        'roomsController.leave',
        'clearIf',
      ]) {
        expect(
          source.contains(anchor),
          isTrue,
          reason: 'المنسّق لا ينفّذ `$anchor` — الانتقال يترك أثراً في الغرفة '
              'السابقة',
        );
      }
    });

    test('المسارات الثلاثة للانضمام تستدعيه', () {
      for (final path in [
        'lib/src/features/friends/presentation/friends_screen.dart',
        'lib/src/features/home/presentation/online_friends_screen.dart',
        'lib/src/features/messages/presentation/messages_inbox_screen.dart',
      ]) {
        final source = _readSrcWithParts(path);
        expect(
          source.contains('leaveActiveRoomBeforeJoining') ||
              source.contains('_enterRoom'),
          isTrue,
          reason: 'في $path: الانضمام لا يخرج من الغرفة السابقة',
        );
      }
    });

    test('مؤقّت الحضور لا ينبض على غرفة لم تعد نشطة', () {
      final body = _body(src[presenceUi]!, 'void _startRoomPresenceTimer(');
      expect(body, isNotEmpty);
      expect(
        body.contains('activeRoomIdProvider'),
        isTrue,
        reason:
            'المؤقّت يقرأ حقلاً داخلياً وحده، فيستمرّ ينبض على الغرفة القديمة '
            'بعد الانتقال — فلا يُكتب فقد الاتصال ولا يُستعاد إلا إليها',
      );
    });

    test('الخروج من الحساب يخرج من الغرفة', () {
      final body = _body(src[session]!, 'Future<void> signOut(');
      expect(body, isNotEmpty);
      for (final anchor in [
        'RoomRecoveryMemory().clear()',
        'RoomPresenceClient().leave',
        'clearActiveRoom',
        '.leave(roomId: activeRoomId',
      ]) {
        expect(
          body.contains(anchor),
          isTrue,
          reason:
              'الخروج لا ينفّذ `$anchor` — فيبقى العضو شبحاً في الغرفة بعد '
              'خروج الحساب',
        );
      }
    });
  });

  // ── ١٨: لغة الإشعارات تُزامن تغيير اللغة ────────────────────────────────
  group('١٨ لغة الإشعارات', () {
    test('مستمع الإعدادات يُعيد تسجيل الجهاز عند تغيّر اللغة', () {
      final body = _body(src[app]!, 'void _setupSettingsListener()');
      expect(body, isNotEmpty);
      expect(
        body.contains('language'),
        isTrue,
        reason:
            'اللغة تُكتب مرة واحدة عند التسجيل، فتغييرها لا يصل إلى الخادم '
            'حتى إعادة التشغيل',
      );
      expect(
        body.contains('restoreIfEnabled'),
        isTrue,
        reason: 'لا إعادة تسجيل — الإشعارات تبقى باللغة القديمة',
      );
      expect(
        body.contains('prev.language != next.language'),
        isTrue,
        reason:
            'الشرط لا يقارن اللغة السابقة بالحالية — فإما لا يُعاد التسجيل '
            'أبداً، أو يُعاد عند كل تغيير في الإعدادات',
      );
    });
  });

  // ── ١٩: تسلسل وضع الفريق في حجر ورقة مقص ────────────────────────────────
  group('١٩ وضع الفريق', () {
    test('جولة الفريق تمرّ بالعدّ التنازلي قبل صوت النتيجة', () {
      final body = _body(src[rpsPanel]!, 'Future<void> _playTeamClashSequence(');
      expect(body, isNotEmpty, reason: 'لا تسلسل لوضع الفريق');
      // **الترتيب بين نداءين لا بين نصّين:** وجود اسم الملف الصوتي لا يعني
      // أنه يُشغَّل قبل النتيجة. الفحص يخصّ تسلسل التنفيذ.
      final countdown = body.indexOf('playImportedGameEffect(countdownAsset)');
      final sound = body.indexOf('playImportedGameEffect(sound)');
      expect(countdown, isNonNegative, reason: 'لا عدّ تنازلي في وضع الفريق');
      expect(sound, isNonNegative, reason: 'لا صوت نتيجة في وضع الفريق');
      expect(
        countdown,
        lessThan(sound),
        reason: 'النتيجة تُسمع قبل الحركات التي أنتجتها',
      );
    });

    test('نهاية مباراة الفريق تنتظر تسلسل الكشف', () {
      final body = _body(src[rpsPanel]!, 'Future<void> _handleTeamMatchFinished(');
      expect(body, isNotEmpty, reason: 'الدالّة ليست async — لا تستطيع الانتظار');
      expect(
        body.contains('await pendingSequence'),
        isTrue,
        reason:
            'الخادم يرسل الكشف والنهاية في التبويب نفسه، فتُعلَن النتيجة قبل '
            'سماع البطاقات',
      );
      final wait = body.indexOf('await pendingSequence');
      final winSound = body.indexOf('AppSound.gameWin');
      expect(
        wait,
        lessThan(winSound),
        reason: 'الانتظار بعد صوت الفوز/الخسارة لا قبله',
      );
    });
  });

  // ── ٢٠: الزمن واللمسة وأحداث الانضمام ───────────────────────────────────
  group('٢٠ عقد الزمن والانضمام', () {
    test('`nowUtc` تُقرأ داخل `map` لا خارجه', () {
      final body = _body(src[repo]!, 'Stream<List<Room>> watchRooms()');
      expect(body, isNotEmpty);
      final mapIndex = body.indexOf('.map(');
      final nowIndex = body.indexOf('nowUtc');
      expect(mapIndex, isNonNegative);
      expect(
        nowIndex,
        greaterThan(mapIndex),
        reason:
            'الزمن يُقرأ مرة قبل الاشتراك، فكل تحديث لاحق يُقاس بلحظة الاشتراك '
            '— فتُعلَن غرف حيّة «قديمة» بعد دقائق',
      );
    });

    test('الخادم يُحدّث `updatedAt` دورياً والعميل يكتب حدث الانضمام', () {
      expect(
        src[presenceJs]!.contains('touchRoomIfStale'),
        isTrue,
        reason: 'لا لمسة دورية — الغرفة الحيّة تُقرأ ميتة',
      );
      expect(
        src[presenceJs]!.contains('ROOM_TOUCH_INTERVAL_MS'),
        isTrue,
      );
      final join = _body(src[repo]!, 'Future<RoomJoinResult> requestToJoin(');
      expect(
        join.contains('memberJoined'),
        isTrue,
        reason: 'الانضمام لا يُسجّل حدثاً — السجل يبدو كأن لا أحد دخل',
      );
      final approve = _body(src[repo]!, 'Future<void> approveJoinRequest(');
      expect(
        approve.contains('memberJoined'),
        isTrue,
        reason: 'القبول لا يُسجّل حدث الانضمام',
      );
    });
  });
}
