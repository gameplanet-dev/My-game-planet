import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gameplanet/src/core/accessibility/game_announcer.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/shared/models/room.dart';

import 'game_live_client.dart';

/// ── معلومات الجولة ────────────────────────────────────────────────────────
///
/// **الجولة لا المباراة.** كل ما هنا يُقرأ من لقطة الخادم الحيّة، ويُبنى من
/// جديد كل مرة يُفتح فيها الزر: لا نسخة محفوظة تشيخ بينما اللاعب يقرأ.
///
/// **والترتيب ثابت** (قرار المالك): ملخّص سطر واحد، ثم القطع اللي خرجو لكل
/// رقم، ثم اللاعبون وعدد قطعهم، ثم المخزون، ثم كل القطع بترتيب خروجها.

/// قطعة خرجت هذه الجولة، كما يرسلها الخادم في `playedTiles`.
///
/// **ولا يُرمى استثناء على شكل ناقص:** لقطة الخادم قد تصل بقطعة مشوّهة أثناء
/// إعادة نشر، ورميُ استثناء هناك يقتل اللوحة كلها لأجل قطعة.
class RoundTile {
  const RoundTile({
    required this.a,
    required this.b,
    this.side = '',
    this.playerId = '',
  });

  final int a;
  final int b;
  final String side;
  final String playerId;

  /// معرّف القطعة كما في اللعبة: الرقمان مرتّبين.
  String get id => a <= b ? '$a-$b' : '$b-$a';

  static RoundTile? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final a = raw['a'];
    final b = raw['b'];
    if (a is! int || b is! int) return null;
    final side = raw['side'];
    final playerId = raw['playerId'];
    return RoundTile(
      a: a,
      b: b,
      side: side is String ? side : '',
      playerId: playerId is String ? playerId : '',
    );
  }

  static List<RoundTile> listFrom(Object? raw) {
    if (raw is! List) return const <RoundTile>[];
    return raw.map(RoundTile.fromJson).whereType<RoundTile>().toList();
  }
}

/// عدد القطع الخارجة لكل رقم من ٠ إلى ٦.
///
/// **والقطعة المزدوجة تُحسب مرة واحدة:** «٦-٦» قطعة واحدة تحمل الرقم ٦، لا
/// قطعتان. والمجموعة الكاملة فيها سبع قطع لكل رقم، فيُقال «خرج ٣ من ٧».
List<int> numberCounts(List<RoundTile> tiles) {
  final counts = List<int>.filled(7, 0);
  for (final tile in tiles) {
    if (tile.a >= 0 && tile.a <= 6) counts[tile.a] += 1;
    if (tile.b != tile.a && tile.b >= 0 && tile.b <= 6) counts[tile.b] += 1;
  }
  return counts;
}

/// أعداد قطع أيدي اللاعبين من اللقطة: `handCounts` يرسلها الخادم اليوم.
Map<String, int> handCountsFrom(Map<String, dynamic> snapshot) {
  final raw = snapshot['handCounts'];
  final out = <String, int>{};
  if (raw is! Map) return out;
  raw.forEach((key, value) {
    if (key is String && value is int) out[key] = value;
  });
  return out;
}

/// ملخّص سطر واحد يُقرأ أول ما تُفتح اللوحة.
String roundSummary({
  required AppStrings strings,
  required int round,
  required int played,
  required int boneyard,
}) {
  final boneyardText = boneyard <= 0
      ? strings.text('المخزون خاوي')
      : strings.text('المخزون فيه {count} قطعة', {'count': '$boneyard'});
  return strings.text(
    'الجولة {round}، خرجت {played} قطعة، {boneyard}',
    {'round': '$round', 'played': '$played', 'boneyard': boneyardText},
  );
}

/// زر معلومات الجولة في قائمة إجراءات الغرفة.
///
/// **يقرأ الملخّص وحده عند الوقوف عليه** (قرار المالك): عدد القطع الخارجة،
/// والتلميح يقول إن تحته تفاصيل. والتفاصيل تُقرأ بالسحب داخل اللوحة.
Widget roundInfoEntry({required Room room, required String currentUserId}) =>
    DominoRoundInfoEntry(room: room, currentUserId: currentUserId);

class DominoRoundInfoEntry extends ConsumerStatefulWidget {
  const DominoRoundInfoEntry({
    required this.room,
    required this.currentUserId,
    super.key,
  });

  final Room room;
  final String currentUserId;

  @override
  ConsumerState<DominoRoundInfoEntry> createState() =>
      _DominoRoundInfoEntryState();
}

