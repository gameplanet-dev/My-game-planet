import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gameplanet/src/core/accessibility/game_announcer.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/shared/models/room.dart';

import 'domino_sounds.dart';
import 'game_live_client.dart';

/// ── القطع: قراءة ومسك ──────────────────────────────────────────────────────
///
/// **والمنطق النقيّ هنا لا في الخادم وحده.** الخادم هو المرجع في قبول الحركة،
/// لكن اللوحة تحتاج الجواب **قبل** الإرسال لتعرف: هل تُلعب القطعة أصلاً، وهل
/// تلزمها جهة؟ ولو سألت الخادم في كل نقرة لَما سمع اللاعب جواباً إلا بعد رحلة
/// شبكة كاملة، ولسقطت النقرة صامتة عند أول انقطاع.

/// قطعة دومينو كما يرسلها الخادم: `{a, b, pips, id}`.
class DominoTile {
  const DominoTile({required this.a, required this.b});

  final int a;
  final int b;

  /// معرّف الخادم: `'a-b'` مرتّباً كما وُلدت المجموعة.
  String get id => '$a-$b';

  int get pips => a + b;

  /// يقرأ قطعة من JSON، ويعيد `null` لأي شكل لا يُعرض.
  ///
  /// **ولا يُرمى استثناء:** لقطة الخادم قد تصل بقطعة ناقصة الحقول أثناء
  /// إعادة نشر الخادم؛ ورميُ استثناء هناك يقتل بناء اللوحة كلها لأجل قطعة.
  static DominoTile? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final a = raw['a'];
    final b = raw['b'];
    if (a is! int || b is! int) return null;
    return DominoTile(a: a, b: b);
  }

  static List<DominoTile> listFrom(Object? raw) {
    if (raw is! List) return const <DominoTile>[];
    return raw.map(DominoTile.fromJson).whereType<DominoTile>().toList();
  }

  @override
  String toString() => id;
}

/// الجهات التي تُلعب عليها [tile] على طرفَي الطاولة.
///
/// **والطرفان المتساويان يعطيان جهتين:** إذا كان الطرفان ٣-٣ فالقطعة ٣-٤
/// تُلعب يميناً ويساراً، والخادم يرفض بلا جهة (`side_required`). فاللوحة تسأل
/// اللاعب بدل أن تختار عنه.
List<String> playableSidesFor(DominoTile tile, int? left, int? right) {
  // **الطاولة الفارغة (الثنائي):** أي قطعة تُلعب، بجهة واحدة فلا يُسأل اللاعب.
  if (left == null && right == null) return const <String>['left'];
  final sides = <String>[];
  if (left != null && (tile.a == left || tile.b == left)) sides.add('left');
  if (right != null && (tile.a == right || tile.b == right)) sides.add('right');
  return sides;
}

/// قيمة الطرف بعد لعب [tile] على [side] — لتُعرض في نافذة اختيار الجهة.
int? endValueAfter(DominoTile tile, String side, int? left, int? right) {
  final current = side == 'left' ? left : right;
  if (current == null) return null;
  return tile.a == current ? tile.b : tile.a;
}

/// مجموع نقاط اليد — يُعلَن للاعب عند الاستعلام وعند الجولة المقفلة.
int handPips(List<DominoTile> hand) =>
    hand.fold<int>(0, (sum, tile) => sum + tile.pips);

/// ── اللوحة ─────────────────────────────────────────────────────────────────

/// لوحة الدومينو داخل تفاصيل غرفة GamePlanet.
///
/// **الترتيب مقصود وهو طلب صاحب المشروع:** إجراءات الغرفة فوق (من الغرفة
/// نفسها)، ثم اللاعبون ونقاطهم، ثم الهدف الإجمالي، ثم الطاولة، ثم قطع يدك،
/// ثم الميكروفون (من الغرفة). واللوحة لا تبني شيئاً من إطار الغرفة.
///
/// **والواجهة أرقام لا زخرفة:** لا صور ولا ألوان لعب، لأن مستخدم التطبيق
/// كفيف أو ضعيف البصر، وكل بكسل لا يُنطق ضجيج.
///
/// **اللوحة لا تملك العميل ولا تُغلقه:** تأخذه من `GameLiveClient.getForRoom`
/// وتتركه حيّاً عند الخروج — شاشة الغرفة هي التي تُغلقه عبر `disposeForRoom`.
class GamePanel extends ConsumerStatefulWidget {
  const GamePanel({
    required this.room,
    required this.currentUserId,
    this.enableConnection = true,
    super.key,
  });

  final Room room;
  final String currentUserId;

  /// **`false` للاختبار وحده.**
  ///
  /// بناء اللوحة الحقيقية في اختبار بلا Firebase يحتاج تعطيل الاتصال: فتح
  /// المقبس يقرأ رمز `FirebaseAuth` ويرمي في بيئة الاختبار، فيصير أهمّ ما في
  /// التطبيق — وسوم الدلالات وحالة الانتظار — بلا حارس. ومسار الإنتاج لا
  /// يمرّر هذا المعامل فيبقى `true`.
  final bool enableConnection;

  @override
  ConsumerState<GamePanel> createState() => _GamePanelState();
}

class _GamePanelState extends ConsumerState<GamePanel> {
  late final GameLiveClient _client;
  late final StreamSubscription<Map<String, dynamic>> _eventSubscription;
  late final AudioFeedbackService _audioFeedback;
  late final GameAnnouncer _announcer;

  /// آخر رمز خطأ من الخادم، يُترجم عند العرض لا عند التخزين.
  String? _errorCode;

  /// هل أُعلن «دورك» لهذه النقلة؟ يمنع تكرار الإعلان عند كل لقطة.
  String _announcedTurnFor = '';

  /// آخر نتيجة جولة أعلنها الخادم، وتبقى معروضة حتى نهاية الجولة التالية.
  ///
  /// **ولا تُقرأ من اللقطة وحدها:** الخادم يصفّر `roundResult` عند توزيع
  /// الجولة الجديدة، فلو اعتمد العرض على اللقطة لم يبقَ أثرٌ لنقاط الجولة
  /// التي انتهت — وهي أهمّ ما يقرأه اللاعب بعد كل جولة. ويُحتفظ بها أيضاً
  /// احتياطاً لو عادت اللقطة بلا نتيجة (خادم أقدم أو إعادة تشغيل).
  Map<String, dynamic>? _lastRound;

  /// هل حُسمت المباراة؟ **يُثبَّت على الحدث لا على الحالة وحدها.**
  ///
  /// الحالة قد تعود `waiting` بعد مغادرة لاعب، فيضيع الحسم ويبدو أن المباراة
  /// لم تبدأ. والحدث `match_won` لا يُنسى.
  bool _matchFinished = false;

  /// فائز المباراة كما أعلنه الخادم.
  String _matchWinnerId = '';
  String _matchLoserId = '';

  /// مؤقّتات تسلسل الأصوات (كنس ثم نتيجة، طرقة ثم طرقتان)، تُلغى عند الخروج
  /// حتى لا يُسمع صوت جولةٍ غادرها اللاعب.
  final List<Timer> _soundTimers = <Timer>[];

  /// لحظة بدء المباراة، لتأخير خلط أول جولة عن صوت بدء اللعبة فلا يتراكبا.
  DateTime? _gameStartedAt;

