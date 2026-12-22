import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gameplanet/src/core/accessibility/accessibility.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/shared/models/room.dart';

import 'game_live_client.dart';

/// لوحة اللعبة فقط، وتُدرج داخل تفاصيل غرفة GamePlanet الحالية.
///
/// **وكل نصّ يعرضه هذا الملف يمرّ بـ`AppStrings.of(context).text(...)`**،
/// ومفاتيحه العربية مُدرجة في `flutter/strings.json` بترجماتها الثلاث. النصّ
/// العربي الخام في `Text('...')` يُعرض عربيًا لمستخدم إنجليزي ولا يشكو شيء،
/// ولهذا يرفض `check_game_import_readiness.mjs` الحزمة التي تحمله.
///
/// **وعنوانا نتيجة المباراة استثناءٌ مقصود:** `'مبروك الفوز'` و
/// `'حظ موفق في المرة القادمة'` مفتاحان في مترجمات التطبيق الأربع أصلاً، لأن
/// كل الألعاب تعرضهما — فلا يُضافان إلى `strings.json` الخاص باللعبة.
class GamePanel extends ConsumerStatefulWidget {
  const GamePanel({required this.room, required this.currentUserId, super.key});

  final Room room;
  final String currentUserId;

  @override
  ConsumerState<GamePanel> createState() => _GamePanelState();
}

class _GamePanelState extends ConsumerState<GamePanel> {
  late final GameLiveClient _client;
  late final StreamSubscription<Map<String, dynamic>> _eventSubscription;

  /// **حالة لا نصّ:** يُخزَّن المفتاح العربي ويُترجم في موضع العرض. تخزين
  /// النصّ المترجم يجمّده على لغة لحظة الحدث، فلا يتبدّل بتبدّل اللغة.
  String _statusKey = 'حالة اختبار الجودة';

  @override
  void initState() {
    super.initState();
    // **العميل ملك الغرفة لا اللوحة.** الغرفة المشتركة تفتحه عبر
    // `ensureConnection` وتُغلقه عبر `disposeForRoom`؛ فلو أنشأت اللوحة
    // عميلاً خاصاً بها لصار للغرفة اتصالان وحالتان متناقضتان، ولو أغلقته
    // لقطع الاتصال الذي تعتمد عليه الغرفة نفسها.
    _client = GameLiveClient.getForRoom(widget.room);
    _eventSubscription = _client.events.listen((event) {
      if (!mounted) return;
      final type = event['type'] as String?;
      if (type == 'game_started') {
        unawaited(ref.read(audioFeedbackProvider).play(AppSound.gameStarted));
        setState(() => _statusKey = 'بدأت اللعبة');
      } else if (type == 'player_replaced') {
        setState(() => _statusKey = 'تم الاستبدال');
      } else if (type == 'match_won') {
        // **ونتيجة المباراة: نافذة النظام وصوتها (ع١٦).** والاسم `match_won`
        // هو العُرف الذي يفرضه القالب على كل لعبة مستوردة، ويحمل `winnerId`.
        final payload = event['payload'];
        final data = payload is Map && payload['data'] is Map
            ? Map<String, dynamic>.from(payload['data'] as Map)
            : <String, dynamic>{};
        unawaited(
          _showMatchResult(won: data['winnerId'] == widget.currentUserId),
        );
      }
    });
  }

  @override
  void dispose() {
    // الاشتراك وحده يُلغى هنا؛ العميل تبقى حياته بيد الغرفة.
    _eventSubscription.cancel();
    super.dispose();
  }

  /// هل اللاعب **مشارك** لا متفرّج؟
  ///
  /// **والمتفرّج لا نافذة نتيجة له ولا صوت خسارة:** إسماعه «حظ موفق في المرة
  /// القادمة» على مباراة لم يلعبها معلومةٌ كاذبة، وصوتُ خسارةٍ بلا خسارة —
  /// وهو أسوأ من الصمت. ونصّ الحالة وحده يكفي المتفرّج.
  bool get _isParticipant {
    for (final member in widget.room.members) {
      if (member.userId == widget.currentUserId) {
        return member.isListener != true;
      }
    }
    return false;
  }

  /// **نافذة نتيجة المباراة وصوتها — وحدة واحدة لا تُفكَّك (ع١٦).**
  ///
  /// والأصوات والعنوانان من نظام اللعبة المشترك (`AppSound.gameWin` ·
  /// `AppSound.gameLoss` · `مبروك الفوز` · `حظ موفق في المرة القادمة`)، وهي
  /// نفسها في حجر ورقة مقص وكرة الهدف و٩٩ — فيتعلّم اللاعب إشارةً واحدة
  /// يعرفها في كل لعبة، بدل أن يتعلّم لعبةً لعبة.
  ///
  /// **و`won` يُحكم عليه من معرّف الفائز الخادمي مقابل `currentUserId`** — لا من
  /// دور اللاعب ولا من نصّ رسالة: ولو حُكم بالدور لَسمع الفائز صوت الخسارة في
  /// مباراة فاز بها.
  ///
  /// **والنتيجة لا تُخزَّن في `_statusKey`:** تخزين مفتاح عربي في الحالة يجعله
  /// نصّاً معروضاً بلا ترجمة حتى يُوسم بـ`// i18n-key:`، والنافذة وحدها تكفي.
  /// والمفتاحان يمرّان بـ`strings.text(...)` في **موضع العرض** كما تقتضي قاعدة
  /// الملف أعلاه — فلا حالة إضافية ولا وسم.
  Future<void> _showMatchResult({required bool won, String? detail}) async {
    if (!mounted) return;
    final strings = AppStrings.of(context);
    final title = strings.text(won ? 'مبروك الفوز' : 'حظ موفق في المرة القادمة');
    // المتفرّج يسمع صوت النهاية **بلا حكم**: لا فوز له ولا خسارة.
    final sound = _isParticipant
        ? (won ? AppSound.gameWin : AppSound.gameLoss)
        : AppSound.gameStopped;
    unawaited(ref.read(audioFeedbackProvider).play(sound));
    Accessibility.announce(context, title);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: detail == null ? null : Text(detail),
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
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final status = strings.text(_statusKey);
    return Semantics(
      container: true,
      label: strings.text('لوحة اختبار الجودة'),
      child: Semantics(
        liveRegion: true,
        label: strings.text('حالة اللعبة: {status}', {'status': status}),
        child: Column(
          children: [
            Text(status),
            // **ولا تُلفّ زرّاً حقيقياً في `Semantics` للوسم (ع١٣):** الزرّ
            // الحقيقي **حدُّ دلالات** بذاته، و`container: false` (الافتراضي)
            // **لا يدمج** الوسم فيه ⇒ **عقدتان لعمل واحد**، فيقف قارئ الشاشة
            // مرّتين — مرّة على وسمٍ بلا فعل ومرّة على الزرّ. ونصّ الزرّ **هو**
            // وسمه، فلا غلاف أصلاً.
            FilledButton(
              onPressed: () => _client.sendMove({'type': 'move'}),
              child: Text(strings.text('حركة اختبار الجودة')),
            ),
          ],
        ),
      ),
    );
  }
}
