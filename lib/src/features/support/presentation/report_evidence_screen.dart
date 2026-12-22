import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/support/report_evidence_logic.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/models/direct_message.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../auth/application/session_controller.dart';
import '../../social/data/social_repository.dart';
import '../../messages/presentation/voice_message_card.dart';

/// شاشة اختيار دليل البلاغ.
///
/// **ما تعرضه:** محادثة المُبلِّغ مع الطرف الآخر **كاملة** — ما أرسله وما
/// استلمه — بوسم جهة كل رسالة. فيختار ما يؤيد بلاغه، ويسمع الصوتية قبل أن
/// يختارها ليتأكد منها. ثم «موافق» فيعود مصحوباً بالمختارات.
///
/// **ولماذا المحادثة كاملة لا رسائل الطرف الآخر وحدها:** لو عرضنا ما استلمه
/// وحده لبدا المُبلَّغ عنه وحده في القفص، والإدارة لا ترى السياق. وقد يكون
/// المُبلِّغ هو البادئ. فالسرد كاملاً **يحمي الطرفين**: يمنع بلاغاً ظالماً،
/// ويمنع أيضاً اتهام المُبلِّغ بأنه انتقى.
///
/// **ولا شيء من هذا يُرسل تلقائياً:** الاختيار فعل واعٍ بيد المستخدم، وما لم
/// يختره لا يخرج من الشاشة إطلاقاً.
class ReportEvidenceScreen extends ConsumerStatefulWidget {
  const ReportEvidenceScreen({
    super.key,
    required this.peer,
  });

  /// الطرف الآخر في المحادثة.
  final AppUser peer;

  @override
  ConsumerState<ReportEvidenceScreen> createState() =>
      _ReportEvidenceScreenState();
}

class _ReportEvidenceScreenState extends ConsumerState<ReportEvidenceScreen> {
  /// المختارات بمعرّفاتها — لا بالفهارس، فالقائمة تتحدّث لحظياً.
  final Set<String> _selectedIds = <String>{};

  /// دالّة التشغيل التي تسلّمها كل بطاقة صوتية — بمفتاح معرّف الرسالة.
  ///
  /// **ومفتاحها المعرّف لا الفهرس:** القائمة تُبنى بترتيب الأحدث أولاً وقد
  /// تُضاف رسالة جديدة فيتغيّر الترتيب، فمفتاح بالفهرس يشير إلى البطاقة
  /// الخطأ. وبالمعرّف يبقى الربط صحيحاً مهما تغيّر الترتيب.
  final Map<String, Future<void> Function()> _voicePlayers =
      <String, Future<void> Function()>{};

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final currentUser = ref.watch(authControllerProvider).user;
    if (currentUser == null) {
      return GamePlanetScaffold(
        title: strings.text('إرفاق دليل'),
        showBackButton: true,
        body: Center(child: Text(strings.text('يجب تسجيل الدخول للمتابعة.'))),
      );
    }

    final conversationId = socialConversationId(currentUser.id, widget.peer.id);
    final messagesAsync = ref.watch(directMessagesProvider(conversationId));