  /// لا تُعرض نتيجة المباراة قبل هذه اللحظة: صوت الجولة أولًا، ثم أصوات
  /// نهاية المباراة المعتمدة كما هي.
  DateTime? _matchResultNotBefore;

  @override
  void initState() {
    super.initState();
    _audioFeedback = ref.read(audioFeedbackProvider);
    _announcer = ref.read(gameAnnouncerProvider);
    _client = GameLiveClient.getForRoom(widget.room);
    _eventSubscription = _client.events.listen(_onEvent);
    // **و`ensureConnected` لا `connect`.** العميل واحد لكل غرفة، والغرفة
    // تنادي الاتصال أيضاً؛ والنداء عبر المفرد الغامض يمنع مقبسين للغرفة.
    if (widget.enableConnection) unawaited(_client.ensureConnected());
  }

  // ── الأحداث ──────────────────────────────────────────────────────────────

  void _onEvent(Map<String, dynamic> event) {
    if (!mounted) return;
    final type = event['type'] as String?;
    final name = type == 'event' ? event['name'] as String? : type;

    switch (name) {
      case 'game_started':
        _gameStartedAt = DateTime.now();
        unawaited(_audioFeedback.play(AppSound.gameStarted));
        _clearResult();
        _announceKey('بدأت اللعبة');
        _announceEmptyTableStart(event);
        break;
      case 'game_paused':
        _announceKey('تم إيقاف اللعبة مؤقتاً');
        break;
      case 'game_resumed':
        _announceKey('تم استئناف اللعبة');
        break;
      case 'game_stopped':
        _clearResult();
        _announceKey('تم إيقاف اللعبة');
        break;
      case 'round_started':
        // **خلط القطع بداية كل جولة.** وعند أول جولة يأتي بعد صوت بدء
        // اللعبة بتسلسل قصير لا تراكبًا فوقه.
        final sinceStart = _gameStartedAt == null
            ? null
            : DateTime.now().difference(_gameStartedAt!);
        _playDominoSound(
          dominoRoundShuffleSound,
          delay: sinceStart != null && sinceStart.inSeconds < 3
              ? const Duration(milliseconds: 900)
              : Duration.zero,
        );
        // **والقيمة تُحوَّل إلى نصّ صراحةً:** معاملات `_announceKey` من نوع
        // `Map<String, String>`، وقيمة الحدث `dynamic`. والتحويل الضمني من
        // `dynamic` يمرّ في التحليل ثم **يرمي في التشغيل** لأن القيمة `int`
        // لا تُحوَّل إلى `String` — فيسقط الإعلان بسقوط الحدث.
        _announceKey('الجولة {round}', {'round': event['round'] ?? 0});
        _announceEmptyTableStart(event);
        break;
      case 'tie_round':
        _announceKey(
          event['reason'] == 'lowest_tie'
              ? 'تعادل في أقل النقاط، تُلعب جولة إضافية'
              : 'تعادل عند الحد، تُلعب جولة إضافية',
        );
        break;
      case 'you_drew':
        // **القطعة المسحوبة تصل لصاحبها وحده** (حدث خاص من الخادم).
        _playDominoSound(dominoDrawSound);
        final drawn = DominoTile.fromJson(event['tile']);
        if (drawn != null) {
          _announceKey('سحبت القطعة {tile}', {'tile': drawn.id});
        }
        break;
      case 'tile_played':
        _onTilePlayed(event);
        break;
      case 'tile_drawn':
        // **سحب غيرك يُسمع أيضًا** (والمتفرج يسمعه): السحب حدث على الطاولة
        // لا سرٌّ، والسرّ هو القطعة وحدها وتصل صاحبها في `you_drew`.
        if (event['playerId'] != widget.currentUserId) {
          _playDominoSound(dominoDrawSound);
          _announceKey('{name} سحب قطعة', {
            'name': _nameFor(event['playerId']),
          });
        }
        break;
      case 'passed':
        if (event['playerId'] != widget.currentUserId) {
          _announceKey('{name} مرّر الدور', {
            'name': _nameFor(event['playerId']),
          });
        }
        break;
      case 'turn_changed':
        _onTurnChanged(event['playerId'] as String?);
        break;
      case 'round_finished':
        _onRoundFinished(event);
        break;
      case 'match_won':
        final winnerId = event['winnerId'];
        final loserId = event['loserId'];
        _matchFinished = true;
        _matchWinnerId = winnerId is String ? winnerId : '';
        _matchLoserId = loserId is String ? loserId : '';
        // **النقاط من الحدث لا من اللقطة:** الحدث يسبق اللقطة، فقراءتها
        // من اللقطة تعطي نقاط ما قبل الجولة الأخيرة — أي رقماً ناقصاً في
        // اللحظة التي يُعلَن فيها الفائز.
        unawaited(
          _showMatchResultWhenRoundSoundsDone(
            won: winnerId is String && winnerId == widget.currentUserId,
            detail: _matchEndDetail(scores: event['scores']),
          ),
        );
        break;
      case 'error':
        final code = (event['message'] as String?) ?? '';
        setState(() => _errorCode = code.isEmpty ? null : code);
        if (code.isNotEmpty) _announceKey(_messageFor(code));
        break;
      case 'connection_lost':
        // **الاتصال شأن المنصّة**، ولها موضعها الذي تُخبر فيه؛ ولا يُضاعف هنا.
        break;
      case 'connection_restored':
        break;
    }
    // كل حدث قد يحمل حالة جديدة: اللوحة تعيد البناء من اللقطة السلطوية.
    if (mounted) setState(() {});
  }

  void _onTilePlayed(Map<String, dynamic> event) {
    final playerId = event['playerId'] as String?;
    final tile = DominoTile.fromJson(event['tile']);
    // **صوت الوضع لكل وضع، وضعك ووضع غيرك** (قرار صاحب المشروع)، والمتفرج
    // يسمعه. والإعلان وحده لغيرك: أنت تعرف ما لعبت.
    _playDominoSound(dominoPlaceSound);
    if (playerId == widget.currentUserId) return;
    _announceKey('{name} لعب {tile}', {
      'name': _nameFor(playerId),
      'tile': tile?.id ?? '',
    });
  }

  void _onTurnChanged(String? playerId) {
    if (playerId == null || playerId.isEmpty) return;
    if (playerId != widget.currentUserId) {
      _announcedTurnFor = '';
      return;
    }
    // **إعلان واحد لكل نقلة:** اللقطة تصل بعد كل حدث، وبلا هذا الحارس يُنطق
    // «دورك» ثلاث مرات في النقلة الواحدة.
    final stamp = '$_roundNumber:${_client.snapshot['passes']}';
    if (_announcedTurnFor == stamp) return;
    _announcedTurnFor = stamp;
    // **طرقة الدور لك فقط:** الحدث يصل الجميع، والصوت لا يُشغَّل إلا عند
    // صاحب الدور، ومرة واحدة لكل نقلة بحارس الختم أعلاه.
    _playDominoSound(dominoTurnSound);
    _announceKey('دورك');
    // **ولا قطعة مناسبة ⇒ طرقتان بعد طرقة الدور، مرة لكل نقلة.** والفحص
    // مؤجَّل حتى تصل اللقطة السلطوية بأطراف الطاولة الجديدة، ويُعاد التحقق
    // أن الدور ما زال دورك وأن الختم لم يتغيّر.
    _scheduleDominoSound(dominoTurnKnockDuration, () {
      if (!_isMyTurn || _announcedTurnFor != stamp) return;
      if (_hand.isNotEmpty && _playableTiles().isEmpty) {
        _playDominoSound(dominoNoPlayableSound);
      }
    });
  }

