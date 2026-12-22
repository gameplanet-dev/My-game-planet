import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/accessibility/game_announcer.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/features/games/imported/clash-of-geniuses/categories.dart';
import 'package:gameplanet/src/features/games/imported/clash-of-geniuses/cog_error_messages.dart';
import 'package:gameplanet/src/features/games/imported/clash-of-geniuses/game_panel.dart';
import 'package:gameplanet/src/features/games/imported/clash-of-geniuses/room_actions.dart'
    as cog_actions;
import 'package:gameplanet/src/shared/models/room.dart';

/// عقد إصلاحات «صراع العباقرة» (٢٠٢٦-١٠-٠٦).
///
/// كل اختبار هنا يحرس عطلًا مُصلَحًا فعلًا، لا سلوكًا نظريًا:
/// - تراجع إعادة الاتصال (كان الاتصال يموت بصمت بلا أي محاولة عودة).
/// - تعيين أخطاء الخادم الموحّد (كان مكرّرًا في موضعين وبصيغتين).
/// - طبقة الإيماءات (كانت تُطلق إعلانات فوق تنقّل قارئ الشاشة).
/// - استعادة الإجابة المسجّلة من اللقطة (كان يعود اللاعب فيرى الأزرار مفتوحة).
class _SilentAudio extends AudioFeedbackService {
  @override
  Future<void> play(AppSound sound, {double speed = 1.0}) async {}

  @override
  Future<void> startImportedGameLoop(
    String assetPath, {
    double relativeVolume = 1.0,
  }) async {}

  @override
  Future<void> stopImportedGameLoop() async {}

  @override
  Future<void> playImportedGameEffect(
    String assetPath, {
    double relativeVolume = 1.0,
    double speed = 1.0,
    ImportedGameAudioLayer? layer,
  }) async {}
}

class _RecordingAudio extends _SilentAudio {
  final List<String> played = [];
  @override
  Future<void> play(AppSound sound, {double speed = 1.0}) async {
    played.add(sound.name);
  }

  @override
  Future<void> startImportedGameLoop(
    String assetPath, {
    double relativeVolume = 1.0,
  }) async {
    played.add(assetPath);
  }

  @override
  Future<void> playImportedGameEffect(
    String assetPath, {
    double relativeVolume = 1.0,
    double speed = 1.0,
    ImportedGameAudioLayer? layer,
  }) async {
    played.add(assetPath);
  }
}

/// ناطق يسجّل ما قيل بدل أن ينطق فعلًا — فيصير الإعلان قابلًا للقياس.
class _RecordingAnnouncer extends GameAnnouncer {
  final List<String> spoken = <String>[];

  @override
  Future<void> announce(
    String message, {
    AnnouncePriority priority = AnnouncePriority.normal,
  }) async {
    spoken.add(message);
  }
}