class _DominoRoundInfoEntryState extends ConsumerState<DominoRoundInfoEntry> {
  late final GameLiveClient _client;
  StreamSubscription<Map<String, dynamic>>? _subscription;

  @override
  void initState() {
    super.initState();
    _client = GameLiveClient.getForRoom(widget.room);
    _subscription = _client.events.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  int get _playedCount => playedTilesFrom(_client.snapshot).length;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final label = strings.text(
      'القطع اللي خرجو، {count}',
      {'count': '$_playedCount'},
    );
    return Semantics(
      container: true,
      button: true,
      label: label,
      hint: strings.text('انقر للتفاصيل'),
      onTap: _open,
      child: ExcludeSemantics(
        child: ListTile(
          leading: const Icon(Icons.list_alt_outlined),
          title: Text(strings.text('معلومات الجولة')),
          subtitle: Text(label),
          onTap: _open,
        ),
      ),
    );
  }

  void _open() {
    Navigator.of(context).pop();
    showGamePlanetRoundInfoSheet(
      context: context,
      room: widget.room,
      currentUserId: widget.currentUserId,
    );
  }
}

/// القطع الخارجة في الجولة الحالية، بترتيب خروجها، بلا قطعة بداية الطاولة.
List<RoundTile> playedTilesFrom(Map<String, dynamic> snapshot) {
  final tiles = RoundTile.listFrom(snapshot['playedTiles']);
  final startId = snapshot['startTileId'];
  if (startId is String && startId.isNotEmpty) {
    return tiles.where((tile) => tile.id != startId).toList();
  }
  return tiles;
}

/// قطعة بداية الطاولة في الوضع الثلاثي، إن وُجدت.
RoundTile? startTileFrom(Map<String, dynamic> snapshot) {
  final startId = snapshot['startTileId'];
  if (startId is! String || startId.isEmpty) return null;
  for (final tile in RoundTile.listFrom(snapshot['playedTiles'])) {
    if (tile.id == startId) return tile;
  }
  return null;
}

Future<void> showGamePlanetRoundInfoSheet({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    isScrollControlled: true,
    builder: (_) => DominoRoundInfoSheet(
      room: room,
      currentUserId: currentUserId,
    ),
  );
}

class DominoRoundInfoSheet extends ConsumerStatefulWidget {
  const DominoRoundInfoSheet({
    required this.room,
    required this.currentUserId,
    super.key,
  });

  final Room room;
  final String currentUserId;

  @override
  ConsumerState<DominoRoundInfoSheet> createState() =>
      _DominoRoundInfoSheetState();
}

class _DominoRoundInfoSheetState extends ConsumerState<DominoRoundInfoSheet> {
  late final GameLiveClient _client;
  StreamSubscription<Map<String, dynamic>>? _subscription;
  int _playedSeen = 0;
  int _roundSeen = 0;