  /// يحفظ نتيجة الجولة ويعرضها وينطقها **بالجملة نفسها**.
  ///
  /// **والحفظ قبل النطق:** النطق غير متزامن، واللقطة التالية تصل بعده؛ ولو
  /// انتظر العرضُ النطقَ لَرُبّما صُفّرت الجولة في اللقطة قبل أن تُحفظ.
  void _onRoundFinished(Map<String, dynamic> event) {
    final result = Map<String, dynamic>.from(event);
    setState(() => _lastRound = result);
    // **انسداد الجولة: كنس القطع أولًا** (يُسمع للجميع بمن فيهم المتفرجون،
    // فهو صوت دومينو على الطاولة)، ثم صوت الفوز/الخسارة بقاعدة الجمهور:
    // الفائز وحده يسمع الفوز، والخاسر المشارك يسمع الخسارة في اللحظة
    // نفسها، والمتفرج لا يسمع أيًا منهما.
    final blocked = result['blocked'] == true;
    if (blocked) _playDominoSound(dominoRoundBlockedSound);
    final resultSound = dominoRoundResultSound(
      winnerId: result['winnerId'],
      currentUserId: widget.currentUserId,
      isParticipant: _isParticipant,
    );
    final resultDelay = blocked ? dominoBlockedSoundDuration : Duration.zero;
    if (resultSound != null) {
      _playDominoSound(resultSound, delay: resultDelay);
    }
    _matchResultNotBefore = DateTime.now().add(
      resultDelay + dominoRoundResultDuration(resultSound),
    );
    _announce(_roundResultText(result));
  }

  /// يشغّل صوت دومينو الآن أو بعد [delay]، بمؤقّت يُلغى عند مغادرة اللوحة.
  void _playDominoSound(String asset, {Duration delay = Duration.zero}) {
    if (delay == Duration.zero) {
      unawaited(_audioFeedback.playImportedGameEffect(asset));
      return;
    }
    _scheduleDominoSound(
      delay,
      () => unawaited(_audioFeedback.playImportedGameEffect(asset)),
    );
  }

  void _scheduleDominoSound(Duration delay, void Function() action) {
    late final Timer timer;
    timer = Timer(delay, () {
      _soundTimers.remove(timer);
      if (mounted) action();
    });
    _soundTimers.add(timer);
  }

  /// نتيجة المباراة بعد انتهاء أصوات الجولة، وأصواتها المعتمدة كما هي.
  Future<void> _showMatchResultWhenRoundSoundsDone({
    required bool won,
    String? detail,
  }) async {
    final notBefore = _matchResultNotBefore;
    if (notBefore != null) {
      final wait = notBefore.difference(DateTime.now());
      if (wait > Duration.zero) await Future<void>.delayed(wait);
    }
    if (!mounted) return;
    await _showMatchResult(won: won, detail: detail);
  }

  /// يمحو النتيجة المعروضة عند بدء مباراة جديدة أو إيقاف اللعبة.
  void _clearResult() {
    if (_lastRound == null &&
        !_matchFinished &&
        _matchWinnerId.isEmpty &&
        _matchLoserId.isEmpty) {
      return;
    }
    setState(() {
      _lastRound = null;
      _matchFinished = false;
      _matchWinnerId = '';
      _matchLoserId = '';
    });
  }

  /// جملة نتيجة الجولة — **تُنطق وتُعرض بالنصّ نفسه.**
  ///
  /// **ولكل حالة نداءٌ صريح لـ`text`:** تدقيق المعجم يقرأ ما بين قوسَي
  /// `text` مفتاحاً، فشرطٌ داخل النداء يصير مفتاحاً لا وجود له ويفشل التدقيق.
  String _roundResultText(Map<String, dynamic> result) {
    final strings = AppStrings.of(context);
    final winnerId = result['winnerId'];
    if (winnerId is! String || winnerId.isEmpty) {
      return strings.text('انتهت الجولة بلا نقاط');
    }
    if (result['scored'] == false) {
      return strings.text(
        'الجولة مقفلة. {name} خرج بأقل النقاط ولا نقاط لهذه الجولة',
        {'name': _nameFor(winnerId)},
      );
    }
    final penalties = _penaltiesText(result['penalties']);
    if (result['blocked'] == true) {
      return strings.text('الجولة مقفلة. {name} خرج بأقل النقاط. {penalties}', {
        'name': _nameFor(winnerId),
        'penalties': penalties,
      });
    }
    return strings.text('أنهى {name} الجولة. {penalties}', {
      'name': _nameFor(winnerId),
      'penalties': penalties,
    });
  }

  /// **نظام العقوبة:** النقاط تُضاف على اللاعب لا له؛ فيُنطق من أُضيف عليه
  /// شيء وكم أُضيف. ومن أُضيف عليه صفر لا يُذكر.
  String _penaltiesText(Object? raw) {
    final strings = AppStrings.of(context);
    final map = raw is Map ? raw : const <String, dynamic>{};
    final parts = <String>[];
    for (final entry in map.entries) {
      final value = entry.value;
      if (value is int && value > 0) {
        parts.add(
          strings.text('أُضيف على {name} {points} نقطة', {
            'name': _nameFor(entry.key as String),
            'points': '$value',
          }),
        );
      }
    }
    return parts.join(strings.text('فاصل القوائم'));
  }

  /// بداية بطاولة خالية (الثنائي): يُعلَن من يبدأ وأنه يلعب أي قطعة.
  void _announceEmptyTableStart(Map<String, dynamic> event) {
    if (event['emptyTable'] != true) return;
    final starter = event['starterId'];
    if (starter is! String || starter.isEmpty) return;
    _announceKey('الطاولة خالية. {name} يبدأ بأي قطعة', {
      'name': _nameFor(starter),
    });
  }

  // ── الإعلان ──────────────────────────────────────────────────────────────

  /// ينطق [text] بأسرع قناة متاحة.
  ///
  /// **ولماذا لا `Accessibility.announce`؟** لأنها تعتمد `SemanticsService`
  /// ولا تنطق شيئاً ما لم يكن قارئ الشاشة مفعّلاً — وألعاب المنصة تطلب إطفاءه
  /// لأجل أسرع استجابة. و`GameAnnouncer` يستعمل قارئ الشاشة إن كان مفعّلاً،
  /// وإلا نطق مباشرة بمحرّك النظام بلغة اللاعب.
  void _announce(String text) {
    unawaited(ref.read(gameAnnouncerProvider).announce(text));
  }

  /// ينطق مفتاحاً من المعجم بعد ترجمته وتمرير معامله.
  ///
  /// **والمفتاح يُترجم عند النطق لا عند التخزين:** تخزين النصّ المترجم يجمّده
  /// على لغة لحظة الحدث.
  /// **ومعاملاتها `Object?` لا `String`.**
  ///
  /// كانت `Map<String, String>`، وقيم أحداث الخادم `dynamic`؛ والتحويل
  /// الضمني من `dynamic` يمرّ في التحليل ثم **يرمي في التشغيل** حين تكون
  /// القيمة `int` (رقم الجولة، والنقاط) — فيسقط الإعلان ويسقط معه الحدث
  /// كلّه. و`AppStrings.text` تقبل `Object?` أصلاً، فالتضييق كان بلا فائدة
  /// وخطراً في الوقت نفسه.
  void _announceKey(String key, [Map<String, Object?> params = const {}]) {
    if (!mounted) return;
    _announce(AppStrings.of(context).text(key, params));
  }