    return GamePlanetScaffold(
      title: strings.text('إرفاق دليل'),
      showBackButton: true,
      body: messagesAsync.when(
        loading: () => Center(child: Text(strings.text('جارٍ التحميل'))),
        error: (_, _) => Center(
          child: Text(strings.text('تعذر تحميل الرسائل. حاول مرة أخرى.')),
        ),
        data: (messages) {
          // **الترتيب الأحدث أولاً:** من يبلغ غالباً يتذكر آخر ما جرى. ولو
          // رتّبنا الأقدم أولاً لاحتاج أن يمرّ على المحادثة كلها ليصل إلى ما
          // أزعجه. وهذا فرق حقيقي لمن يستعمل قارئ الشاشة.
          final ordered = messages.reversed.toList(growable: false);
          if (ordered.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  strings.text('لا توجد رسائل بينكما لإرفاقها.'),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: ordered.length,
                  itemBuilder: (context, index) => _buildMessageTile(
                    context,
                    strings,
                    ordered[index],
                    currentUser.id,
                  ),
                ),
              ),
              _buildFooter(context, strings, ordered, currentUser.id),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMessageTile(
    BuildContext context,
    AppStrings strings,
    DirectMessage message,
    String currentUserId,
  ) {
    final isMine = message.senderId == currentUserId;
    final selected = _selectedIds.contains(message.id);

    final timeLabel = _formatTime(message.sentAt);
    final sideLabel = isMine ? strings.text('منك') : strings.text('منه');
    final stateLabel = selected
        ? strings.text('محددة')
        : strings.text('غير مختارة');
    final bodyLabel = message.body.trim().isEmpty
        ? strings.text('رسالة بلا نصّ')
        : message.body;

    // ── الرسالة الصوتية: لها **فعلان** لا فعل ─────────────────────────────
    //
    // **العطل الذي نتجنّبه:** المُبلِّغ الكفيف يجب أن **يسمع** الرسالة قبل أن
    // يختارها (وهذا مقصود الميزة)، ويجب أن **يختارها**. ولو صارت الصفّ فعلاً
    // واحداً لسُلب أحد الحقّين: إمّا اختار بلا سماع، أو سمع بلا اختيار.
    //
    // **والحلّ بالعُرف نفسه المستعمل في المشروع** (`rooms_screen` و
    // `friends_screen`): اللمس يختار، والضغط الطويل يُشغّل، مع `onLongPressHint`
    // يجعل قارئ الشاشة **يعلن** الفعل الثاني بدل أن يخبّئه. وبدون التلميح لا
    // يعلم المستخدم أن للصفّ فعلاً ثانياً أصلاً.
    final preview = message.isVoice
        ? Semantics(
            excludeSemantics: true,
            label: strings.text('رسالة صوتية'),
            child: VoiceMessageCard(
              message: message,
              isMine: isMine,
              isListened: message.isListened,
              // **نلتقط دالّة التشغيل الحقيقية من البطاقة** بدل تكرار مشغّل
              // الصوت هنا. فحالة «يُشغّل/متوقف/جارٍ التحميل» تبقى في موضع
              // واحد، والضغط الطويل ينادي الدالّة نفسها التي يناديها الزرّ.
              onReady: (play) {
                if (_voicePlayers[message.id] != play) {
                  _voicePlayers[message.id] = play;
                }
              },
            ),
          )
        : Text(bodyLabel);

    return Semantics(
      container: true,
      excludeSemantics: true,
      // **الوصف المنطوق جملة واحدة مرتّبة:** الجهة، ثم الحالة، ثم المحتوى،
      // ثم الوقت. وترتيبٌ غير هذا يجعل المستخدم يسأل «مَن قال هذا؟» قبل أن
      // يسمع النصّ، فلا يفهم ما سمع.
      label: '$sideLabel، $stateLabel، $bodyLabel، $timeLabel',
      hint: message.isVoice
          ? strings.text('اضغط مرتين للتحديد، واضغط مطوّلاً للتشغيل.')
          : strings.text('اضغط مرتين للتحديد أو لإلغائه.'),
      selected: selected,
      onTap: () => _toggleSelection(message, selected),
      onLongPress: message.isVoice
          ? () => _playVoice(message)
          : null,
      onLongPressHint: message.isVoice
          ? strings.text('تشغيل الرسالة الصوتية')
          : null,
      child: CheckboxListTile(
        value: selected,
        // **`null` مقصود:** الوسم المحيط هو الذي يحمل `onTap`، فتمرير دالّة هنا
        // يُنتج **إجراءين لنفس اللمسة** فيتقلّب الاختيار مرّتين ويرجع مكانه.
        // والصفّ كلّه هدف لمس، والمربّع يُعرض للدلالة البصرية لا للتحكم.
        onChanged: null,
        controlAffinity: ListTileControlAffinity.leading,
        title: preview,
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '${isMine ? strings.text('منك') : strings.text('منه')} · '
            '$timeLabel',
          ),
        ),
      ),
    );
  }

  /// يبدّل اختيار الرسالة — **المسار الوحيد** للاختيار.
  ///
  /// موضع واحد مقصود: لو تعدّدت مسارات الاختيار (المربّع والصفّ والوسم) لتقلّب
  /// الاختيار مرّتين لنفس الفعل. ولذلك `onChanged: null` أعلاه وهذا يُستدعى من
  /// `onTap` في الوسم وحده.
  void _toggleSelection(DirectMessage message, bool wasSelected) {
    setState(() {
      if (wasSelected) {
        _selectedIds.remove(message.id);
      } else {
        _selectedIds.add(message.id);
      }
    });
    // نغمة قصيرة تؤكد الاختيار ورفعه. والمستخدم الكفيف يحتاج تأكيداً مسموعاً
    // لأن مربع الاختيار بصري، ولأن الصفّ كلّه يُغيّر مظهره بلا صوت.
    unawaited(
      ref
          .read(audioFeedbackProvider)
          .play(
            wasSelected ? AppSound.messageReceived : AppSound.messageSent,
          ),
    );
  }

