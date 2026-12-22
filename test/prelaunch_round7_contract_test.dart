// عقد «الدفعة السابعة» — عشرون ثغرة أُغلقت.
//
// **لماذا هذا الملف؟** كل بند هنا كان عطلاً **صامتاً**: لا استثناء ولا سجلّ ولا
// اختبار أحمر — فقط ميزة لا تعمل، أو تعمل في اتجاه واحد، أو تعمل مرة ثم تُبطل
// بمسار آخر. وأخطرها ما يبدو سليماً: رسالة تقول اسماً خاطئاً، ونبضة تُرسَل من
// موضعين فيُبطل أحدهما إيقاف الآخر، وصلاحية تُمنح مرة ولا تُسحب أبداً.
//
// **وطريقة الفحص:** تُقرأ **البنية** التي تحمل السلوك (أي دالّة تنادي ماذا، وأي
// حقل يُمرَّر، وأي شرط يُفحص) لا القيمة الحرفية. فإعادة تسمية متغيّر لا تُسقط
// الاختبار، وإعادة بناء العطل تُسقطه.
//
// **وما لا يُقرأ هنا يُقرأ في موضعه:** سلوك الخادم الحقيقي (كتابة السجل، وطرد
// العضو، ونقل الملكية، وتبديل الدور) مغطّى في `agora_token_worker/test/`، وهذا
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
/// ثلاث دقائق لازمة، وكلها أخطاء وقعت فعلاً في هذا المشروع:
/// 1. القراءة «من رمز الدالّة إلى نهاية الملف» تُدخل كل ما بعدها في الفحص.
/// 2. أول `{` بعد الاسم ليس دائماً جسم الدالة: `foo({required …})` معاملاته
///    داخل أقواس معقوفة، فلا بدّ من مطابقة `)` أولاً.
/// 3. التصريح المجرّد في الواجهة يسبق التنفيذ، فالبحث عن أول تطابق يقع على
///    تصريح بلا جسم — ولذلك يُعاد البحث عند الفشل.
String _body(String source, String signature) {
  var from = 0;
  while (from < source.length) {
    final start = source.indexOf(signature, from);
    if (start < 0) return '';
    from = start + signature.length;

    final open = source.indexOf('(', start);
    if (open < 0) return '';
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
    if (j >= source.length || source[j] != '{') continue;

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
/// «كان هنا `mutedByRoomOwner: false`». فالفحص النصّي الخام يجد العطل **في
/// التعليق** فيظنّه قائماً. والفحص يخصّ الشيفرة المنفَّذة وحدها.
String _withoutCommentLines(String source) => source
    .split('\n')
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

/// جسم كتلة `{…}` تبدأ عند [signature] — **للشيفرة التي ليست دالّة**.
///
/// حالات `switch` في JavaScript (`case 'replace_player': { … }`) هي الموضع
/// الطبيعي لمنطق الاستبدال، وليست دالّة لها اسم. و`_body` تطلب قوس معاملات
/// `(...)` فلا تجدها. هذه الدالة تبدأ من التوقيع وتطابق الأقواس من أول `{`.
String _block(String source, String signature) {
  final start = source.indexOf(signature);
  if (start < 0) return '';
  final open = source.indexOf('{', start);
  if (open < 0) return '';
  var depth = 0;
  var quote = '';
  var lineComment = false;
  for (var k = open; k < source.length; k++) {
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
    if (c == '{') depth++;
    if (c == '}') {
      depth--;
      if (depth == 0) return source.substring(open, k + 1);
    }
  }
  return source.substring(open);
}

void main() {
  const presence =
      'lib/src/features/rooms/presentation/room_detail/room_detail_presence.dart';
  const screen = 'lib/src/features/rooms/presentation/room_detail_screen.dart';
  // شاشة الغرفة بأجزائها كلها (dialogs + people بعد فصل المرحلة الثانية):
  // _readSrcWithParts يجمع الأجزاء، فالعقود تقرأ المكتبة كاملة كما كانت.
  const dialogs =
      'lib/src/features/rooms/presentation/room_detail_screen.dart';
  const goalballUi =
      'lib/src/features/rooms/presentation/room_detail/room_detail_goalball.dart';
  const ninetyNineUi =
      'lib/src/features/rooms/presentation/room_detail/room_detail_ninety_nine.dart';
  const repository =
      'lib/src/features/rooms/data/firestore_rooms_repository.dart';
  const roomSwitch = 'lib/src/features/rooms/application/room_switch.dart';
  const activeRoom =
      'lib/src/features/rooms/application/active_room_controller.dart';
  const logScreen = 'lib/src/features/rooms/presentation/room_log_screen.dart';
  const logModel = 'lib/src/shared/models/room_log_event.dart';
  const rules = 'firestore.rules';
  const presenceJs = 'agora_token_worker/src/room_presence.js';
  const workerIndex = 'agora_token_worker/src/index.js';
  const permissions = 'agora_token_worker/src/game_permissions.js';
  const darkIsland =
      'agora_token_worker/src/imported_games/dark-island/match.js';
  const cog = 'agora_token_worker/src/imported_games/clash-of-geniuses/match.js';
  const rps = 'agora_token_worker/src/imported_games/rock-paper-scissors/match.js';
  const registry =
      'lib/src/features/games/imported/imported_games_registry.dart';
  const goalballClient = 'lib/src/features/games/data/goalball_live_client.dart';
  const ninetyNineClient =
      'lib/src/features/games/data/ninety_nine_live_client.dart';
  const invitations =
      'lib/src/features/rooms/data/room_invitation_repository.dart';

  late Map<String, String> src;

  setUpAll(() {
    src = {
      for (final path in [
        presence,
        screen,
        dialogs,
        goalballUi,
        ninetyNineUi,
        repository,
        roomSwitch,
        activeRoom,
        logScreen,
        logModel,
        rules,
        presenceJs,
        workerIndex,
        permissions,
        darkIsland,
        cog,
        rps,
        registry,
        goalballClient,
        ninetyNineClient,
        invitations,
        'lib/src/features/games/imported/dark-island/room_actions.dart',
        'lib/src/features/games/imported/clash-of-geniuses/room_actions.dart',
        'lib/src/features/rooms/presentation/rooms_screen.dart',
        'lib/src/features/rooms/presentation/create_room_screen.dart',
      ])
        path: _readSrcWithParts(path),
    };
  });

  // ── ١: قواعد السجل تقبل الانضمام الأول ────────────────────────────────────
  group('١ سجل الغرفة والانضمام الأول', () {
    test('شرط الإنشاء يقرأ حالة ما بعد المعاملة لا قبلها', () {
      final logMatch = src[rules]!.substring(
        src[rules]!.indexOf('match /roomLog/{eventId}'),
      );
      final createLine = logMatch.substring(
        logMatch.indexOf('allow create'),
        logMatch.indexOf('validRoomLogEvent'),
      );
      expect(
        createLine.contains('existsAfter('),
        isTrue,
        reason:
            'حدث `memberJoined` يُكتب في معاملة الانضمام نفسها قبل إنشاء وثيقة '
            'العضو، و`isRoomMember` يقرأ `exists` (حالة ما قبل المعاملة) فيكون '
            'كاذباً لكل من ينضم أول مرة ⇒ `permission-denied` ⇒ لا يدخل أحد '
            'غرفة عامة',
      );
    });
  });

  // ── ٢ و١٠: المغادرة الطوعية ──────────────────────────────────────────────
  group('٢ و١٠ المغادرة الطوعية', () {
    test('الغرفة النشطة تُمسح قبل حذف العضوية', () {
      final body = _withoutCommentLines(
        _body(src[presence]!, 'Future<void> _requestLeave('),
      );
      expect(body, isNotEmpty, reason: 'لم يُعثر على `_requestLeave`');
      final clearAt = body.indexOf('clearIf(room.id)');
      final leaveAt = body.indexOf('roomsController.leave(');
      expect(clearAt, isNonNegative, reason: 'المسح غائب');
      expect(leaveAt, isNonNegative, reason: 'الحذف غائب');
      expect(
        clearAt < leaveAt,
        isTrue,
        reason:
            '`ActiveRoomController` يراقب `room.members`؛ فإذا حُذفت الوثيقة '
            'أولاً بينما الغرفة ما زالت نشطة قرأ الحذف طرداً ونطق «تم طردك من '
            'الغرفة» لمن خرج بنفسه وشغّل نغمة الطرد',
      );
    });

    test('الخروج الطوعي يُبلّغ خادم اللعبة بالمقعد الفارغ', () {
      final body = _withoutCommentLines(
        _body(src[presence]!, 'Future<void> _requestLeave('),
      );
      for (final anchor in [
        '_notifyGameServerMemberRemoved',
        'handleMemberRemoved',
      ]) {
        expect(
          body.contains(anchor),
          isTrue,
          reason:
              'بلا `$anchor` يبقى اللاعب في التشكيل بعد خروجه فتُحتسب له الأدوار '
              'وتنتظر الجولة إجابته',
        );
      }
    });

    test('الطرد من المالك يمسح الغرفة النشطة أيضاً', () {
      final body = _withoutCommentLines(
        _body(src[presence]!, 'Future<void> _leaveAfterOwnerRemoval('),
      );
      expect(
        body.contains('clearIf('),
        isTrue,
        reason:
            'بلا مسح يعيد `ActiveRoomController` قراءة الحذف بعد معالجته فيكرّر '
            'الإعلان مرتين في أذن المستخدم',
      );
    });
  });

  // ── ٣ و٤: أسماء السجل ────────────────────────────────────────────────────
  group('٣ و٤ أسماء أحداث السجل', () {
    test('«انضم» يسمّي المنضمّ لا كاتب الحدث', () {
      final body = _withoutCommentLines(
        _body(src[logScreen]!, 'String _sentence('),
      );
      expect(body, isNotEmpty);
      final joinedCase = body.substring(
        body.indexOf('RoomLogEventType.memberJoined =>'),
        body.indexOf('RoomLogEventType.memberLeft =>'),
      );
      expect(
        joinedCase.contains('joined'),
        isTrue,
        reason:
            'في مسارات القبول وفتح الباب وكلمة المرور يُكتب المالك في `actorId` '
            'والمنضمّ في `targetId`، فقراءة `self` تُنطق اسم المالك',
      );
      expect(
        joinedCase.contains('{name\': self}'),
        isFalse,
        reason: 'الاسم المقروء عاد إلى كاتب الحدث',
      );
    });

    test('أحداث الاتصال لا تقع على «أحدهم»', () {
      final body = _withoutCommentLines(
        _body(src[logScreen]!, 'String _sentence('),
      );
      for (final type in ['memberConnectionLost', 'memberConnectionRestored']) {
        final caseBody = body.substring(
          body.indexOf('RoomLogEventType.$type =>'),
          body.indexOf('\n', body.indexOf('RoomLogEventType.$type =>')),
        );
        expect(
          caseBody.contains('presence'),
          isTrue,
          reason:
              '`appendConnectionLogEvent` يكتب `targetId` فارغاً في مسارات، فبلا '
              'احتياطي إلى صاحب الحدث يُسمَع «فقد أحدهم الاتصال»',
        );
      }
    });

    test('نموذج الحدث يحتاط إلى الاسم المخزَّن ثم إلى `details`', () {
      final body = _withoutCommentLines(
        _body(src[logModel]!, 'String nameFor('),
      );
      expect(body, isNotEmpty, reason: 'لم يُعثر على `nameFor`');
      expect(
        body.contains("details['name']"),
        isTrue,
        reason:
            'الكاتب يعرف اسم المالك وحده؛ فحين يكون الفاعل غيره لا يجد القارئ '
            'اسماً فيسقط إلى «أحدهم»',
      );
    });
  });

  // ── ٥: جزيرة الظلام ──────────────────────────────────────────────────────
  group('٥ جزيرة الظلام', () {
    test('البدء يُهيّئ اللاعبين دائماً لا بعد فوز فقط', () {
      final body = _withoutCommentLines(
        _body(src[darkIsland]!, 'async startMatch('),
      );
      expect(body, isNotEmpty, reason: 'لم يُعثر على `startMatch`');
      expect(
        body.contains('preparePlayersForNewMatch'),
        isTrue,
        reason: 'بلا تهيئة يفشل البدء بـ`invalid_start_setup`',
      );
      expect(
        RegExp(r'if\s*\(\s*this\.game\.winnerId\s*\)').hasMatch(body),
        isFalse,
        reason:
            'كانت التهيئة مشروطة بوجود فائز؛ و`stopGame` يُصفّر `winnerId`، فبعد '
            'إيقاف مباراة أو قبل الأولى يفشل البدء دائماً',
      );
    });

    test('أوامر الإشراف لها معالج في الخادم', () {
      final body = src[darkIsland]!;
      for (final anchor in ['removePlayer', 'setSpectator', 'applyMemberRemoval']) {
        expect(
          body.contains(anchor),
          isTrue,
          reason: 'الخطّاف `$anchor` غائب عن كائن المباراة',
        );
      }
    });

    test('خطّافات الغرفة ليست أجساماً فارغة', () {
      final body = _withoutCommentLines(
        _body(src['lib/src/features/games/imported/dark-island/room_actions.dart']!, 'void setMemberSpectator('),
      );
      expect(body, isNotEmpty, reason: '`setMemberSpectator` غائبة');
      expect(
        body.replaceAll(RegExp(r'\s'), '').length > 10,
        isTrue,
        reason: 'الجسم `{}` يعني خطّافاً معلناً وغير منفَّذ',
      );
    });
  });

  // ── ٦: صراع العباقرة ─────────────────────────────────────────────────────
  group('٦ صراع العباقرة', () {
    test('الخطّافان مسجَّلان في السجل', () {
      final body = src[registry]!;
      for (final anchor in ['setMemberSpectator', 'transferOwnership']) {
        expect(
          body.contains(anchor),
          isTrue,
          reason:
              'بلا تسجيل `$anchor` يبقى زرّ الواجهة بلا خادم: يغيّر العرض ولا '
              'يغيّر من يلعب',
        );
      }
    });

    test('الحظر يُخزَّن في الخادم ويُستثنى من التوليد', () {
      final body = src[cog]!;
      expect(body.contains('bannedBots'), isTrue);
      expect(body.contains('handleBanBot'), isTrue);
      expect(body.contains('handleUnbanBot'), isTrue);
    });

    test('إضافة البوت لمالك الغرفة لا لمدير المباراة', () {
      final body = _withoutCommentLines(
        _body(
          src['lib/src/features/games/imported/clash-of-geniuses/room_actions.dart']!,
          'Future<void> showGameAddBot(',
        ),
      );
      expect(body, isNotEmpty);
      expect(
        body.contains('isOwner'),
        isTrue,
        reason:
            'الخادم يطلب مالك الغرفة؛ ففحص `hasGameManagementPermission` يفتح '
            'الزرّ لمن سيُرفض طلبه',
      );
    });
  });

  // ── ٧: استبدال لاعب في الفرق ─────────────────────────────────────────────
  group('٧ استبدال اللاعب في نمط الفرق', () {
    test('الاستبدال يُحدّث الفرق والمبارزات وسجلّ البوتات', () {
      // المنطق داخل `case 'replace_player': { … }` لا في دالّة مسماة، فتُقرأ
      // الكتلة نفسها. والاسم العربي للاختبار يبقى كما هو.
      final body = _withoutCommentLines(
        _block(src[rps]!, "case 'replace_player': {"),
      );
      expect(body, isNotEmpty, reason: 'لم يُعثر على معالج الاستبدال');
      for (final anchor in ['teams', 'duels', 'teamBotHistories']) {
        expect(
          body.contains(anchor),
          isTrue,
          reason:
              'بلا تحديث `$anchor` يبقى المعرّف القديم فيُحسب البديل خاسراً '
              'بمهلة في كل جولة',
        );
      }
    });
  });

  // ── ٨: سحب الصلاحيات ─────────────────────────────────────────────────────
  group('٨ الصلاحيات تُسحب لا تُمنح فقط', () {
    test('مساعدا الصلاحية يقرآن الحالة الحيّة في كل نداء', () {
      for (final signature in [
        'export async function ensureManagePermission(',
        'export async function ensureOwnerPermission(',
      ]) {
        final body = _withoutCommentLines(_body(src[permissions]!, signature));
        expect(body, isNotEmpty, reason: 'لم يُعثر على `$signature`');
        expect(
          body.contains('refreshGamePermissions'),
          isTrue,
          reason:
              'الاعتماد على النسخة المخزَّنة يعني أن السحب لا يُرى: الكائن يبقى '
              'يعمل بصلاحية أُلغيت',
        );
      }
    });

    test('لا عودة مبكرة بالصلاحية المخزَّنة', () {
      final body = _withoutCommentLines(
        _body(src[permissions]!, 'export async function ensureManagePermission('),
      );
      expect(
        RegExp(r'if\s*\(\s*attachment\.canManage\w*\s*\)\s*return\s+true')
            .hasMatch(body),
        isFalse,
        reason: 'العودة المبكرة بالصلاحية المخزَّنة هي العطل نفسه',
      );
    });
  });

  // ── ٩: الانتقال بين الغرف ────────────────────────────────────────────────
  group('٩ الانتقال بين الغرف', () {
    test('مسارات الدخول تُغادر الغرفة السابقة أولاً', () {
      for (final path in [
        'lib/src/features/rooms/presentation/rooms_screen.dart',
        'lib/src/features/rooms/presentation/create_room_screen.dart',
        dialogs,
      ]) {
        expect(
          src[path]!.contains('leaveActiveRoomBeforeJoining') ||
              src[path]!.contains('leaveActiveRoomBeforeCreating'),
          isTrue,
          reason: 'في $path: الانضمام لا يخرج من الغرفة السابقة',
        );
      }
    });

    test('الانتقال يُغلق مقابس اللعبة قبل فتح غيرها', () {
      expect(
        src[roomSwitch]!.contains('disposeGameConnectionsForRoom'),
        isTrue,
        reason:
            'مقبس اللعبة يبقى مفتوحاً على الغرفة القديمة، فتصل أحداث مباراة '
            'سابقة إلى شاشة غرفة أخرى',
      );
    });

    test('مسح الغرفة النشطة لا يسبق ضبط الجديدة', () {
      expect(
        src[roomSwitch]!.contains('headingToAnotherRoom'),
        isTrue,
        reason:
            '`clearActiveRoom: true` يُرسَل بعد ضبط الغرفة الجديدة فيمحوها من '
            'حضور الحساب، فيرى الأصدقاء اللاعب «في الرئيسية» وهو في غرفة',
      );
    });
  });

  // ── ١١: حقول الإشراف عند المغادرة ────────────────────────────────────────
  group('١١ حقول الإشراف لا تبقى معلّقة', () {
    test('المغادرة تُصفّر مدير المباراة ومشارك صوت الهاتف وطلبه', () {
      final body = _withoutCommentLines(
        _body(src[repository]!, 'Future<void> leave('),
      );
      expect(body, isNotEmpty);
      for (final field in [
        'gameManagerId',
        'phoneAudioSharerId',
        'phoneAudioRequest',
      ]) {
        expect(
          body.contains(field),
          isTrue,
          reason:
              'بلا تصفير `$field` يبقى معرّف من غادر قائماً: مدير مباراة غائب، '
              'أو صلاحية مشاركة صوت بيد من ليس في الغرفة',
        );
      }
    });

    test('القواعد تسمح للمغادر بتصفير حقول الإشراف التي يملكها', () {
      final rulesSource = src[rules]!;
      expect(
        rulesSource.contains('gameManagerId') &&
            rulesSource.contains('phoneAudioSharerId') &&
            rulesSource.contains('phoneAudioRequest'),
        isTrue,
        reason: 'بلا سماح صريح تفشل مغادرة المالك بـ`permission-denied`',
      );
    });

    test('الخادم يُصفّرها عند الطرد لفقد الاتصال', () {
      final body = _withoutCommentLines(src[presenceJs]!);
      expect(body.contains('gameManagerId'), isTrue);
      expect(body.contains('phoneAudioSharerId'), isTrue);
    });
  });

  // ── ١٢: الحظر المؤقت ينتهي ───────────────────────────────────────────────
  group('١٢ الحظر المؤقت', () {
    test('القواعد تفحص انتهاء الحظر لا وجوده', () {
      expect(
        src[rules]!.contains('blockExpiresAt'),
        isTrue,
        reason:
            '`exists` وحدها تجعل الحظر المؤقت دائماً: تُقبل الكتابة ثم لا ينتهي '
            'شيء أبداً',
      );
      expect(
        src[rules]!.contains('isActiveBlock'),
        isTrue,
        reason: 'لا مساعد واحد يفحص الصلاحية والانتهاء معاً',
      );
    });

    test('العميل يقرأ الحظر الفعّال لا الوثيقة', () {
      expect(
        src[invitations]!.contains('isBlockDocumentActive'),
        isTrue,
        reason:
            'فحص `.exists` يعني أن دعوة محظورة تبقى مرفوضة بعد انتهاء الحظر',
      );
    });
  });

  // ── ١٣: كتم المالك لا يُلغى بالعودة ──────────────────────────────────────
  group('١٣ كتم المالك عند العودة من الخلفية', () {
    test('العودة تقرأ حالة الكتم الحقيقية', () {
      final body = _withoutCommentLines(
        _body(src[presence]!, 'void _resumeRoomPresenceHeartbeat('),
      );
      expect(body, isNotEmpty);
      expect(
        body.contains('_mutedByRoomOwnerNow()'),
        isTrue,
        reason:
            'القيمة `false` المكتوبة كانت تُعيد فتح الميكروفون لعضو كتمه المالك '
            'عند كل عودة — وهو عطل خصوصية لا خطأ عرض',
      );
      expect(
        body.contains('mutedByRoomOwner: false'),
        isFalse,
        reason: 'عادت القيمة الثابتة',
      );
    });
  });

  // ── ١٤: رمز الإغلاق ٤٠٠١ ────────────────────────────────────────────────
  group('١٤ إعادة الاتصال بعد إغلاق متعمّد', () {
    for (final entry in {
      goalballClient: 'كرة الهدف',
      ninetyNineClient: '٩٩',
    }.entries) {
      test('${entry.value}: لا إعادة اتصال بعد إغلاق الخادم', () {
        final body = _withoutCommentLines(
          _body(src[entry.key]!, 'void _handleSocketInterrupted('),
        );
        expect(body, isNotEmpty, reason: 'لم يُعثر على المعالج في ${entry.key}');
        expect(
          body.contains('4001'),
          isTrue,
          reason:
              'الرمز `4001` يعني «أُخرجت من المباراة»؛ وإعادة الاتصال بعده '
              'تُدخل اللاعب في حلقة طرد وإعادة دخول لا تنتهي',
        );
      });
    }
  });

  // ── ١٥: الغرف الخاملة ────────────────────────────────────────────────────
  group('١٥ الغرف الخاملة', () {
    test('آخر ظهور للمالك يُقرأ من كائن الحضور لا من حقل غير موجود', () {
      final body = _withoutCommentLines(_body(src[workerIndex]!, 'async function sweepStaleRooms('));
      expect(body, isNotEmpty, reason: 'لم يُعثر على `sweepStaleRooms`');
      expect(
        body.contains('presenceLastSeen'),
        isTrue,
        reason:
            'وثائق الأعضاء لا تحمل `lastSeenAt` ولا `updatedAt`، فكان '
            '`ownerLastSeen` صفراً دائماً ⇒ تُعاد ملكية غرفة مالكها حاضر',
      );
    });
  });

  // ── ١٦: نقل الملكية في السجل ─────────────────────────────────────────────
  group('١٦ نقل الملكية عند الطرد لفقد الاتصال', () {
    test('الحدث يُكتب والاسم يُملأ وحالات الإشراف تُمسح', () {
      final body = src[presenceJs]!;
      expect(body.contains('ownershipTransferred'), isTrue,
          reason: 'بلا الحدث يجهل المالك الجديد أنه صار مالكاً');
      expect(body.contains('moderationStates'), isTrue,
          reason: 'بلا مسح تبقى حالة إشراف لمن غادر');
    });

    test('إعادة تعيين الملكية تُعيد رقم الحدث لا مجرّد نجاح', () {
      final body = _withoutCommentLines(
        _body(src[workerIndex]!, 'async function reassignRoomOwnership('),
      );
      expect(body, isNotEmpty);
      expect(
        body.contains('logSeq'),
        isTrue,
        reason:
            'بلا إرجاع الرقم يُكتب حدثا الإشراف بالرقم نفسه فيتعادل ترتيبهما',
      );
    });
  });

  // ── ١٧: أزرار البوت محمية ────────────────────────────────────────────────
  group('١٧ أزرار البوت', () {
    test('الأوامر الأربعة تُنفَّذ داخل حماية واحدة', () {
      final body = _withoutCommentLines(_body(src[dialogs]!, 'void _runBotAction('));
      expect(body, isNotEmpty, reason: 'لا حماية موحّدة');
      for (final anchor in [
        'on GoalballLiveException',
        'on NinetyNineLiveException',
        'announceGlobal',
      ]) {
        expect(
          body.contains(anchor),
          isTrue,
          reason: 'بلا `$anchor` يبقى الخطأ صامتاً والنافذة مفتوحة',
        );
      }
    });

    test('الإغلاق يسبق الإرسال في مسارَي الإضافة', () {
      for (final path in [goalballUi, ninetyNineUi]) {
        final body = _withoutCommentLines(src[path]!);
        expect(
          body.contains('_runBotAction'),
          isTrue,
          reason: 'في $path: الإضافة ما زالت بلا حماية',
        );
        expect(
          body.contains('closeFirst: [dialogContext, sheetContext]'),
          isTrue,
          reason:
              'في $path: الإغلاق مشروط بنجاح الإرسال، فالفشل يحبس اللاعب في نافذة '
              'بلا مخرج',
        );
      }
    });
  });

  // ── ١٨: نبضة واحدة ──────────────────────────────────────────────────────
  group('١٨ نبضة الحضور', () {
    test('مؤقّت الشاشة لم يبق فيه إرسال شبكي', () {
      final body = _withoutCommentLines(
        _body(src[presence]!, 'void _startRoomPresenceTimer('),
      );
      expect(body, isNotEmpty);
      expect(
        body.contains('RoomPresenceClient().heartbeat'),
        isFalse,
        reason:
            'المُرسِل الوحيد صار `ActiveRoomController`؛ وإبقاء الثاني يُبطل '
            'إيقاف النبضة في الخلفية لأن أحدهما يستمرّ',
      );
      expect(
        body.contains('ApplicationPresenceClient'),
        isFalse,
        reason: 'نبضة حضور الحساب يملكها `gameplanet_app` كل ١٠ ثوانٍ',
      );
    });

    test('المتحكّم يقرأ إعداد الخلفية عند كل نبضة', () {
      final body = _withoutCommentLines(
        _body(src[activeRoom]!, 'void _startPresenceHeartbeat('),
      );
      expect(body, isNotEmpty);
      expect(
        body.contains('_shouldSendRoomHeartbeatNow'),
        isTrue,
        reason:
            'كان المؤقّت ينبض والتطبيق مجمّد، فيبقى العضو «حاضراً» في غرفة لا '
            'مهلة فقدان له فيها',
      );
      final guard = _withoutCommentLines(
        _body(src[activeRoom]!, 'bool _shouldSendRoomHeartbeatNow('),
      );
      expect(
        guard.contains('allowBackgroundWork'),
        isTrue,
        reason: 'الإعداد وحده يحكم: الإخفاء يوقف النبضة إلا إن سُمح بالخلفية',
      );
    });
  });

  // ── ١٩: اقتطاع السجل ────────────────────────────────────────────────────
  group('١٩ اقتطاع السجل', () {
    test('الاقتطاع يُنادى بعد الكتابة', () {
      final body = _withoutCommentLines(
        _body(src[repository]!, 'Future<void> appendRoomLogEvents('),
      );
      expect(
        body.contains('_pruneRoomLog'),
        isTrue,
        reason: 'دالة اقتطاع لا تُنادى = سجل ينمو بلا حدّ',
      );
    });

    test('الاستعلام بلا `whereIn` مركّب', () {
      final body = _withoutCommentLines(
        _body(src[repository]!, 'Future<void> _pruneRoomLog('),
      );
      expect(body, isNotEmpty);
      expect(
        body.contains('whereIn'),
        isFalse,
        reason:
            '`whereIn(type)` مع `orderBy(seq)` يحتاج فهرساً مركّباً غير موجود، '
            'فيفشل الاستعلام دائماً والخطأ يُبتلع في `catchError`',
      );
    });
  });

  // ── ٢٠: إغلاق الشاشة ليس خروجاً ─────────────────────────────────────────
  group('٢٠ إغلاق الشاشة', () {
    test('الإغلاق لا يُعلن انقطاعاً وهو ما زال في الغرفة', () {
      final body = _withoutCommentLines(_body(src[screen]!, 'void dispose()'));
      expect(body, isNotEmpty);
      expect(
        body.contains('activeRoomIdProvider'),
        isTrue,
        reason:
            'بلا فحص الغرفة النشطة يُعلَن «فقد الاتصال» لكل من فتح الغرفة ثم '
            'انتقل إلى شاشة أخرى وهو ما زال فيها',
      );
    });
  });
}