  /// اسم اللاعب كما يراه **هو** في الغرفة.
  ///
  /// **والخادم لا يعرف أسماء البشر:** يبدأ المباراة بأسماء فارغة لأن الأسماء
  /// ملك الغرفة. فتُقرأ من `room.members`، والبوت يُقرأ من اللقطة.
  String _nameFor(Object? playerId) {
    final id = playerId is String ? playerId : '';
    if (id.isEmpty) return '';
    for (final member in widget.room.members) {
      if (member.userId == id) return member.displayName;
    }
    final participants = _client.snapshot['participants'];
    if (participants is List) {
      for (final entry in participants) {
        if (entry is Map && entry['id'] == id) {
          final name = entry['name'];
          if (name is String && name.isNotEmpty) return name;
        }
      }
    }
    return id;
  }

  // ── اشتقاق الحالة من اللقطة السلطوية ─────────────────────────────────────

  Map<String, dynamic> get _snapshot => _client.snapshot;

  String get _status => _client.gameStatus;

  bool get _running => _status == 'in_progress';

  int? _endOf(String side) {
    final ends = _snapshot['ends'];
    if (ends is! Map) return null;
    final value = ends[side];
    return value is int ? value : null;
  }

  int get _targetScore {
    final value = _snapshot['targetScore'];
    return value is int ? value : 100;
  }

  int get _roundNumber {
    final value = _snapshot['round'];
    return value is int ? value : 0;
  }

  int get _boneyardCount {
    final value = _snapshot['boneyardCount'];
    return value is int ? value : 0;
  }

  List<DominoTile> get _hand => DominoTile.listFrom(_snapshot['hand']);

  String get _turnPlayerId {
    final value = _snapshot['turnPlayerId'];
    return value is String ? value : '';
  }

  bool get _isMyTurn =>
      _running && _turnPlayerId.isNotEmpty && _turnPlayerId == widget.currentUserId;

  /// هل هذا المستخدم **مشارك** لا متفرّج؟
  ///
  /// **والحكم من اللقطة السلطوية عند الجريان، ومن الغرفة قبل البدء:** قبل
  /// البدء لا لقطة فيها لاعبون، فيُقرأ من عضوية الغرفة (المستمع متفرّج).
  bool get _isParticipant {
    if (_client.playerIds.isNotEmpty) {
      return _client.isPlayer(widget.currentUserId);
    }
    for (final member in widget.room.members) {
      if (member.userId == widget.currentUserId) return !member.isListener;
    }
    return false;
  }

  /// اللاعبون بترتيب الخادم مع نقاطهم وأسمائهم.
  List<({String id, String name, int score})> get _scoreboard {
    final ids = _client.playerIds.toList();
    final participants = _snapshot['participants'];
    if (participants is List) {
      final ordered = <String>[];
      for (final entry in participants) {
        if (entry is Map && entry['id'] is String) ordered.add(entry['id'] as String);
      }
      if (ordered.isNotEmpty) {
        ids
          ..clear()
          ..addAll(ordered);
      }
    }
    final scores = _snapshot['scores'];
    final map = scores is Map ? scores : const <String, dynamic>{};
    return [
      for (final id in ids)
        (
          id: id,
          name: _nameFor(id),
          score: map[id] is int ? map[id] as int : 0,
        ),
    ];
  }

  /// سطر النقاط النهائي: «الاسم النقاط» مفصولاً بفاصل القوائم.
  ///
  /// **و[scores] يُمرَّر من الحدث حين يوجد:** حدث `match_won` يحمل النقاط
  /// المحسوبة، واللقطة بعده لم تصل بعد. وقراءة اللقطة وحدها تُظهر نقاط ما
  /// قبل الجولة الأخيرة في اللحظة التي يُعلَن فيها الفائز.
  String _finalScoresLine({Object? scores}) {
    final strings = AppStrings.of(context);
    final raw = scores ?? _snapshot['scores'];
    final source = raw is Map ? raw : const <String, dynamic>{};
    final parts = <String>[];
    for (final player in _scoreboard) {
      final value = source[player.id];
      final score = value is int ? value : player.score;
      parts.add('${player.name} $score');
    }
    return parts.isEmpty
        ? ''
        : strings.text('النتيجة: {scores}', {
            'scores': parts.join(strings.text('فاصل القوائم')),
          });
  }

  /// خاسر المباراة (من بلغ حدّ الخسارة): من الحدث أولاً، ثم من اللقطة.
  String get _loserId {
    if (_matchLoserId.isNotEmpty) return _matchLoserId;
    final value = _snapshot['loserId'];
    return value is String ? value : '';
  }

  /// تفصيل نهاية المباراة: من بلغ الحدّ وخسر، ثم النقاط.
  String _matchEndDetail({Object? scores}) {
    final strings = AppStrings.of(context);
    final loser = _matchLoserId;
    final lines = <String>[
      if (loser.isNotEmpty)
        strings.text('وصل {name} إلى حد الخسارة {limit} وخسر المباراة', {
          'name': _nameFor(loser),
          'limit': '$_targetScore',
        }),
      _finalScoresLine(scores: scores),
    ];
    return lines.where((line) => line.isNotEmpty).join('\n');
  }

  /// فائز المباراة: من الحدث أولاً، ثم من اللقطة (لعبة انتهت قبل الاتصال).
  String get _winnerId {
    if (_matchWinnerId.isNotEmpty) return _matchWinnerId;
    final value = _snapshot['winnerId'];
    return value is String ? value : '';
  }

  /// آخر نتيجة جولة: من اللقطة إن حملتها، وإلا المحفوظة من الحدث.
  Map<String, dynamic>? get _roundResult {
    final fromSnapshot = _snapshot['roundResult'];
    if (fromSnapshot is Map) return Map<String, dynamic>.from(fromSnapshot);
    return _lastRound;
  }

  /// أسطر النتيجة المعروضة: نهائية إن حُسمت المباراة، وإلا نتيجة آخر جولة.
  ///
  /// **وهي ما يبقى على الشاشة بعد النهاية.** كان العرض يعود إلى «بانتظار بدء
  /// المباراة» متى غاب اللاعبون، فتُقرأ النهاية كأن اللعبة لم تبدأ: الأصوات
  /// تُسمع والأرقام تُحسب ثم تختفي. والنتيجة حقّ يقرأه اللاعب متى شاء.
  List<String> get _resultLines {
    final strings = AppStrings.of(context);
    if (_matchFinished || _status == 'finished') {
      final winnerId = _winnerId;
      final winner = winnerId.isEmpty ? '' : _nameFor(winnerId);
      final scores = _finalScoresLine();
      final loserId = _loserId;
      return [
        strings.text('انتهت المباراة'),
        if (loserId.isNotEmpty)
          strings.text('الخاسر: {name}', {'name': _nameFor(loserId)}),
        if (winner.isNotEmpty) strings.text('الفائز: {name}', {'name': winner}),
        if (scores.isNotEmpty) scores,
      ];
    }
    final result = _roundResult;
    if (result == null) return const <String>[];
    final round = result['round'];
    return [
      strings.text('نتيجة الجولة {round}: {result}', {
        'round': round is int ? '$round' : '',
        'result': _roundResultText(result),
      }),
    ];
  }