  /// يُشغّل الرسالة الصوتية من قارئ الشاشة بالضغط الطويل.
  ///
  /// **والضغط الطويل لا اللمس المفرد** لأن اللمس محجوز للاختيار، ولكي لا
  /// يُنقل المستخدم بين فعلين متضادّين بلمسة واحدة. والدالّة المُناداة هي
  /// **دالّة البطاقة نفسها** (تصل عبر `onReady`)، فلا نسختان تنحرفان.
  Future<void> _playVoice(DirectMessage message) async {
    final play = _voicePlayers[message.id];
    if (play == null) {
      // البطاقة لم تُسلّم دالّتها بعد (لم يُبنَ الإطار). لا ندّعي التشغيل.
      Accessibility.announce(
        context,
        AppStrings.of(context).text('تعذر تشغيل الدليل الصوتي.'),
      );
      return;
    }
    Accessibility.announce(
      context,
      AppStrings.of(context).text('جارٍ تشغيل الرسالة الصوتية...'),
    );
    await play();
  }

  Widget _buildFooter(
    BuildContext context,
    AppStrings strings,
    List<DirectMessage> ordered,
    String currentUserId,
  ) {
    // **التوسيع بالسياق يقع هنا لا في شاشة الملف الشخصي:** لأن المحادثة
    // الكاملة لا توجد إلا في هذه الشاشة. ولو أعدنا قراءتها هناك لأعدنا بناء
    // القائمة مرتين وربما بحالة مختلفة (رسالة وصلت بين الفتح والإغلاق).
    final conversation = ordered
        .map((m) => _toItem(m, currentUserId))
        .toList(growable: false);

    // **والتحقق على المختار وحده:** الحدّ (٢٠ رسالة و١٢٠٠ حرف) يُفصَل به على
    // اختيار المُبلِّغ، لا على ما أضفناه سياقاً. والمُبلِّغ لا يتحكم في السياق،
    // فلا يُعاقَب على طوله.
    final selectedItems = conversation
        .where((item) => _selectedIds.contains(item.messageId))
        .toList(growable: false);
    final decision = resolveReportEvidence(selectedItems);

    final expanded = decision.allowed
        ? expandWithContext(
            conversation: conversation,
            selectedIds: _selectedIds,
          )
        : const <ReportEvidenceItem>[];

    final rejectionText = switch (decision.rejection) {
      ReportEvidenceRejection.empty => strings.text('لم تختر أي رسالة بعد.'),
      ReportEvidenceRejection.bothPartiesRequired => strings.text(
        'يرجى تحقيق شروط الإبلاغ: رسائل من الطرفين.',
      ),
      ReportEvidenceRejection.tooMany => strings.text(
        'عدد الرسائل المختارة كثير. أرفق ما يكفي لإظهار ما جرى.',
      ),
      ReportEvidenceRejection.tooLong => strings.text(
        'الدليل المختار طويل. أرفق رسائل أقل.',
      ),
      null => '',
    };

    // **ونُعلن عدد السياق المضاف:** من يستعمل قارئ الشاشة يجب أن يعرف أن
    // الإرفاق يحمل أكثر مما اختار، وإلا فُوجئ بأن المشرف رأى رسائل لم يخترها.
    final contextCount = expanded.length - selectedItems.length;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              decision.allowed
                  ? strings.text('اخترت {count} رسالة.', {
                      'count': '${decision.items.length}',
                    })
                  : rejectionText,
              textAlign: TextAlign.center,
            ),
            if (decision.allowed && contextCount > 0) ...[
              const SizedBox(height: 4),
              Text(
                strings.text(
                  'سيُرفق معها {count} رسالة مجاورة للسياق، وستُوسَم [سياق].',
                  {'count': '$contextCount'},
                ),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 8),
            FilledButton.icon(
              // **معطّل عند الرفض لا مخفيّ:** الإخفاء يجعل الزر يختفي بلا
              // إعلان فيظن المستخدم أن الشاشة تعطلت. والتعطيل مع سبب منطوق
              // يدلّه على ما ينقصه.
              onPressed: decision.allowed
                  ? () => Navigator.of(context).pop(expanded)
                  : null,
              icon: const Icon(Icons.check_outlined),
              label: Text(strings.text('موافق')),
            ),
          ],
        ),
      ),
    );
  }

  /// يحوّل رسالة المحادثة إلى عنصر دليل — موضع واحد للتحويل فلا تنحرف النسخ.
  ReportEvidenceItem _toItem(DirectMessage message, String currentUserId) {
    return ReportEvidenceItem(
      messageId: message.id,
      authorId: message.senderId,
      authoredByMe: message.senderId == currentUserId,
      text: message.body,
      sentAtIso: message.sentAt.toUtc().toIso8601String(),
      audioUrl: message.audioUrl,
      durationMs: message.durationMs,
    );
  }

  String _formatTime(DateTime date) {
    final local = date.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }
}