void main() {
  setUpAll(() async {
    final loader = FontLoader('Roboto')
      ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-Regular.ttf'));
    await loader.load();
  });
  group('تراجع إعادة الاتصال', () {
    test('المهل تتضاعف ثم تثبت عند الحد الأقصى', () {
      expect(clashReconnectDelay(0), const Duration(seconds: 1));
      expect(clashReconnectDelay(1), const Duration(seconds: 2));
      expect(clashReconnectDelay(2), const Duration(seconds: 4));
      expect(clashReconnectDelay(3), const Duration(seconds: 8));
    });

    test('لا تتجاوز الحد الأقصى مهما كثرت المحاولات', () {
      for (var attempt = 4; attempt < 30; attempt++) {
        expect(
          clashReconnectDelay(attempt),
          kClashReconnectMaxDelay,
          reason: 'المحاولة رقم $attempt',
        );
      }
    });
  });

  group('تعيين أخطاء الخادم', () {
    test('رمز معروف يعطي مفتاحه المعجمي', () {
      expect(
        cogErrorMessage('owner_only_can_start').key,
        'بدء المباراة متاح لمالك الغرفة فقط.',
      );
      expect(
        cogErrorMessage('bots_locked_during_match').key,
        'لا يمكن إضافة البوتات أو حذفها أثناء المباراة الجارية. أوقف المباراة أولاً.',
      );
    });

    test('رمز مجهول يسقط إلى قالب عام يحمل الرمز نفسه', () {
      final message = cogErrorMessage('some_future_code');
      expect(message.key, 'تعذر تنفيذ الإجراء: {msg}');
      expect(message.values['msg'], 'some_future_code');
    });

    test('النصّ يُترجم فعلًا بلغة الواجهة لا يُعرض رمزًا خامًا', () {
      final english = cogErrorText(
        AppStrings.forLanguageCode('en'),
        'illegal_answer_rejected',
      );
      expect(english, isNot(contains('illegal_answer_rejected')));
      expect(english, contains('not recorded'));

      final arabic = cogErrorText(
        AppStrings.forLanguageCode('ar'),
        'game_paused',
      );
      expect(arabic, contains('موقوفة مؤقتاً'));
    });

    test('كل رموز الخادم المعروفة مفتاحها نصّ عربي لا رمز تقني', () {
      const codes = <String>[
        'owner_only_can_start',
        'owner_only',
        'owner_only_can_replace',
        'minimum_two_players_required',
        'too_many_players_without_spectator',
        'game_already_running',
        'max_players_reached',
        'bots_locked_during_match',
        'game_paused',
        'not_an_active_player',
        'invalid_question_id',
        'illegal_answer_rejected',
        'missing_ids',
        // أوامر الإشراف: كانت بلا نصّ فتُعرض خامّة أو بجملة لا تخصّها.
        'match_in_progress',
        'bot_not_found',
        'bot_not_banned',
        'no_available_bot',
        'outgoing_player_not_found',
        'replacement_rejects_spectator_or_active_member',
        'replacement_rejects_unsafe_transition',
        'not_connected',
        'unknown_message_type',
        'invalid_json',
        'room_membership_required',
        'unauthenticated',
        'game_not_configured',
        'invalid_room',
        'method_not_allowed',
      ];
      for (final code in codes) {
        final message = cogErrorMessage(code);
        expect(
          message.key,
          isNot(equals(code)),
          reason: 'الرمز $code ما زال يُعرض خامًا للمستخدم',
        );
        expect(message.key, contains(' '), reason: 'الرمز $code بلا نصّ مفهوم');
      }
    });
  });

  group('طبقة إيماءات صراع العباقرة', () {
    testWidgets('السحب لأسفل يطلب الوقت', (tester) async {
      final gestures = <String>[];
      await tester.pumpWidget(_layer(gestures.add));
      final origin = tester.getTopLeft(find.byType(CogGestureLayer));
      final gesture = await tester.startGesture(
        origin + const Offset(100, 60),
        pointer: 11,
      );
      await gesture.moveBy(const Offset(0, 48));
      await gesture.up();
      await tester.pump();

      expect(gestures, <String>['down']);
    });

    testWidgets('السحب لأعلى يطلب نقاط البقاء', (tester) async {
      final gestures = <String>[];
      await tester.pumpWidget(_layer(gestures.add));
      final origin = tester.getTopLeft(find.byType(CogGestureLayer));
      final gesture = await tester.startGesture(
        origin + const Offset(100, 120),
        pointer: 21,
      );
      await gesture.moveBy(const Offset(0, -48));
      await gesture.up();
      await tester.pump();

      expect(gestures, <String>['up']);
    });

    testWidgets('السحب لليمين يطلب رقم الجولة', (tester) async {
      final gestures = <String>[];
      await tester.pumpWidget(_layer(gestures.add));
      final origin = tester.getTopLeft(find.byType(CogGestureLayer));
      final gesture = await tester.startGesture(
        origin + const Offset(60, 100),
        pointer: 31,
      );
      await gesture.moveBy(const Offset(60, 1));
      await gesture.up();
      await tester.pump();

      expect(gestures, <String>['right']);
    });

    testWidgets('السحب لليسار يعيد قراءة السؤال', (tester) async {
      final gestures = <String>[];
      await tester.pumpWidget(_layer(gestures.add));
      final origin = tester.getTopLeft(find.byType(CogGestureLayer));
      final gesture = await tester.startGesture(
        origin + const Offset(160, 100),
        pointer: 41,
      );
      await gesture.moveBy(const Offset(-60, 1));
      await gesture.up();
      await tester.pump();

      expect(gestures, <String>['left']);
    });

    testWidgets('طبقة خاملة لا تُطلق شيئًا', (tester) async {
      final gestures = <String>[];
      await tester.pumpWidget(_layer(gestures.add, active: false));
      final origin = tester.getTopLeft(find.byType(CogGestureLayer));
      final gesture = await tester.startGesture(
        origin + const Offset(100, 60),
        pointer: 51,
      );
      await gesture.moveBy(const Offset(0, 48));
      await gesture.up();
      await tester.pump();

      expect(gestures, isEmpty);
    });
  });

  group('لوحة اللعبة مع لقطة محفوظة', () {
    late _RecordingAnnouncer announcer;

    setUp(() {
      announcer = _RecordingAnnouncer();
    });

    tearDown(() {
      GameLiveClient.disposeForRoom('cog-panel-restore-room');
      GameLiveClient.disposeForRoom('cog-panel-fresh-room');
    });

    testWidgets('الإجابة المسجّلة تُستعاد فتُقفل الخيارات بعد عودة الاتصال', (
      tester,
    ) async {
      final room = _room('cog-panel-restore-room');
      GameLiveClient.getForRoom(room).snapshot = _snapshot(myAnswer: 1);

      await _pumpPanel(tester, room, announcer);

      expect(find.text('ما هي عاصمة فرنسا؟'), findsOneWidget);
      final buttons = tester
          .widgetList<FilledButton>(find.byType(FilledButton))
          .toList();
      expect(buttons, hasLength(3));
      for (final button in buttons) {
        expect(
          button.onPressed,
          isNull,
          reason: 'الإجابة مسجّلة مسبقًا فيجب أن تكون الخيارات مقفلة',
        );
      }
      expect(announcer.spoken.join(' '), contains('ما هي عاصمة فرنسا؟'));

      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('بلا إجابة مسجّلة تبقى الخيارات مفتوحة', (tester) async {
      final room = _room('cog-panel-fresh-room');
      GameLiveClient.getForRoom(room).snapshot = _snapshot(myAnswer: null);

      await _pumpPanel(tester, room, announcer);

      final buttons = tester
          .widgetList<FilledButton>(find.byType(FilledButton))
          .toList();
      expect(buttons, hasLength(3));
      for (final button in buttons) {
        expect(button.onPressed, isNotNull);
      }

      await tester.pumpWidget(const SizedBox());
    });
  });

  group('رسائل البروتوكول معلنة في العميل', () {
    test('remove_player ضمن رسائل العميل إلى الخادم', () {
      // الغرفة المشتركة تنادي `handleMemberRemoved` عند طرد عضو، وهي تُرسل
      // `remove_player`. وغيابها من هذه القائمة يعني رسالة يرسلها العميل ولا
      // يعترف بها عقده المعلن.
      expect(GameLiveClient.protocolClientMessages, contains('remove_player'));
      expect(GameLiveClient.protocolClientMessages, contains('replace_player'));
      expect(GameLiveClient.protocolClientMessages, contains('ban_bot'));
      expect(GameLiveClient.protocolClientMessages, contains('unban_bot'));
    });

    testWidgets('أحداث البوت تُعيد أصوات الطرد والحظر المميزة', (tester) async {
      late BuildContext capturedContext;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      final kicked = cog_actions.announcementFor(
        context: capturedContext,
        event: const {'type': 'bot_removed', 'botId': 'bot_1'},
      );
      final banned = cog_actions.announcementFor(
        context: capturedContext,
        event: const {'type': 'bot_room_banned', 'botId': 'bot_1'},
      );
      final unbanned = cog_actions.announcementFor(
        context: capturedContext,
        event: const {'type': 'bot_room_unbanned', 'botId': 'bot_1'},
      );
      expect(kicked?.sound, AppSound.roomMemberKicked);
      expect(banned?.sound, AppSound.roomMemberBanned);
      expect(unbanned, isNotNull);
    });

    test('لا رسالة مكرّرة في العقد', () {
      final messages = GameLiveClient.protocolClientMessages;
      expect(messages.toSet(), hasLength(messages.length));
    });
  });

  group('أحداث الخادم في اللوحة', () {
    late _RecordingAnnouncer announcer;

    setUp(() {
      announcer = _RecordingAnnouncer();
    });

    tearDown(() {
      GameLiveClient.disposeForRoom('cog-events-room');
      GameLiveClient.disposeForRoom('cog-lock-room');
    });

    testWidgets('مغادرة لاعب آخر تُعلَن باسمه', (tester) async {
      final room = _room('cog-events-room');
      final client = GameLiveClient.getForRoom(room);
      client.snapshot = _snapshot(myAnswer: null);
      await _pumpPanel(tester, room, announcer);

      client.emitEventForTest(<String, dynamic>{
        'type': 'player_removed',
        'playerId': 'player-2',
        'playerName': 'سالم',
      });
      await tester.pump();

      expect(announcer.spoken.join(' '), contains('غادر سالم المباراة.'));

      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('إزالة اللاعب نفسه تخاطبه ولا تسمّيه غائبًا', (tester) async {
      final room = _room('cog-events-room');
      final client = GameLiveClient.getForRoom(room);
      client.snapshot = _snapshot(myAnswer: null);
      await _pumpPanel(tester, room, announcer);

      client.emitEventForTest(<String, dynamic>{
        'type': 'player_removed',
        'playerId': 'player-1',
        'playerName': 'المالك',
      });
      await tester.pump();

      final spoken = announcer.spoken.join(' ');
      expect(spoken, contains('أنت لست لاعباً في هذه المباراة.'));
      expect(spoken, isNot(contains('غادر')));

      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('إقرار الخادم باستلام الإجابة يُقفل الخيارات', (tester) async {
      final room = _room('cog-lock-room');
      final client = GameLiveClient.getForRoom(room);
      client.snapshot = _snapshot(myAnswer: null);
      await _pumpPanel(tester, room, announcer);

      var buttons = tester
          .widgetList<FilledButton>(find.byType(FilledButton))
          .toList();
      expect(buttons, hasLength(3));
      for (final button in buttons) {
        expect(button.onPressed, isNotNull, reason: 'لم تُجب بعد');
      }

      client.emitEventForTest(<String, dynamic>{
        'type': 'answer_submitted',
        'playerId': 'player-1',
      });
      await tester.pump();
      // **إطار ثانٍ مقصود.** أحداث العميل تصل عبر بثّ غير متزامن، فيقع
      // `setState` بعد انتهاء الإطار الأول — والمنتج يُجدول الإطار التالي
      // بنفسه (`setState` يطلب إطاراً). و`pump()` واحدة لا تُنفّذه.
      // ولا يُستعمل `pumpAndSettle` هنا: عدّاد الجولة مؤقّت دوري يجدول
      // إطارات بلا توقف فينتهي بمهلة.
      await tester.pump();

      buttons = tester
          .widgetList<FilledButton>(find.byType(FilledButton))
          .toList();
      for (final button in buttons) {
        expect(button.onPressed, isNull, reason: 'الخادم سجّل الإجابة');
      }

      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('إقرار إجابة لاعب آخر لا يُقفل خياراتي', (tester) async {
      final room = _room('cog-lock-room');
      final client = GameLiveClient.getForRoom(room);
      client.snapshot = _snapshot(myAnswer: null);
      await _pumpPanel(tester, room, announcer);

      client.emitEventForTest(<String, dynamic>{
        'type': 'answer_submitted',
        'playerId': 'player-2',
      });
      await tester.pump();

      final buttons = tester
          .widgetList<FilledButton>(find.byType(FilledButton))
          .toList();
      for (final button in buttons) {
        expect(
          button.onPressed,
          isNotNull,
          reason: 'إجابة غيري لا تُقفل خياراتي',
        );
      }

      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('انقطاع الاتصال ثم العودة يفكّ قفل الإجابة إن لم تُسجَّل', (
      tester,
    ) async {
      // **العطل الذي يحرسه هذا الاختبار.** قفل الخيارات يُوضع عند اللمس
      // (متفائل) قبل أن يُعرف هل وصلت الإجابة. فإن انقطعت القناة ولم تصل، بقي
      // `_isAnswerSubmitted` صحيحًا؛ واللوحة تختفي أثناء الانقطاع ثم تعود مع
      // أول لقطة — فتُعرض الخيارات **كلها معطَّلة** إلى آخر الجولة، ويسمع
      // اللاعب «فقد الاتصال…» ثم «تم استعادة الاتصال.» ثم لا يجد وسيلة للإجابة
      // ولا سببًا مفهومًا. والآن تُفكّ هذه الحالة عند الانقطاع، واللقطة هي
      // الحكم: بلا `myAnswer` تبقى الخيارات مفتوحة.
      final room = _room('cog-lock-room');
      final client = GameLiveClient.getForRoom(room);
      client.snapshot = _snapshot(myAnswer: null);
      await _pumpPanel(tester, room, announcer);

      client.emitEventForTest(<String, dynamic>{
        'type': 'answer_submitted',
        'playerId': 'player-1',
      });
      await tester.pump();
      await tester.pump();
      var buttons = tester
          .widgetList<FilledButton>(find.byType(FilledButton))
          .toList();
      expect(buttons.first.onPressed, isNull, reason: 'مقفلة بعد الإقرار');

      client.emitEventForTest(<String, dynamic>{'type': 'connection_lost'});
      await tester.pump();
      await tester.pump();
      expect(announcer.spoken.join(' '), contains('فقد الاتصال'));
      expect(
        find.byType(FilledButton),
        findsNothing,
        reason: 'اللوحة تختفي كلها أثناء الانقطاع',
      );

      // العودة: لقطة من الخادم لا تحمل إجابة مسجّلة.
      client.snapshot = _snapshot(myAnswer: null);
      client.emitEventForTest(<String, dynamic>{
        'type': 'snapshot',
        'state': _snapshot(myAnswer: null),
      });
      await tester.pump();
      await tester.pump();

      buttons = tester
          .widgetList<FilledButton>(find.byType(FilledButton))
          .toList();
      expect(buttons, hasLength(3));
      for (final button in buttons) {
        expect(
          button.onPressed,
          isNotNull,
          reason: 'لم تُسجَّل إجابة، فيجب أن يستطيع اللاعب الإجابة',
        );
      }

      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('العودة مع إجابة مسجّلة تُبقي الخيارات مقفلة', (tester) async {
      // الوجه الآخر: لو سجّل الخادم الإجابة فعلًا قبل الانقطاع، فاللقطة تُعيد
      // القفل — فلا يُفتح باب إجابة مزدوجة بفكّ القفل عند الانقطاع.
      final room = _room('cog-lock-room');
      final client = GameLiveClient.getForRoom(room);
      client.snapshot = _snapshot(myAnswer: null);
      await _pumpPanel(tester, room, announcer);

      client.emitEventForTest(<String, dynamic>{'type': 'connection_lost'});
      await tester.pump();
      await tester.pump();

      client.emitEventForTest(<String, dynamic>{
        'type': 'snapshot',
        'state': _snapshot(myAnswer: 1),
      });
      await tester.pump();
      await tester.pump();

      final buttons = tester
          .widgetList<FilledButton>(find.byType(FilledButton))
          .toList();
      expect(buttons, hasLength(3));
      for (final button in buttons) {
        expect(button.onPressed, isNull, reason: 'الإجابة مسجّلة في الخادم');
      }

      await tester.pumpWidget(const SizedBox());
    });
  });
  testWidgets('snapshot resets an old answer and reveal for the next round', (
    tester,
  ) async {
    final room = _room('cog-regression-next');
    final client = GameLiveClient.getForRoom(room);
    client.snapshot = _snapshot(myAnswer: 1);
    await _pumpPanel(tester, room, _RecordingAnnouncer());
    client.emitEventForTest({'type': 'round_result', 'correctAnswerIndex': 0});
    await tester.pump();
    final next = _snapshot(myAnswer: null);
    next['currentRound'] = 3;
    next['question'] = <String, dynamic>{
      'id': 'next',
      'prompt': 'Next question',
      'options': ['A', 'B', 'C'],
    };
    client.emitEventForTest({'type': 'snapshot', 'state': next});
    await tester.pump();
    expect(
      tester
          .widgetList<FilledButton>(find.byType(FilledButton))
          .every((button) => button.onPressed != null),
      isTrue,
    );
    await expectLater(
      find.byType(GamePanel),
      matchesGoldenFile('goldens/cog-next-round.png'),
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpWidget(const SizedBox());
    GameLiveClient.disposeForRoom(room.id);
  });

  testWidgets('revealed snapshot restores disabled answers', (tester) async {
    final room = _room('cog-regression-reveal');
    final client = GameLiveClient.getForRoom(room);
    final state = _snapshot(myAnswer: null);
    state['roundState'] = 'revealed';
    (state['question'] as Map<String, dynamic>)['correctAnswerIndex'] = 1;
    client.snapshot = state;
    await _pumpPanel(tester, room, _RecordingAnnouncer());
    expect(
      tester
          .widgetList<FilledButton>(find.byType(FilledButton))
          .every((button) => button.onPressed == null),
      isTrue,
    );
    await tester.pumpWidget(const SizedBox());
    GameLiveClient.disposeForRoom(room.id);
  });
  for (final serverOnly in [false, true]) {
    testWidgets('spectator stays blank and silent (serverOnly=$serverOnly)', (
      tester,
    ) async {
      var room = _room('cog-spectator-v3-$serverOnly');
      if (!serverOnly) {
        room = room.copyWith(
          members: [room.members.first.copyWith(isGameListener: true)],
        );
      }
      final client = GameLiveClient.getForRoom(room);
      final announcer = _RecordingAnnouncer();
      final audio = _RecordingAudio();
      client.snapshot = _snapshot(myAnswer: 1)..['isSpectator'] = serverOnly;
      await _pumpPanel(tester, room, announcer, audio: audio);
      for (final event in [
        {'type': 'game_started'},
        {
          'type': 'new_round',
          'question': _snapshot(myAnswer: null)['question'],
        },
        {'type': 'round_result', 'correctAnswerIndex': 1},
        {'type': 'game_paused'},
        {'type': 'game_resumed'},
        {'type': 'match_won', 'winnerName': 'Hidden winner'},
      ]) {
        client.emitEventForTest(event);
      }
      client.handleGesture('left');
      client.handleGesture('up');
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(Card), findsNothing);
      expect(find.byType(CogGestureLayer), findsNothing);
      expect(find.text('ما هي عاصمة فرنسا؟'), findsNothing);
      expect(announcer.spoken, isEmpty);
      expect(audio.played, isEmpty);
      if (serverOnly) {
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/cog-spectator-v3.png'),
        );
      }
      await tester.pumpWidget(const SizedBox());
      GameLiveClient.disposeForRoom(room.id);
    });
  }

  for (final serverOnly in [false, true]) {
    testWidgets('spectator hears only content-free ambience (serverOnly=$serverOnly)', (
      tester,
    ) async {
      var room = _room('cog-spectator-ambience-$serverOnly');
      if (!serverOnly) {
        room = room.copyWith(
          members: [room.members.first.copyWith(isGameListener: true)],
        );
      }
      final client = GameLiveClient.getForRoom(room);
      final announcer = _RecordingAnnouncer();
      final audio = _RecordingAudio();
      client.snapshot = _snapshot(myAnswer: null)..['isSpectator'] = serverOnly;
      await _pumpPanel(tester, room, announcer, audio: audio);
      client.emitEventForTest({
        'type': 'spectator_ambience',
        'phase': 'game_started',
      });
      client.emitEventForTest({
        'type': 'spectator_ambience',
        'phase': 'round_started',
        'remainingSeconds': 12,
      });
      await tester.pump(const Duration(seconds: 1));
      client.emitEventForTest({'type': 'spectator_ambience', 'phase': 'paused'});
      client.emitEventForTest({
        'type': 'spectator_ambience',
        'phase': 'resumed',
        'remainingSeconds': 5,
      });
      // البدء من نافذة الثواني الأخيرة حتى تُسمع التكتكة مع أول نبضة.
      await tester.pump(const Duration(seconds: 1));
      client.emitEventForTest({
        'type': 'spectator_ambience',
        'phase': 'round_ended',
      });
      client.emitEventForTest({
        'type': 'spectator_ambience',
        'phase': 'match_finished',
      });
      await tester.pump(const Duration(seconds: 1));
      // الأصوات مؤثرات أجواء فقط: لا صوت إجابة ولا إقصاء ولا نتيجة.
      expect(
        audio.played.every(
          (p) => !p.contains('answer_') && !p.contains('player_eliminated'),
        ),
        isTrue,
      );
      expect(audio.played.any((p) => p.contains('round_start.wav')), isTrue);
      expect(audio.played.any((p) => p.contains('round_end.wav')), isTrue);
      expect(audio.played.any((p) => p.contains('cog_pause.wav')), isTrue);
      expect(audio.played.any((p) => p.contains('cog_resume.wav')), isTrue);
      expect(audio.played.any((p) => p.contains('timer_tick.wav')), isTrue);
      expect(audio.played.any((p) => p.contains('bg_music.ogg')), isTrue);
      // لا نطق للمتفرّج ولا أي محتوى مرئي للمباراة.
      expect(announcer.spoken, isEmpty);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(CogGestureLayer), findsNothing);
      expect(find.text('ما هي عاصمة فرنسا؟'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      GameLiveClient.disposeForRoom(room.id);
    });
  }

  testWidgets('solo elimination is announced as no winner instead of a tie', (
    tester,
  ) async {
    final room = _room('cog-solo-loss-v2');
    final client = GameLiveClient.getForRoom(room);
    final announcer = _RecordingAnnouncer();
    client.snapshot = _snapshot(myAnswer: null);
    await _pumpPanel(tester, room, announcer);
    client.emitEventForTest({
      'type': 'match_won',
      'winnerId': null,
      'allEliminated': true,
      'maxScore': 0,
    });
    await tester.pumpAndSettle();
    expect(find.text('حظ موفق في المرة القادمة'), findsOneWidget);
    expect(announcer.spoken.any((text) => text.contains('دون فائز')), isTrue);
    await tester.pumpWidget(const SizedBox());
    GameLiveClient.disposeForRoom(room.id);
  });

  group('الحدّان الأدنى والأقصى لعدد المتسابقين (من 2 إلى 4 لاعبين)', () {
    Room makeRoomWith({required int activeHumans, int spectators = 0}) {
      final members = <RoomMember>[
        for (int i = 0; i < activeHumans; i++)
          RoomMember(
            userId: 'u-$i',
            displayName: 'لاعب $i',
            handle: '@u$i',
            role: i == 0 ? RoomMemberRole.owner : RoomMemberRole.member,
            joinedAt: DateTime(2026, 1, 1),
          ),
        for (int i = 0; i < spectators; i++)
          RoomMember(
            userId: 's-$i',
            displayName: 'متفرج $i',
            handle: '@s$i',
            role: RoomMemberRole.member,
            isGameListener: true,
            joinedAt: DateTime(2026, 1, 1),
          ),
      ];
      return Room(
        id: 'cog-limits-room',
        name: 'اختبار عدد اللاعبين',
        ownerId: 'u-0',
        ownerDisplayName: 'المالك',
        topic: 'اختبار',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        type: RoomTableType.clashOfGeniuses,
        members: members,
        createdAt: DateTime(2026, 1, 1),
      );
    }

    test('ترفض البدء بلاعب واحد دون بوت وترشد لإضافة بوت أو لاعب ثانٍ باللغات الأربع', () {
      final key = cog_actions.validateClashStartContestants(
        room: makeRoomWith(activeHumans: 1),
        bots: const [],
      );
      expect(
        key,
        'اللعبة تدعم من 2 إلى 4 لاعبين. يرجى إضافة بوت أو انتظار انضمام لاعب آخر.',
      );
      for (final lang in ['ar', 'en', 'fr', 'es']) {
        final localized = cogErrorText(
          AppStrings.forLanguageCode(lang),
          'minimum_two_players_required',
        );
        expect(localized, contains('2'));
        expect(localized, contains('4'));
      }
    });

    test('تقبل البدء بلاعب واحد وبوت واحد أو بلاعبين أو أربعة مع متفرجين', () {
      expect(
        cog_actions.validateClashStartContestants(
          room: makeRoomWith(activeHumans: 1),
          bots: const [
            {'id': 'bot_1', 'displayName': 'Bot 1'},
          ],
        ),
        isNull,
      );
      expect(
        cog_actions.validateClashStartContestants(
          room: makeRoomWith(activeHumans: 2),
          bots: const [],
        ),
        isNull,
      );
      expect(
        cog_actions.validateClashStartContestants(
          room: makeRoomWith(activeHumans: 4, spectators: 3),
          bots: const [],
        ),
        isNull,
      );
    });

    test('ترفض البدء بأكثر من 4 متسابقين غير متفرجين وترشد لتفعيل المتفرج باللغات الأربع', () {
      final keyHumanOverflow = cog_actions.validateClashStartContestants(
        room: makeRoomWith(activeHumans: 5),
        bots: const [],
      );
      expect(
        keyHumanOverflow,
        'اللعبة تدعم من 2 إلى 4 لاعبين فقط. يرجى من اللاعبين الزائدين تفعيل وضع المتفرج.',
      );
      final keyBotOverflow = cog_actions.validateClashStartContestants(
        room: makeRoomWith(activeHumans: 3),
        bots: const [
          {'id': 'bot_1'},
          {'id': 'bot_2'},
        ],
      );
      expect(keyBotOverflow, keyHumanOverflow);

      for (final lang in ['ar', 'en', 'fr', 'es']) {
        final localized = cogErrorText(
          AppStrings.forLanguageCode(lang),
          'too_many_players_without_spectator',
        );
        expect(localized, contains('2'));
        expect(localized, contains('4'));
      }
    });
  });

  group('الأرواح المتناسبة وفرصة العودة وجولات الحسم في الواجهة', () {
    test('تناسب الأرواح مع الجولات يطابق الجدول المعتمد (10→4 .. 30→8)', () {
      expect(cog_actions.clashStartingLivesForRounds(10), 4);
      expect(cog_actions.clashStartingLivesForRounds(15), 5);
      expect(cog_actions.clashStartingLivesForRounds(20), 6);
      expect(cog_actions.clashStartingLivesForRounds(25), 7);
      expect(cog_actions.clashStartingLivesForRounds(30), 8);
    });

    testWidgets('تُعلَن العودة (+1) وبدء جولات الحسم بوضوح عبر القناة الصوتية', (
      tester,
    ) async {
      final room = _room('cog-comeback-decider-ui');
      final client = GameLiveClient.getForRoom(room);
      final announcer = _RecordingAnnouncer();
      final audio = _SilentAudio();
      client.snapshot = <String, dynamic>{
        'roomId': room.id,
        'status': 'in_progress',
        'currentRound': 10,
        'totalRounds': 10,
        'configuredRounds': 10,
        'startingLives': 4,
        'isDeciderRound': false,
        'roundState': 'answering',
        'remainingSeconds': 12,
        'question': <String, dynamic>{
          'id': 'q_10',
          'prompt': 'سؤال الجولة العاشرة',
          'options': <String>['أ', 'ب', 'ج'],
        },
        'players': <String>['player-1', 'player-2'],
        'bots': <dynamic>[],
        'scores': <String, dynamic>{'player-1': 2, 'player-2': 2},
        'streaks': <String, dynamic>{'player-1': 3, 'player-2': 0},
        'isSpectator': false,
        'myAnswer': 0,
        'winnerId': null,
        'paused': false,
      };
      await _pumpPanel(tester, room, announcer, audio: audio);

      expect(find.text('الأرواح: 2 / 4'), findsOneWidget);
      expect(find.text('سلسلة العودة: 3 / 4'), findsOneWidget);

      client.emitEventForTest({
        'type': 'round_result',
        'roundNumber': 10,
        'correctAnswerIndex': 0,
        'startingLives': 4,
        'scores': <String, dynamic>{'player-1': 3, 'player-2': 3},
        'streaks': <String, dynamic>{'player-1': 0, 'player-2': 0},
        'comebacks': <Map<String, dynamic>>[
          <String, dynamic>{
            'playerId': 'player-1',
            'playerName': 'المالك',
            'newScore': 3,
            'maxLives': 4,
          },
        ],
        'isDeciderRound': true,
        'deciderStarted': true,
        'deciderClashSurvived': false,
        'playerResults': <String, dynamic>{
          'player-1': <String, dynamic>{
            'name': 'المالك',
            'isCorrect': true,
            'points': 3,
            'isEliminated': false,
          },
        },
      });
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('الأرواح: 3 / 4'), findsOneWidget);
      expect(
        find.text('جولات الحسم — دون عودة أرواح حتى حسم الفائز'),
        findsOneWidget,
      );
      expect(
        announcer.spoken.any((s) => s.contains('استعدت روحاً (+1)')),
        isTrue,
      );
      expect(
        announcer.spoken.any((s) => s.contains('جولات الحسم')),
        isTrue,
      );

      await tester.pumpWidget(const SizedBox());
      GameLiveClient.disposeForRoom(room.id);
    });

    test('رسائل أخطاء وضع الفرق مترجمة عبر اللغات الأربع', () {
      for (final code in const ['ar', 'en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(code);
        for (final key in const [
          'team_requires_four_contestants',
          'invalid_team_setup',
          'not_your_turn',
        ]) {
          final text = cogErrorText(strings, key);
          expect(text, isNotEmpty);
          expect(text.contains(key), isFalse, reason: '$code missing $key');
        }
      }
    });

    testWidgets(
      'الزميل المنتظر في وضع الفرق 2 ضد 2 لا يرى السؤال ولا المؤقت ويرى طرفي المواجهة',
      (tester) async {
        final room = _room('cog-teams-bench-room');
        final client = GameLiveClient.getForRoom(room);
        final announcer = _RecordingAnnouncer();
        final audio = _RecordingAudio();
        client.snapshot = <String, dynamic>{
          'roomId': room.id,
          'status': 'in_progress',
          'currentRound': 2,
          'totalRounds': 10,
          'configuredRounds': 10,
          'startingLives': 4,
          'isDeciderRound': false,
          'roundState': 'answering',
          'remainingSeconds': 14,
          'teamMode': 'teams',
          'myTeamId': 'team_one',
          'isTurnActive': false,
          'activeDuelists': <Map<String, dynamic>>[
            <String, dynamic>{'id': 'p2', 'name': 'أحمد', 'teamId': 'team_one'},
            <String, dynamic>{'id': 'p4', 'name': 'سارة', 'teamId': 'team_two'},
          ],
          'teams': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'team_one',
              'name': 'المالك / أحمد',
              'memberIds': <String>['player-1', 'p2'],
              'score': 4,
              'streak': 1,
              'eliminated': false,
            },
            <String, dynamic>{
              'id': 'team_two',
              'name': 'كريم / سارة',
              'memberIds': <String>['p3', 'p4'],
              'score': 3,
              'streak': 0,
              'eliminated': false,
            },
          ],
          'question': null,
          'players': <String>['player-1', 'p2', 'p3', 'p4'],
          'bots': <dynamic>[],
          'scores': <String, dynamic>{
            'player-1': 4,
            'p2': 4,
            'p3': 3,
            'p4': 3,
          },
          'isSpectator': false,
          'myAnswer': null,
          'winnerId': null,
          'paused': false,
        };

        await _pumpPanel(tester, room, announcer, audio: audio);

        // يرى بطاقة الانتظار وطرفي المواجهة وأرواح الفريقين، ولا يرى أي زر خيارات.
        expect(find.text('دور مواجهة أخرى — انتظر دورك'), findsOneWidget);
        expect(find.text('أحمد ضد سارة'), findsOneWidget);
        expect(find.text('أرواح فريقك: 4 / 4'), findsOneWidget);
        expect(find.text('فريق الخصم: 3 / 4'), findsOneWidget);
        expect(find.byType(FilledButton), findsNothing);

        // مرور الثواني لا يطلق تكتكة العداد للزميل المنتظر.
        await tester.pump(const Duration(seconds: 15));
        expect(
          audio.played.any((p) => p.contains('timer_tick.wav')),
          isFalse,
        );

        // سحب لليسار يخبر المنتظر أن السؤال مخفي، وسحب لأعلى يعلن أرواح الفرق.
        announcer.spoken.clear();
        await tester.fling(
          find.byType(CogGestureLayer),
          const Offset(-250, 0),
          1200,
        );
        await tester.pump();
        expect(
          announcer.spoken.any((s) => s.contains('السؤال مخفي عنك')),
          isTrue,
        );

        announcer.spoken.clear();
        await tester.fling(
          find.byType(CogGestureLayer),
          const Offset(0, -250),
          1200,
        );
        await tester.pump();
        expect(
          announcer.spoken.any((s) => s.contains('أرواح الفرق')),
          isTrue,
        );

        await tester.pumpWidget(const SizedBox());
        GameLiveClient.disposeForRoom(room.id);
      },
    );

    testWidgets(
      'المتسابق النشط في وضع الفرق يسمع دور المواجهة والعودة الجماعية وفوز الفريق',
      (tester) async {
        final room = _room('cog-teams-active-room');
        final client = GameLiveClient.getForRoom(room);
        final announcer = _RecordingAnnouncer();
        client.snapshot = <String, dynamic>{
          'roomId': room.id,
          'status': 'in_progress',
          'currentRound': 0,
          'totalRounds': 10,
          'configuredRounds': 10,
          'startingLives': 4,
          'teamMode': 'teams',
          'myTeamId': 'team_one',
          'isTurnActive': false,
          'teams': <Map<String, dynamic>>[],
          'question': null,
          'players': <String>['player-1', 'p2', 'p3', 'p4'],
          'bots': <dynamic>[],
          'scores': <String, dynamic>{},
          'isSpectator': false,
        };
        await _pumpPanel(tester, room, announcer);

        client.emitEventForTest(<String, dynamic>{
          'type': 'new_round',
          'roundNumber': 1,
          'totalRounds': 10,
          'configuredRounds': 10,
          'startingLives': 4,
          'isDeciderRound': false,
          'teamMode': 'teams',
          'myTeamId': 'team_one',
          'isTurnActive': true,
          'activeDuelists': <Map<String, dynamic>>[
            <String, dynamic>{'id': 'player-1', 'name': 'المالك', 'teamId': 'team_one'},
            <String, dynamic>{'id': 'p3', 'name': 'كريم', 'teamId': 'team_two'},
          ],
          'teams': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'team_one',
              'name': 'المالك / أحمد',
              'memberIds': <String>['player-1', 'p2'],
              'score': 4,
              'streak': 0,
            },
            <String, dynamic>{
              'id': 'team_two',
              'name': 'كريم / سارة',
              'memberIds': <String>['p3', 'p4'],
              'score': 4,
              'streak': 0,
            },
          ],
          'durationSeconds': 15,
          'question': <String, dynamic>{
            'id': 'q_team_1',
            'prompt': 'ما عاصمة مصر؟',
            'options': <String>['القاهرة', 'الإسكندرية', 'أسوان'],
          },
        });
        await tester.pump();
        expect(find.byType(FilledButton), findsNWidgets(3));
        expect(
          announcer.spoken.any((s) => s.contains('دورك الآن! أنت ضد كريم')),
          isTrue,
        );

        client.emitEventForTest(<String, dynamic>{
          'type': 'round_result',
          'roundNumber': 5,
          'correctAnswerIndex': 0,
          'teamMode': 'teams',
          'startingLives': 4,
          'isDeciderRound': false,
          'teams': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'team_one',
              'name': 'المالك / أحمد',
              'memberIds': <String>['player-1', 'p2'],
              'score': 4,
              'streak': 0,
            },
            <String, dynamic>{
              'id': 'team_two',
              'name': 'كريم / سارة',
              'memberIds': <String>['p3', 'p4'],
              'score': 3,
              'streak': 1,
            },
          ],
          'comebacks': <Map<String, dynamic>>[
            <String, dynamic>{
              'teamId': 'team_one',
              'teamName': 'المالك / أحمد',
              'newScore': 4,
              'maxLives': 4,
            },
          ],
          'playerResults': <String, dynamic>{},
        });
        await tester.pump(const Duration(seconds: 1));
        expect(
          announcer.spoken.any((s) => s.contains('استعاد فريقك روحاً (+1)')),
          isTrue,
        );

        client.emitEventForTest(<String, dynamic>{
          'type': 'match_won',
          'teamMode': 'teams',
          'winnerTeamId': 'team_one',
          'winnerTeamName': 'المالك / أحمد',
          'winnerMemberIds': <String>['player-1', 'p2'],
          'winnerId': 'team_one',
          'winnerName': 'المالك / أحمد',
          'maxScore': 4,
          'allEliminated': false,
        });
        await tester.pump();
        expect(find.text('مبروك الفوز'), findsOneWidget);
        expect(
          find.textContaining('الفريق الفائز هو المالك / أحمد'),
          findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox());
        GameLiveClient.disposeForRoom(room.id);
      },
    );

    testWidgets(
      'فترة القراءة (5 ثوانٍ) تخفي المؤقت الحقيقي أولاً ثم يظهر ويبدأ بعد انتهائها',
      (tester) async {
        final room = _room('cog-reading-timer-room');
        final client = GameLiveClient.getForRoom(room);
        final announcer = _RecordingAnnouncer();
        final audio = _RecordingAudio();

        await _pumpPanel(tester, room, announcer, audio: audio);

        client.emitEventForTest(<String, dynamic>{
          'type': 'game_started',
          'configuredRounds': 10,
          'startingLives': 4,
          'roundDurationSeconds': 15,
        });
        client.emitEventForTest(<String, dynamic>{
          'type': 'new_round',
          'roundNumber': 1,
          'totalRounds': 10,
          'configuredRounds': 10,
          'startingLives': 4,
          'isDeciderRound': false,
          'readingSeconds': 5,
          'durationSeconds': 15,
          'question': <String, dynamic>{
            'id': 'q_read_1',
            'prompt': 'ما هي عاصمة المغرب؟',
            'options': <String>['الرباط', 'الدار البيضاء', 'فاس'],
          },
        });
        await tester.pump();
        await tester.pump();

        // عند ظهور السؤال: يظهر السؤال والخيارات ويبقى المؤقت الحقيقي (15 ثانية) مخفياً.
        expect(find.text('ما هي عاصمة المغرب؟'), findsOneWidget);
        expect(find.byType(FilledButton), findsNWidgets(3));
        expect(find.text('15 ثانية'), findsNothing);

        // السحب للأسفل خلال فترة القراءة يوضّح أن المؤقت الفعلي سيبدأ بعد ثواني القراءة.
        announcer.spoken.clear();
        await tester.fling(
          find.byType(CogGestureLayer),
          const Offset(0, 250),
          1200,
        );
        await tester.pump();
        expect(
          announcer.spoken.any((s) => s.contains('فترة قراءة السؤال')),
          isTrue,
        );

        // مرور 4 ثوانٍ: ما زال المؤقت الحقيقي مخفياً ولم يبدأ العدّ ولا التكتكة.
        await tester.pump(const Duration(seconds: 4));
        expect(find.text('15 ثانية'), findsNothing);
        expect(
          audio.played.any((p) => p.contains('timer_tick.wav')),
          isFalse,
        );

        // بعد إتمام الثانية الخامسة: يظهر المؤقت الحقيقي (15 ثانية) ويبدأ العدّ.
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('15 ثانية'), findsOneWidget);
        expect(
          audio.played.any((p) => p.contains('timer_tick.wav')),
          isFalse,
        );

        // بعد 10 ثوانٍ إضافية يتبقّى 5 ثوانٍ من المؤقت الحقيقي وتبدأ التكتكة ونداء «أسرع!».
        await tester.pump(const Duration(seconds: 10));
        expect(find.text('5 ثانية'), findsOneWidget);
        expect(
          audio.played.any((p) => p.contains('timer_tick.wav')),
          isTrue,
        );
        expect(announcer.spoken.any((s) => s.contains('أسرع!')), isTrue);

        await tester.pumpWidget(const SizedBox());
        GameLiveClient.disposeForRoom(room.id);
      },
    );

    test('تطبيع لغة التطبيق لعميل صراع العباقرة يدعم كل أسماء وأكواد اللغات الأربع', () {
      expect(clashNormalizeLanguageCode('english'), 'en');
      expect(clashNormalizeLanguageCode('en'), 'en');
      expect(clashNormalizeLanguageCode('en_US'), 'en');
      expect(clashNormalizeLanguageCode('french'), 'fr');
      expect(clashNormalizeLanguageCode('fr-FR'), 'fr');
      expect(clashNormalizeLanguageCode('spanish'), 'es');
      expect(clashNormalizeLanguageCode('es'), 'es');
      expect(clashNormalizeLanguageCode('arabic'), 'ar');
      expect(clashNormalizeLanguageCode(null), 'ar');

      final room = _room('cog-lang-normalize-room');
      final client = GameLiveClient.getForRoom(room);
      client.setLanguageCode('en');
      expect(client.languageCode, 'en');
      client.setLanguageCode('french');
      expect(client.languageCode, 'fr');
      GameLiveClient.disposeForRoom(room.id);
    });

    test('المجالات النشطة تضم المالية واللغات وعلم النفس بترجمات اللغات الأربع', () {
      final ids = activeQuizCategories.map((c) => c.id).toList();
      expect(ids, containsAll(<String>['finance', 'languages', 'psychology']));
      for (final code in const <String>['ar', 'en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(code);
        for (final cat in activeQuizCategories) {
          final label = strings.text(cat.arabicName);
          expect(label.trim(), isNotEmpty);
          if (code != 'ar') {
            expect(label, isNot(cat.arabicName), reason: 'Missing $code translation for ${cat.id}');
          }
        }
      }
    });
  });
}

Map<String, dynamic> _snapshot({required int? myAnswer}) => <String, dynamic>{
  'roomId': 'cog-panel-restore-room',
  'status': 'in_progress',
  'currentRound': 2,
  'totalRounds': 10,
  'roundState': 'answering',
  'remainingSeconds': 12,
  'question': <String, dynamic>{
    'id': 'fin_0007',
    'prompt': 'ما هي عاصمة فرنسا؟',
    'options': <String>['باريس', 'ليون', 'مرسيليا'],
  },
  'players': <String>['player-1', 'player-2'],
  'bots': <dynamic>[],
  'scores': <String, dynamic>{'player-1': 9, 'player-2': 8},
  'isSpectator': false,
  'myAnswer': myAnswer,
  'winnerId': null,
  'paused': false,
};

Room _room(String id) => Room(
  id: id,
  name: 'غرفة صراع العباقرة',
  ownerId: 'player-1',
  ownerDisplayName: 'المالك',
  topic: 'اختبار',
  privacy: RoomPrivacy.public,
  requiresKnock: false,
  type: RoomTableType.clashOfGeniuses,
  members: <RoomMember>[
    RoomMember(
      userId: 'player-1',
      displayName: 'المالك',
      handle: '@owner',
      role: RoomMemberRole.owner,
      joinedAt: DateTime(2026, 1, 1),
    ),
  ],
  createdAt: DateTime(2026, 1, 1),
);

Future<void> _pumpPanel(
  WidgetTester tester,
  Room room,
  GameAnnouncer announcer, {
  AudioFeedbackService? audio,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        audioFeedbackProvider.overrideWithValue(audio ?? _SilentAudio()),
        gameAnnouncerProvider.overrideWithValue(announcer),
      ],
      child: MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: GamePanel(
            room: room,
            currentUserId: 'player-1',
            enableConnection: false,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Widget _layer(ValueChanged<String> onGesture, {bool active = true}) =>
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 240,
            height: 220,
            child: CogGestureLayer(
              active: active,
              onGesture: onGesture,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