  // ── الإيماءات ────────────────────────────────────────────────────────────

  /// الإيماءات كما طلبها صاحب المشروع.
  ///
  /// * **إصبعان للأعلى** ⇒ دور من؟
  /// * **إصبعان لليسار أو لليمين** (أو إصبع واحد) ⇒ أرقام الطاولة.
  /// * **إصبع واحد أو إصبعان للأسفل** ⇒ سحب قطعة إن لم توجد قطعة تُلعب.
  /// * **التمرير** ⇒ زر حقيقي تحت الطاولة، لا إيماءة (قرار المالك).
  ///
  /// **والجهتان تُقرآن الطاولة:** كانت اليمين للتمرير، وصار التمرير زراً،
  /// فبقيت اليمين للقراءة مثل اليسار: اللاعب لا يخطئ الاتجاه فيصمت التطبيق.
  void _onSwipe(String direction, int fingers) {
    if (fingers != 1 && fingers != 2) return;
    if (!_isParticipant) {
      _announceKey('أنت متفرج ولا تشارك في اللعب');
      return;
    }
    switch (direction) {
      case 'up':
        if (fingers == 2) _announceTurn();
        break;
      case 'left':
      case 'right':
        _announceTable();
        break;
      case 'down':
        // **إصبع واحد يكفي للسحب (قرار المالك):** السحب ليس أمراً خطراً
        // كالتمرير، ومنعه بإصبع واحد كان يترك اللاعب يبحث عن إصبع ثانٍ.
        _draw();
        break;
    }
  }

  /// حالة «لا مباراة تُلعب الآن»: منتهية أو لم تبدأ — **والفرق يُقال.**
  ///
  /// كان كل مسار يقول «لم تبدأ المباراة بعد» حتى بعد إعلان الفائز، فيُنكر
  /// التطبيق على اللاعب ما سمعه قبل لحظة. والمنتهية تُسمّى باسمها.
  void _announceNotRunning() {
    if (_matchFinished || _status == 'finished') {
      _announceKey('انتهت المباراة');
      return;
    }
    _announceKey('لم تبدأ المباراة بعد');
  }

  void _announceTurn() {
    if (!_running) {
      _announceNotRunning();
      return;
    }
    if (_isMyTurn) {
      _announceKey('دورك');
      return;
    }
    _announceKey('دور {name}', {'name': _nameFor(_turnPlayerId)});
  }

  void _announceTable() {
    if (!_running) {
      _announceNotRunning();
      return;
    }
    final left = _endOf('left');
    final right = _endOf('right');
    if (left == null || right == null) {
      _announceKey('الطاولة فارغة');
      return;
    }
    // **آخر قطعة لُعبت تدخل في القراءة نفسها (قرار المالك):** الإيماءة بإصبعين
    // لليسار أو لليمين تقول الطرفين **وآخر قطعة لُعبت**، فلا يحتاج اللاعب
    // إلى فتح لوحة كاملة ليعرف ما تغيّر على الطاولة.
    final last = _lastPlayedTileId();
    if (last.isEmpty) {
      _announceKey(
        'الطاولة: اليسار {left}، اليمين {right}. في يدك {count} قطعة. المخزون {boneyard}',
        {
          'left': '$left',
          'right': '$right',
          'count': '${_hand.length}',
          'boneyard': '$_boneyardCount',
        },
      );
      return;
    }
    _announceKey(
      'الطاولة: اليسار {left}، اليمين {right}. في يدك {count} قطعة. المخزون {boneyard}. آخر قطعة تم لعبها قبلك: {last}',
      {
        'left': '$left',
        'right': '$right',
        'count': '${_hand.length}',
        'boneyard': '$_boneyardCount',
        'last': last,
      },
    );
  }

  /// معرّف آخر قطعة لعبها لاعب، بلا قطعة بداية الطاولة (لم يلعبها أحد).
  String _lastPlayedTileId() {
    final played = _snapshot['playedTiles'];
    if (played is! List) return '';
    final startId = _snapshot['startTileId'];
    for (var i = played.length - 1; i >= 0; i--) {
      final entry = played[i];
      if (entry is! Map) continue;
      final id = entry['id'];
      if (id is! String || id.isEmpty) continue;
      if (startId is String && startId == id) continue;
      return id;
    }
    return '';
  }

  /// مقدّمات السحب والتمرير: يعيد `true` إن جاز المتابعة، وإلا نطق السبب.
  bool _mayAct() {
    if (!_running) {
      _announceNotRunning();
      return false;
    }
    if (!_isMyTurn) {
      _announceKey('ليس دورك الآن. دور {name}', {'name': _nameFor(_turnPlayerId)});
      return false;
    }
    return true;
  }

  List<DominoTile> _playableTiles() {
    final left = _endOf('left');
    final right = _endOf('right');
    return _hand
        .where((tile) => playableSidesFor(tile, left, right).isNotEmpty)
        .toList();
  }

  void _announcePlayable(List<DominoTile> playable) {
    // **ولا يُمرّر الدور عن لاعبٍ يملك قطعة:** الخادم يرفض `must_play`،
    // وقول السبب الآن أوضح من رفضٍ بعد رحلة شبكة.
    _announceKey('لديك قطعة تُلعب: {tiles}', {
      'tiles': playable
          .map((tile) => tile.id)
          .join(AppStrings.of(context).text('فاصل القوائم')),
    });
  }

  /// إصبعان للأسفل: **سحب فقط.** إن فشل السحب (قطعة تُلعب، أو لا مخزون، أو
  /// السحب غير مسموح) نُطق السبب ولا يُرسل شيء ولا يتغيّر الدور؛ والتمرير
  /// أمر منفصل (إصبعان لليمين).
  void _draw() {
    if (!_mayAct()) return;
    final playable = _playableTiles();
    if (playable.isNotEmpty) {
      _announcePlayable(playable);
      return;
    }
    final drawRules = (_snapshot['settings'] as Map?)?['drawRules'] == true;
    if (drawRules && _boneyardCount > 0) {
      // والقطعة المسحوبة تُنطق عند وصول حدثها الخاص `you_drew`.
      _client.sendMove({
        'type': 'move',
        'payload': {'action': 'draw'},
      });
      return;
    }
    _announceKey('لا يمكنك السحب، مرّر الدور');
  }

  /// إصبعان لليمين: تمرير الدور حين لا قطعة تُلعب ولا سحب متاح.
  void _pass() {
    if (!_mayAct()) return;
    final playable = _playableTiles();
    if (playable.isNotEmpty) {
      _announcePlayable(playable);
      return;
    }
    final drawRules = (_snapshot['settings'] as Map?)?['drawRules'] == true;
    if (drawRules && _boneyardCount > 0) {
      _announceKey('اسحب قطعة أولاً.');
      return;
    }
    _client.sendMove({
      'type': 'move',
      'payload': {'action': 'pass'},
    });
    _announceKey('مرّرت الدور');
  }