  @override
  void initState() {
    super.initState();
    _client = GameLiveClient.getForRoom(widget.room);
    _playedSeen = playedTilesFrom(_client.snapshot).length;
    _roundSeen = _roundOf(_client.snapshot);
    _subscription = _client.events.listen(_onEvent);
    WidgetsBinding.instance.addPostFrameCallback((_) => _announceSummary());
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  int _roundOf(Map<String, dynamic> snapshot) {
    final round = snapshot['round'];
    return round is int ? round : 0;
  }

  void _announceSummary() {
    if (!mounted) return;
    final snapshot = _client.snapshot;
    final strings = AppStrings.of(context);
    final boneyard = snapshot['boneyardCount'];
    final text = roundSummary(
      strings: strings,
      round: _roundOf(snapshot),
      played: playedTilesFrom(snapshot).length,
      boneyard: boneyard is int ? boneyard : 0,
    );
    unawaited(ref.read(gameAnnouncerProvider).announce(text));
  }

  /// **التحديث الحيّ لا يزيح التركيز:** لا شيء يُعلَن إلا قطعة خرجت للتوّ،
  /// وإلا لكان اللاعب يقرأ سطراً فيُقاطع نفسه بملخّص جديد كل حدث.
  void _onEvent(Map<String, dynamic> event) {
    if (!mounted) return;
    final snapshot = _client.snapshot;
    final played = playedTilesFrom(snapshot).length;
    final round = _roundOf(snapshot);
    final grew = played > _playedSeen;
    final roundChanged = round != _roundSeen;
    _playedSeen = played;
    _roundSeen = round;
    setState(() {});
    if (grew) {
      final strings = AppStrings.of(context);
      unawaited(
        ref
            .read(gameAnnouncerProvider)
            .announce(strings.text('خرجت قطعة جديدة')),
      );
    } else if (roundChanged) {
      final strings = AppStrings.of(context);
      unawaited(
        ref
            .read(gameAnnouncerProvider)
            .announce(
              strings.text('الجولة {round}', {'round': '$round'}),
            ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final snapshot = _client.snapshot;
    final played = playedTilesFrom(snapshot);
    final startTile = startTileFrom(snapshot);
    final counts = numberCounts(played);
    final counts2 = numberCounts(played);
    final handCounts = handCountsFrom(snapshot);
    final boneyardRaw = snapshot['boneyardCount'];
    final boneyard = boneyardRaw is int ? boneyardRaw : 0;
    final players = _players(snapshot);
    final summary = roundSummary(
      strings: strings,
      round: _roundOf(snapshot),
      played: played.length,
      boneyard: boneyard,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: ListView(
          shrinkWrap: true,
          children: [
            Semantics(
              container: true,
              label: summary,
              child: ExcludeSemantics(
                child: Text(
                  summary,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _header(context, 'القطع اللي خرجو'),
            if (played.isEmpty)
              _item(context, 'ما زالت ما خرجت حتى قطعة', key: 'empty')
            else
              for (var n = 0; n < counts.length; n++)
                if (counts[n] > 0)
                  _item(
                    context,
                    strings.text('الرقم {n}، خرج {x} من 7', {
                      'n': '$n',
                      'x': '${counts2[n]}',
                    }),
                    key: 'number-$n',
                  ),
            _header(context, 'اللاعبون'),
            for (final player in players)
              _item(
                context,
                strings.text('{name}، نقاط الخسارة {score}، بيده {count} قطعة', {
                  'name': player.name,
                  'score': '${player.score}',
                  'count': '${handCounts[player.id] ?? 0}',
                }),
                key: 'player-${player.id}',
              ),
            _header(context, 'المخزون'),
            _item(
              context,
              boneyard <= 0
                  ? strings.text('المخزون خاوي')
                  : strings.text(
                      'المخزون فيه {count} قطعة',
                      {'count': '$boneyard'},
                    ),
              key: 'boneyard',
            ),
            _header(context, 'كل القطع بالترتيب'),
            if (startTile != null)
              _item(
                context,
                strings.text('البداية كانت {tile}', {'tile': startTile.id}),
                key: 'start-${startTile.id}',
              ),
            if (played.isEmpty && startTile == null)
              _item(context, 'ما زالت ما خرجت حتى قطعة', key: 'empty-order')
            else
              for (var i = 0; i < played.length; i++)
                _item(
                  context,
                  _playedLine(context, strings, i, played[i]),
                  key: 'played-${played[i].id}-$i',
                ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(strings.text('إغلاق')),
            ),
          ],
        ),
      ),
    );
  }

  String _playedLine(
    BuildContext context,
    AppStrings strings,
    int index,
    RoundTile tile,
  ) {
    final side = tile.side == 'left'
        ? strings.text('اليسار')
        : tile.side == 'right'
        ? strings.text('اليمين')
        : '';
    if (side.isEmpty) {
      return strings.text('{n}. {tile}', {
        'n': '${index + 1}',
        'tile': tile.id,
      });
    }
    return strings.text('{n}. {tile}، على {side}', {
      'n': '${index + 1}',
      'tile': tile.id,
      'side': side,
    });
  }

  List<_RoundPlayer> _players(Map<String, dynamic> snapshot) {
    final raw = snapshot['participants'];
    final scores = snapshot['scores'];
    final out = <_RoundPlayer>[];
    if (raw is List) {
      for (final entry in raw) {
        if (entry is! Map) continue;
        final id = entry['id'];
        final name = entry['name'];
        if (id is! String || id.isEmpty) continue;
        final score = scores is Map ? scores[id] : null;
        out.add(
          _RoundPlayer(
            id: id,
            name: name is String && name.isNotEmpty ? name : id,
            score: score is int ? score : 0,
          ),
        );
      }
    }
    return out;
  }

  Widget _header(BuildContext context, String key) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 4),
    child: Semantics(
      container: true,
      header: true,
      label: AppStrings.of(context).text(key),
      child: ExcludeSemantics(
        child: Text(
          AppStrings.of(context).text(key),
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
    ),
  );

  Widget _item(BuildContext context, String label, {required String key}) =>
      Semantics(
        container: true,
        label: label,
        child: ExcludeSemantics(
          child: Padding(
            key: ValueKey<String>(key),
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(label),
          ),
        ),
      );
}

class _RoundPlayer {
  const _RoundPlayer({
    required this.id,
    required this.name,
    required this.score,
  });

  final String id;
  final String name;
  final int score;
}