  /// نقرة على قطعة: تُلعب إن كانت الجهة واحدة، وتُسأل إن كانتا اثنتين.
  Future<void> _playTile(DominoTile tile) async {
    if (!_isParticipant) {
      _announceKey('أنت متفرج ولا تشارك في اللعب');
      return;
    }
    if (!_running) {
      _announceNotRunning();
      return;
    }
    if (!_isMyTurn) {
      _announceKey('ليس دورك الآن. دور {name}', {'name': _nameFor(_turnPlayerId)});
      return;
    }
    final left = _endOf('left');
    final right = _endOf('right');
    final sides = playableSidesFor(tile, left, right);
    if (sides.isEmpty) {
      _announceTileRejected(tile, left, right);
      return;
    }
    if (sides.length == 1) {
      _sendPlay(tile, sides.first);
      return;
    }
    final chosen = await _askSide(tile, left, right);
    if (chosen == null) return;
    _sendPlay(tile, chosen);
  }

  void _sendPlay(DominoTile tile, String side) {
    _client.sendMove({
      'type': 'move',
      'payload': {'action': 'play', 'tileId': tile.id, 'side': side},
    });
  }

  /// رفضٌ يشرح: القطعة لا تُلعب، **ثم أرقام الطاولة في السطر نفسه**.
  ///
  /// «غير صالح» وحدها لا تُعلّم شيئاً: من لا يرى يحتاج أن يعرف أيّ رقمين على
  /// الطاولة ليعرف لماذا رُفضت قطعته، وطلبُ ذلك بإيماءة ثانية خطوة زائدة في
  /// كل محاولة. والسطر الثاني هو سطر الطاولة نفسه، فلا معنى جديد يُتعلَّم.
  void _announceTileRejected(DominoTile tile, int? left, int? right) {
    final strings = AppStrings.of(context);
    final head = strings.text('القطعة {tile} لا تُلعب على الطاولة', {
      'tile': tile.id,
    });
    if (left == null || right == null) {
      _announce(head);
      return;
    }
    _announce(
      '$head ${strings.text(
        'الطاولة: اليسار {left}، اليمين {right}. في يدك {count} قطعة. المخزون {boneyard}',
        {
          'left': '$left',
          'right': '$right',
          'count': '${_hand.length}',
          'boneyard': '$_boneyardCount',
        },
      )}',
    );
  }

  /// نافذة صغيرة لاختيار الجهة حين تقبل الطاولة القطعة من طرفيها.
  ///
  /// **والخادم لا يختار عن اللاعب** (`side_required`)، فالاختيار هنا هو الطريق
  /// الوحيد لتصبح الحركة ممكنة.
  Future<String?> _askSide(DominoTile tile, int? left, int? right) {
    return showDialog<String>(
      context: context,
      // **`false` لأن قارئ الشاشة ينطق «تمويه ورفضه»** إن كان الحاجز قابلاً
      // للرفض: بابٌ يُسمع ولا يُفتح. والخروج من زرّ «إلغاء» الصريح.
      barrierDismissible: false,
      builder: (dialogContext) {
        final strings = AppStrings.of(dialogContext);
        return AlertDialog(
          title: Text(strings.text('اختيار الجهة')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final side in const ['left', 'right'])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FilledButton(
                    onPressed: () => Navigator.of(dialogContext).pop(side),
                    child: Text(
                      strings.text('اللعب على {side}: {tile}', {
                        'side': strings.text(side == 'left' ? 'اليسار' : 'اليمين'),
                        'tile': tile.id,
                      }),
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(strings.text('إلغاء')),
            ),
          ],
        );
      },
    );
  }

  /// **نافذة نتيجة المباراة وصوتها — وحدة واحدة لا تُفكَّك.**
  ///
  /// الصوت والعنوان من نظام اللعبة المشترك (`AppSound.gameWin` ·
  /// `AppSound.gameLoss` · «مبروك الفوز» · «حظ موفق في المرة القادمة») حتى
  /// يتعلّم اللاعب الكفيف إشارةً واحدة لكل الألعاب.
  ///
  /// **و`won` يُحكم عليه من معرّف الفائز الخادمي مقابل `currentUserId`** — لا
  /// من الدور ولا من نصّ رسالة: المسند السلطوي وحده ما يمنع أن يسمع الفائز
  /// صوت الخسارة.
  Future<void> _showMatchResult({required bool won, String? detail}) async {
    if (!mounted) return;
    final strings = AppStrings.of(context);
    final title = won
        ? strings.text('مبروك الفوز')
        : strings.text('حظ موفق في المرة القادمة');
    final sound = _isParticipant
        ? (won ? AppSound.gameWin : AppSound.gameLoss)
        : AppSound.gameStopped;
    unawaited(ref.read(audioFeedbackProvider).play(sound));
    _announce(title);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: detail == null || detail.isEmpty ? null : Text(detail),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.text('إغلاق')),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // إغلاق الاشتراك وحده؛ العميل ملك شاشة الغرفة.
    for (final timer in _soundTimers) {
      timer.cancel();
    }
    _soundTimers.clear();
    _eventSubscription.cancel();
    unawaited(_audioFeedback.stopImportedGameEffects());
    unawaited(_announcer.stop());
    super.dispose();
  }

  // ── البناء ───────────────────────────────────────────────────────────────

  /// **العرض مفصول عن العميل عمداً.**
  ///
  /// كل ما تراه العين هنا يُبنى من قيم بسيطة تُمرَّر إلى [DominoBoardView]، لا
  /// من `GameLiveClient`. والسبب اختبارٌ لا ذوق: لوحةٌ تقرأ العميل من داخلها
  /// لا يمكن بناؤها في اختبار بلا مقبس حقيقي وFirebase حيّ — فتصير اختبارات
  /// الإتاحة والدلالات مستحيلة، ويُترك أهمّ ما في التطبيق بلا حارس.
  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return DominoBoardView(
      status: _status,
      players: [
        for (final player in _scoreboard)
          DominoPlayerView(
            id: player.id,
            name: player.name,
            score: player.score,
          ),
      ],
      targetScore: _targetScore,
      hand: _hand,
      leftEnd: _endOf('left'),
      rightEnd: _endOf('right'),
      boneyardCount: _boneyardCount,
      turnPlayerId: _turnPlayerId,
      currentUserId: widget.currentUserId,
      resultLines: _resultLines,
      errorText: _errorCode == null
          ? null
          : strings.text(_messageFor(_errorCode!)),
      onTileTap: (tile) => unawaited(_playTile(tile)),
      onTableTap: _announceTable,
      onPass: _pass,
      onSwipe: _onSwipe,
    );
  }

  /// نصّ رسالة الخطأ من رمز الخادم.
  ///
  /// **والرمز يُترجم لا يُعرض:** رسائل الخادم أكواد إنجليزية، وقراءتها
  /// بالحرف لقارئ شاشة عربي ضجيجٌ بلا معنى.
  String _messageFor(String code) => switch (code) {
    'forbidden' => 'ليس لديك صلاحية لتنفيذ هذا الإجراء.',
    'owner_only' => 'هذا الإجراء لمالك الغرفة وحده.',
    'not_enough_players' => 'يلزم لاعبان على الأقل لبدء المباراة.',
    'too_many_players' => 'الحد الأقصى ثلاثة لاعبين في الدومينو.',
    'invalid_target_score' => 'عدد النقاط يجب أن يكون بين ٥ و١٠٠٠.',
    'three_player_mode_required' => 'الوضع الثلاثي يحتاج ثلاثة لاعبين.',
    'no_match_running' => 'لا مباراة جارية.',
    'no_match_paused' => 'لا مباراة موقوفة مؤقتاً.',
    'match_finished' => 'انتهت المباراة',
    'out_of_turn' => 'ليس دورك الآن.',
    'spectators_cannot_choose' => 'لا يمكن للمتفرجين اللعب.',
    'tile_not_in_hand' => 'هذه القطعة ليست في يدك.',
    'illegal_move' => 'لا تُلعب هذه القطعة على الطاولة.',
    'side_required' => 'اختر الجهة: اليسار أم اليمين.',
    'illegal_side' => 'هذه القطعة لا تُلعب على هذه الجهة.',
    'draw_not_allowed' => 'السحب غير مسموح في هذه المباراة.',
    'boneyard_empty' => 'المخزون فارغ.',
    'must_play' => 'لديك قطعة تُلعب، العبها أولاً.',
    'must_draw' => 'اسحب قطعة أولاً.',
    'unknown_action' => 'أمر غير معروف.',
    'unknown_message' => 'أمر غير معروف.',
    'not_connected' => 'لا اتصال بالخادم.',
    'invalid_replacement' => 'الاستبدال غير صالح.',
    'replacement_target_not_player' => 'اللاعب المستبدَل ليس في المباراة.',
    'replacement_incoming_is_player' => 'اللاعب الجديد يلعب بالفعل.',
    _ => 'حدث خطأ غير متوقع.',
  };
}

/// لاعب كما يُعرض في الشريط العلوي.
class DominoPlayerView {
  const DominoPlayerView({
    required this.id,
    required this.name,
    required this.score,
  });

  final String id;
  final String name;
  final int score;
}

/// اللوحة بلا عميل وبلا حالة داخلية: تُرسم من قيم، وتُبلّغ بالنيّة.
///
/// **وهي القابلة للاختبار:** يُبنى منها نموذج بمعطيات ثابتة فتُفحص وسوم
/// الدلالات وحالة الانتظار والقطع — وهو ما لا يمكن فعله مع لوحةٍ مربوطة
/// بمقبس حقيقي.
class DominoBoardView extends StatelessWidget {
  const DominoBoardView({
    required this.status,
    required this.players,
    required this.targetScore,
    required this.hand,
    required this.leftEnd,
    required this.rightEnd,
    required this.boneyardCount,
    required this.turnPlayerId,
    required this.currentUserId,
    required this.onTileTap,
    required this.onTableTap,
    required this.onPass,
    required this.onSwipe,
    this.resultLines = const <String>[],
    this.errorText,
    super.key,
  });

  final String status;
  final List<DominoPlayerView> players;
  final int targetScore;
  final List<DominoTile> hand;
  final int? leftEnd;
  final int? rightEnd;
  final int boneyardCount;
  final String turnPlayerId;
  final String currentUserId;
  final String? errorText;

  /// أسطر النتيجة: آخر جولة، أو نتيجة المباراة النهائية.
  ///
  /// **افتراضيّها فارغة** لأن اللوحة تُبنى في الاختبار بحالة واحدة؛ واللوحة
  /// لا تعرف من أين جاءت الأسطر ولا تحسبها — تُعرض كما هي.
  final List<String> resultLines;
  final void Function(DominoTile tile) onTileTap;
  final VoidCallback onTableTap;
  final VoidCallback onPass;
  final void Function(String direction, int fingers) onSwipe;

  bool get _running => status == 'in_progress';

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    if (status == 'waiting') {
      return Semantics(
        container: true,
        label: strings.text('طاولة الدومينو'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(
                child: Text(
                  strings.text('بانتظار بدء المباراة'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              // **والنتيجة تبقى ولو عادت الحالة إلى الانتظار:** مغادرة لاعب
              // بعد النهاية كانت تمحو اللوحة، فتُعرض النتيجة المحفوظة هنا
              // بدل شاشةٍ فارغة تُنكر ما جرى.
              if (resultLines.isNotEmpty) _ResultBlock(lines: resultLines),
            ],
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      label: strings.text('طاولة الدومينو'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── اللاعبون ونقاطهم ──────────────────────────────────────────
            Semantics(
              container: true,
              label: strings.text('اللاعبون والنقاط'),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 4,
                children: [
                  for (final player in players)
                    // **الرقم يُسمّى بما هو:** نقاط الخسارة، لا «النقاط».
                    // اللاعب يسمع رقماً يكبر ولا يعرف أهو ربح أم خسارة.
                    Semantics(
                      container: true,
                      label: strings.text(
                        '{name}، نقاط الخسارة {score}',
                        {'name': player.name, 'score': '${player.score}'},
                      ),
                      child: ExcludeSemantics(
                        child: _PlayerChip(
                          name: player.name,
                          score: player.score,
                          isTurn: player.id == turnPlayerId && _running,
                          isMe: player.id == currentUserId,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            // ── الهدف الإجمالي ────────────────────────────────────────────
            Semantics(
              container: true,
              label: strings.text('حد الخسارة: {target}', {
                'target': '$targetScore',
              }),
              child: ExcludeSemantics(
                child: Text(
                  strings.text('حد الخسارة: {target}', {
                    'target': '$targetScore',
                  }),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            const SizedBox(height: 4),
            if (resultLines.isNotEmpty) _ResultBlock(lines: resultLines),
            if (errorText != null)
              Semantics(
                container: true,
                liveRegion: true,
                label: strings.text('خطأ: {error}', {'error': errorText!}),
                child: ExcludeSemantics(
                  child: Text(
                    strings.text('خطأ: {error}', {'error': errorText!}),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              ),
            // ── سطح اللعب: الطاولة ثم اليد ────────────────────────────────
            _SwipeSurface(
              onSwipe: onSwipe,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  _TableRow(
                    left: leftEnd,
                    right: rightEnd,
                    boneyardCount: boneyardCount,
                    onTap: onTableTap,
                  ),
                  const SizedBox(height: 8),
                  // **التمرير زر لا إيماءة (قرار المالك):** زر حقيقي يصل إليه
                  // قارئ الشاشة بالسحب ويُنقر مرتين، فلا يحتاج حركة خاصة.
                  Semantics(
                    container: true,
                    button: true,
                    label: strings.text('تمرير الدور'),
                    hint: strings.text(
                      'انقر لتمرير الدور حين لا قطعة تُلعب ولا سحب',
                    ),
                    onTap: onPass,
                    child: ExcludeSemantics(
                      child: FilledButton.tonal(
                        onPressed: onPass,
                        child: Text(strings.text('تمرير الدور')),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (hand.isEmpty)
                    Semantics(
                      container: true,
                      label: strings.text('لا قطع في يدك'),
                      child: ExcludeSemantics(
                        child: Text(
                          strings.text('لا قطع في يدك'),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tile in hand)
                          DominoTileButton(
                            tile: tile,
                            label: strings.text('القطعة {tile}', {
                              'tile': tile.id,
                            }),
                            hint: strings.text('انقر للعبها على الطاولة'),
                            onPressed: () => onTileTap(tile),
                          ),
                      ],
                    ),
                  const SizedBox(height: 10),
                  Semantics(
                    container: true,
                    label: strings.text(
                      'اسحب بإصبعين للأعلى لسماع الدور، وبإصبعين لليسار أو لليمين لقراءة الطاولة، وبإصبع واحد أو إصبعين للأسفل للسحب. والتمرير زر تحت الطاولة.',
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        strings.text(
                          'اسحب بإصبعين للأعلى لسماع الدور، وبإصبعين لليسار أو لليمين لقراءة الطاولة، وبإصبع واحد أو إصبعين للأسفل للسحب. والتمرير زر تحت الطاولة.',
                        ),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// كتلة النتيجة: أسطر آخر جولة أو نتيجة المباراة النهائية.
///
/// **عقدة دلالات واحدة لأسطرها:** قراءةُ كل سطر عقدةً مستقلة تجعل المستخدم
/// يسمع «انتهت المباراة» ثم «الفائز: أحمد» ثم «النتيجة: …» كأنها ثلاثة
/// عناصر متجاورة لا جملة واحدة. والسياق هنا «نتيجة»، فيُجمع في وسم واحد
/// ويُقرأ متصلاً.
///
/// **وبلا `liveRegion`:** الإعلان مسؤولية `GameAnnouncer` وحدها؛ وإضافة منطقة
/// حيّة تُنطق السطر مرتين لمن يستعمل قارئ الشاشة.
class _ResultBlock extends StatelessWidget {
  const _ResultBlock({required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: lines.join(' '),
    child: ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                line,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
        ],
      ),
    ),
  );
}

/// قطعة في اليد كزرّ حقيقي، مع وسم واحد يحمل الاسم والتلميح والفعل.
///
/// **والشكل مقيس لا مُخمَّن:** وسمٌ حول زرّ حقيقي بلا `ExcludeSemantics` يعطي
/// **عقدتين** لعمل واحد (يقف قارئ الشاشة مرّتين). والاستثناء مع `onTap` على
/// الوسم يعطي **عقدة واحدة** تحمل الوسم والتلميح والفعل.
class DominoTileButton extends StatelessWidget {
  const DominoTileButton({
    required this.tile,
    required this.label,
    required this.hint,
    required this.onPressed,
    super.key,
  });

  final DominoTile tile;
  final String label;
  final String hint;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: label,
    hint: hint,
    onTap: onPressed,
    child: ExcludeSemantics(
      child: FilledButton.tonal(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        child: Text(tile.id),
      ),
    ),
  );
}

/// طرفا الطاولة والمخزون، في صفّ واحد يُقرأ بنقرة.
class _TableRow extends StatelessWidget {
  const _TableRow({
    required this.left,
    required this.right,
    required this.boneyardCount,
    required this.onTap,
  });

  final int? left;
  final int? right;
  final int boneyardCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final leftText = left == null ? '—' : '$left';
    final rightText = right == null ? '—' : '$right';
    final label = strings.text(
      'الطاولة: اليسار {left}، اليمين {right}. المخزون {boneyard}',
      {'left': leftText, 'right': rightText, 'boneyard': '$boneyardCount'},
    );
    return Semantics(
      container: true,
      button: true,
      label: label,
      hint: strings.text('انقر لقراءة الطاولة'),
      onTap: onTap,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _EndBadge(title: strings.text('اليسار'), value: leftText),
                Text(
                  strings.text('المخزون {boneyard}', {'boneyard': '$boneyardCount'}),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                _EndBadge(title: strings.text('اليمين'), value: rightText),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EndBadge extends StatelessWidget {
  const _EndBadge({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(title, style: Theme.of(context).textTheme.labelSmall),
      Text(value, style: Theme.of(context).textTheme.headlineSmall),
    ],
  );
}

class _PlayerChip extends StatelessWidget {
  const _PlayerChip({
    required this.name,
    required this.score,
    required this.isTurn,
    required this.isMe,
  });

  final String name;
  final int score;
  final bool isTurn;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: isTurn ? scheme.primaryContainer : null,
        border: Border.all(
          color: isTurn ? scheme.primary : scheme.outlineVariant,
          width: isTurn ? 2 : 1,
        ),
      ),
      child: Text(
        '$name $score',
        style: TextStyle(
          fontWeight: isMe || isTurn ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}

/// سطح يقرأ السحب بإصبع أو بإصبعين ويعطي (الاتجاه، عدد الأصابع).
///
/// **ولماذا `Listener` لا `GestureDetector` وحده؟** عدد الأصابع لا يُبلَّغ عنه
/// في `onVerticalDrag*`، ولعبة تُبنى على «إصبعين للأعلى» لا تعرف الفرق بين
/// إصبع وإصبعين إن اعتمدت على الإيماءات القياسية. فيُقرأ المؤشّر الخام.
///
/// **ومعالجات السحب الفارغة ليست حشواً:** وجودها يجعل هذا السطح يفوز في حلبة
/// الإيماءات، فلا يمرّر السحب قائمةَ الغرفة خلفه أثناء اللعب.
class _SwipeSurface extends StatefulWidget {
  const _SwipeSurface({required this.onSwipe, required this.child});

  final void Function(String direction, int fingers) onSwipe;
  final Widget child;

  @override
  State<_SwipeSurface> createState() => _SwipeSurfaceState();
}

class _SwipeSurfaceState extends State<_SwipeSurface> {
  /// مسافة الحسم: أقل منها لمسة لا سحب.
  static const double _threshold = 36;

  final Map<int, Offset> _starts = <int, Offset>{};
  final Map<int, Offset> _ends = <int, Offset>{};
  final Set<int> _released = <int>{};
  int _maxFingers = 0;
  bool _settled = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onVerticalDragStart: (_) {},
    onVerticalDragUpdate: (_) {},
    onVerticalDragEnd: (_) {},
    onHorizontalDragStart: (_) {},
    onHorizontalDragUpdate: (_) {},
    onHorizontalDragEnd: (_) {},
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: _onUp,
      onPointerCancel: (_) => _reset(),
      child: widget.child,
    ),
  );

  void _onDown(PointerDownEvent event) {
    if (_released.isNotEmpty && _released.length >= _starts.length) _reset();
    // سقف إصبعين: راحة اليد أو حافة الجهاز لا تُحوّل إيماءة صحيحة إلى ثالثة.
    if (_starts.length >= 2) return;
    _starts[event.pointer] = event.localPosition;
    _ends[event.pointer] = event.localPosition;
    if (_starts.length > _maxFingers) _maxFingers = _starts.length;
  }

  void _onMove(PointerMoveEvent event) {
    if (!_starts.containsKey(event.pointer)) return;
    _ends[event.pointer] = event.localPosition;
    _evaluate();
  }

  void _onUp(PointerUpEvent event) {
    if (!_starts.containsKey(event.pointer)) return;
    _ends[event.pointer] = event.localPosition;
    _released.add(event.pointer);
    // التقييم عند الرفع احتياطٌ للخطفة السريعة التي تنتهي قبل بلوغ العتبة.
    _evaluate();
    if (_released.length >= _starts.length) _reset();
  }

  void _evaluate() {
    if (_settled || _starts.isEmpty) return;
    var delta = Offset.zero;
    for (final entry in _starts.entries) {
      delta += (_ends[entry.key] ?? entry.value) - entry.value;
    }
    delta = delta / _starts.length.toDouble();
    if (delta.distance < _threshold) return;
    _settled = true;
    final horizontal = delta.dx.abs() > delta.dy.abs();
    final direction = horizontal
        ? (delta.dx > 0 ? 'right' : 'left')
        : (delta.dy > 0 ? 'down' : 'up');
    widget.onSwipe(direction, _maxFingers);
  }

  void _reset() {
    _starts.clear();
    _ends.clear();
    _released.clear();
    _maxFingers = 0;
    _settled = false;
  }
}
