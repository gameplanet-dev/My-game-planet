import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/theme/gameplanet_theme.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/models/support_ticket.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../auth/data/user_profile_repository.dart';
import '../../support/data/support_ticket_repository.dart';
import 'report_evidence_player.dart';
import '../../../core/accessibility/modal_accessibility.dart';

class AdminTicketDetailScreen extends ConsumerStatefulWidget {
  const AdminTicketDetailScreen({super.key, required this.ticket});

  final SupportTicket ticket;

  @override
  ConsumerState<AdminTicketDetailScreen> createState() =>
      _AdminTicketDetailScreenState();
}

class _AdminTicketDetailScreenState
    extends ConsumerState<AdminTicketDetailScreen> {
  late final TextEditingController _replyController;
  late SupportTicketStatus _selectedStatus;
  bool _isSaving = false;

  /// **معرّف المستخدم المُبلَّغ عنه يُقرأ مرّة واحدة عند البناء.**
  ///
  /// ولا يُقرأ داخل `build` مباشرةً: كل إعادة رسم (وهي كثيرة في هذه الشاشة —
  /// كتابة الردّ تُعيد الرسم) كانت تُطلق طلباً جديداً. فالحقل هنا يثبّت النداء.
  late final String? _reportedUserId = widget.ticket.reportedUserId;

  @override
  void initState() {
    super.initState();
    _replyController =
        TextEditingController(text: widget.ticket.adminReply ?? '');
    _selectedStatus = widget.ticket.status;
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    final s = AppStrings.of(context);
    setState(() => _isSaving = true);
    try {
      final replyText = _replyController.text.trim();
      await ref
          .read(supportTicketRepositoryProvider)
          .updateTicketStatusAndReply(
            widget.ticket.id,
            _selectedStatus,
            replyText,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.text('تم حفظ الرد وتحديث حالة التذكرة بنجاح')),
            backgroundColor: context.gp.success,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${s.text('تعذر حفظ التغييرات')}: $e'),
            backgroundColor: GamePlanetColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  /// يحذف التذكرة **ومقاطع دليلها** — إجراء إداري لا رجعة فيه.
  ///
  /// **ولماذا كان للمشرف حذف بلا زر:** القاعدة تسمح للمشرف بالحذف
  /// (`allow delete: ... || isAdmin()`)، والمستودع يعرف `deleteTicket`، وشاشتا
  /// صاحب التذكرة فيهما الزر — **وشاشة الإدارة وحدها لا**. فكان المسؤول يرى
  /// تذكرة منتهية ولا يجد ما يُنظّفها به، فيُضطر إلى حذفها من وحدة تحكم
  /// Firestore. والنتيجة أن التذاكر المعالَجة تتراكم، ومعها مقاطع الأدلة.
  ///
  /// **والحذف يُنظّف المخزنين:** الوثيقة في Firestore، والمقاطع في مخزن الأدلة
  /// عبر الخادم. ولو حُذفت الوثيقة وحدها لبقي الصوت في المخزن بلا سند.
  Future<void> _deleteTicket() async {
    final s = AppStrings.of(context);
    final confirmed = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.text('حذف التذكرة نهائياً؟')),
        content: Text(
          widget.ticket.evidenceIds.isEmpty
              ? s.text('ستُحذف التذكرة من قاعدة البيانات. لا يمكن التراجع.')
              : s.text(
                  'ستُحذف التذكرة ومقاطع دليلها الصوتي ({count}) من الخادم. لا يمكن التراجع.',
                  {'count': '${widget.ticket.evidenceIds.length}'},
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.text('إلغاء')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: GamePlanetColors.danger,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.text('نعم، احذف')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isSaving = true);
    try {
      final failedEvidence = await ref
          .read(supportTicketRepositoryProvider)
          .deleteTicket(widget.ticket.id);
      if (!mounted) return;
      final message = failedEvidence == 0
          ? s.text('تم حذف التذكرة ودليلها.')
          : s.text(
              'تم حذف التذكرة، لكن تعذر حذف {count} مقطع دليل من الخادم. أعد المحاولة أو أبلغ المطوّر.',
              {'count': '$failedEvidence'},
            );
      Accessibility.announce(context, message);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              failedEvidence == 0 ? context.gp.success : context.gp.warning,
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      final message = '${s.text('تعذر حذف التذكرة')}: $e';
      Accessibility.announce(context, message);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: GamePlanetColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final isResolved = _selectedStatus == SupportTicketStatus.resolved;
    final parsed = _parseTicketDescription(
      widget.ticket.description,
      widget.ticket.evidenceIds,
    );
    final isReport = widget.ticket.reportedUserId != null;
    final embeddedVoiceIds = parsed.evidenceMessages
        .map((m) => m.voiceEvidenceId)
        .whereType<String>()
        .toSet();
    final remainingVoiceIds = widget.ticket.evidenceIds
        .where((id) => !embeddedVoiceIds.contains(id))
        .toList();

    return GamePlanetScaffold(
      title: s.text('إدارة التذكرة'),
      showBackButton: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isResolved
                                ? context.gp.success.withValues(alpha: 0.2)
                                : context.gp.warning.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isResolved
                                  ? context.gp.success
                                  : context.gp.warning,
                            ),
                          ),
                          child: Text(
                            isResolved
                                ? s.text('تمت المعالجة')
                                : s.text('قيد المراجعة'),
                            style: TextStyle(
                              color: isResolved
                                  ? context.gp.success
                                  : context.gp.warning,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Text(
                          _typeLabel(widget.ticket.type, s),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.ticket.subject,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.email_outlined, size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: SelectableText(
                            widget.ticket.email,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.access_time_outlined, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          _formatDate(widget.ticket.createdAt),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _ReportPartiesCard(
              ownerId: widget.ticket.ownerId,
              reportedUserId: _reportedUserId,
            ),
            const SizedBox(height: 20),
            if (parsed.userText.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      isReport
                          ? s.text('نص البلاغ المكتوب:')
                          : s.text('وصف التذكرة المرسل من المستخدم:'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  _DescriptionTtsPlayer(text: parsed.userText),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                child: SelectableText(
                  parsed.userText,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
            if (parsed.evidenceMessages.isNotEmpty) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.chat_outlined, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    s.text('سجل المحادثة المرفق كدليل:'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final message in parsed.evidenceMessages) ...[
                _EvidenceMessageCard(message: message, strings: s),
                const SizedBox(height: 8),
              ],
            ],
            // ── الأدلة الصوتية غير المدمجة ──────────────────────────────────
            if (remainingVoiceIds.isNotEmpty) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.attachment_outlined, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    s.text('الدليل الصوتي المرفق ({count})', {
                      'count': '${remainingVoiceIds.length}',
                    }),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                s.text('اضغط تشغيل لتسمع المقطع الذي أرفقه المُبلِّغ.'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < remainingVoiceIds.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ReportEvidencePlayer(
                          evidenceId: remainingVoiceIds[i],
                          label: s.text('مقطع {number} من الأدلة', {
                            'number': '${i + 1}',
                          }),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 28),
            const Divider(),
            const SizedBox(height: 20),
            Text(
              s.text('رد الإدارة:'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _replyController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: s.text('اكتب رد الإدارة الذي سيظهر للمستخدم هنا...'),
                border: const OutlineInputBorder(),
                filled: true,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              s.text('تحديث حالة التذكرة:'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<SupportTicketStatus>(
              segments: [
                ButtonSegment(
                  value: SupportTicketStatus.underReview,
                  label: Text(s.text('قيد المراجعة')),
                  icon: const Icon(Icons.hourglass_empty),
                ),
                ButtonSegment(
                  value: SupportTicketStatus.resolved,
                  label: Text(s.text('تمت المعالجة')),
                  icon: const Icon(Icons.check_circle_outline),
                ),
              ],
              selected: {_selectedStatus},
              onSelectionChanged: (set) {
                if (set.isNotEmpty) {
                  setState(() => _selectedStatus = set.first);
                }
              },
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _isSaving ? null : _saveChanges,
              icon: _isSaving
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.onPrimary,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(
                _isSaving
                    ? s.text('جار الحفظ...')
                    : s.text('حفظ الرد وتحديث الحالة'),
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 14),
            // **زر منفصل بمسافة، لا بجانب زر الحفظ ولا في شريط العنوان:**
            // الحذف لا رجعة فيه، ووضعه ملاصقاً للحفظ يجعل خطأ الإصبع كارثة،
            // ووضعه أيقونة في الأعلى يجعله غير مكتشَف لقارئ الشاشة. فنصّ
            // صريح في الأسفل بعد تأكيد.
            OutlinedButton.icon(
              onPressed: _isSaving ? null : _deleteTicket,
              icon: const Icon(Icons.delete_forever_rounded),
              label: Text(s.text('حذف التذكرة ودليلها')),
              style: OutlinedButton.styleFrom(
                foregroundColor: GamePlanetColors.danger,
                side: const BorderSide(color: GamePlanetColors.danger),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _typeLabel(SupportTicketType type, AppStrings s) => switch (type) {
        SupportTicketType.suggestion => s.text('اقتراح'),
        SupportTicketType.appProblem => s.text('مشكلة في التطبيق'),
        SupportTicketType.accountProblem => s.text('مشكلة في الحساب'),
      };

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }
}

/// **طرفا البلاغ: من أبلغ، وعن من أبلغ.**
///
/// **ولماذا وُجد هذا الشريط:** كان المُشرف يقرأ دليل البلاغ — وفيه «[منك]»
/// و«[منه]» مكتوبتين **من منظور المُبلِّغ** (`buildReportEvidenceText`) — ثم
/// يقرأ بلا أن يعرف من هما. ووثيقة التذكرة تحمل `ownerId` (المُبلِّغ) و
/// `reportedUserId` (المُبلَّغ عنه) وكلاهما محفوظ، لكن **لا شاشة إدارة كانت
/// تعرضهما**، فيقرأ المُشرف حواراً لا يعرف صاحبيه ويبني عليه قرار حظر.
///
/// **والمعرّف يُعرض مع الاسم لا الاسم وحده:** المعرّف هو ما يُستعمل في إجراء
/// الحظر وفي البحث عن سجلّ المحظورين، والاسم وحده لا يكفي (الأسماء تتشابه
/// والأسماء تُغيَّر). والمعرّف `SelectableText` ليُنسخ بلا ريتايب.
class _ReportPartiesCard extends ConsumerWidget {
  const _ReportPartiesCard({required this.ownerId, required this.reportedUserId});

  /// معرّف المُبلِّغ — مأخوذ من وثيقة التذكرة نفسها لا من جلسة المشرف.
  final String ownerId;

  /// معرّف المُبلَّغ عنه، أو `null` لتذكرة ليست بلاغاً (اقتراح · مشكلة تطبيق).
  final String? reportedUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppStrings.of(context);
    final reported = reportedUserId?.trim() ?? '';

    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.groups_outlined, size: 18),
                const SizedBox(width: 6),
                Text(
                  s.text('طرفا البلاغ'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _PartyRow(
              icon: Icons.person_outline,
              roleLabel: s.text('المُبلِّغ'),
              userId: ownerId,
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            if (reported.isEmpty)
              // **ولا نطبع سطراً فارغاً بصمت:** تذكرة اقتراح لا طرف لها
              // ثانٍ، والمُشرف إن رأى فراغاً ظنّ الحقل فقد. فنقولها صراحةً.
              Row(
                children: [
                  const Icon(Icons.person_outline, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.text('لا طرف ثانٍ — هذه ليست تذكرة بلاغ.'),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              )
            else
              _PartyRow(
                icon: Icons.person_off_outlined,
                roleLabel: s.text('المُبلَّغ عنه'),
                userId: reported,
              ),
          ],
        ),
      ),
    );
  }
}

/// سطر طرف واحد: الدور، والاسم بعد تحميله، والمعرّف.
///
/// **وتُعرض الجهالة صراحةً لا بفراغ:** إن فشل التحميل أو لم تُوجد الوثيقة
/// (حساب محذوف مثلاً) نقولها، لأن السطر الفارغ تحت اسم دور يوهم بأن
/// المستخدم بلا اسم.
class _PartyRow extends ConsumerWidget {
  const _PartyRow({
    required this.icon,
    required this.roleLabel,
    required this.userId,
  });

  final IconData icon;
  final String roleLabel;
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppStrings.of(context);
    final trimmed = userId.trim();
    final profile = trimmed.isEmpty
        ? const AsyncValue<AppUser?>.data(null)
        : ref.watch(userProfileByIdProvider(trimmed));

    final name = profile.maybeWhen(
      data: (user) => user?.displayName.trim(),
      orElse: () => null,
    );

    // **الاسم المؤقّت أثناء التحميل ليس «غير معروف»:** الفرق بين «جاري
    // التحميل» و«لا يوجد» فرق في المعنى للمشرف، فلا نخلطهما.
    final nameText = profile.when(
      loading: () => s.text('جار التحميل...'),
      error: (_, _) => s.text('تعذّر تحميل الاسم'),
      data: (user) => (name == null || name.isEmpty)
          ? s.text('لا اسم محفوظ لهذا المستخدم')
          : name,
    );

    final isAdmin = profile.maybeWhen(
      data: (user) => user?.isAdmin ?? false,
      orElse: () => false,
    );

    // **والوسم مدمِج لا مكرّر:** `Semantics` واحدة تحمل الجملة كاملة ومنع
    // الابن أن يُقرأ وحده — وإلا نطق قارئ الشاشة الدور والاسم والمعرّف مرّتين
    // (عرف المشروع: خارجيّ مدمِج يلزمه `excludeSemantics`).
    final semanticsLabel = '$roleLabel: $nameText'
        '${trimmed.isEmpty ? '' : '، ${s.text('المعرّف')}: $trimmed'}'
        '${isAdmin ? '، ${s.text('مشرف')}' : ''}';

    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 18),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '$roleLabel: ',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Flexible(
                        child: Text(
                          nameText,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      if (isAdmin) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: context.gp.warning.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: context.gp.warning),
                          ),
                          child: Text(
                            s.text('مشرف'),
                            style: TextStyle(
                              fontSize: 11,
                              color: context.gp.warning,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (trimmed.isNotEmpty)
                    // **`SelectableText` لا `Text`:** المعرّف يُنسخ ليُلصق في
                    // إجراء الحظر أو في البحث — وهو أصل استخدام هذا السطر.
                    SelectableText(
                      trimmed,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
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

class _ParsedEvidenceMessage {
  const _ParsedEvidenceMessage({
    required this.isReporter,
    required this.isVoice,
    required this.time,
    required this.isContext,
    required this.body,
    this.voiceEvidenceId,
  });

  final bool isReporter;
  final bool isVoice;
  final String time;
  final bool isContext;
  final String body;
  final String? voiceEvidenceId;
}

({String userText, List<_ParsedEvidenceMessage> evidenceMessages})
    _parseTicketDescription(
  String rawDescription,
  List<String> evidenceIds,
) {
  final markerIndex = rawDescription.indexOf('— دليل البلاغ —');
  if (markerIndex == -1) {
    return (userText: rawDescription.trim(), evidenceMessages: const []);
  }

  var userText = rawDescription.substring(0, markerIndex).trim();
  if (userText.endsWith('--- أدلة البلاغ ---')) {
    userText = userText
        .substring(0, userText.length - '--- أدلة البلاغ ---'.length)
        .trim();
  }

  final evidenceText =
      rawDescription.substring(markerIndex + '— دليل البلاغ —'.length).trim();
  if (evidenceText.isEmpty) {
    return (userText: userText, evidenceMessages: const []);
  }

  final lines = evidenceText.split('\n');
  final messages = <_ParsedEvidenceMessage>[];
  var voiceIndex = 0;

  final headerRegex = RegExp(
    r'^\s*\[(المُبلِّغ|المُبلَّغ عنه)\]\s*\[(رسالة كتابية|رسالة صوتية)\]\s*\[([^\]]+)\](\s*\[سياق\])?',
  );

  bool? currentIsReporter;
  bool currentIsVoice = false;
  String currentTime = '';
  bool currentIsContext = false;
  final currentBodyLines = <String>[];

  void flush() {
    if (currentIsReporter != null) {
      String? voiceId;
      if (currentIsVoice && !currentIsContext) {
        if (voiceIndex < evidenceIds.length) {
          voiceId = evidenceIds[voiceIndex];
          voiceIndex++;
        }
      }
      messages.add(
        _ParsedEvidenceMessage(
          isReporter: currentIsReporter,
          isVoice: currentIsVoice,
          time: currentTime,
          isContext: currentIsContext,
          body: currentBodyLines.join('\n').trim(),
          voiceEvidenceId: voiceId,
        ),
      );
      currentBodyLines.clear();
    }
  }

  for (final line in lines) {
    final match = headerRegex.firstMatch(line.trim());
    if (match != null) {
      flush();
      currentIsReporter = match.group(1) == 'المُبلِّغ';
      currentIsVoice = match.group(2) == 'رسالة صوتية';
      currentTime = match.group(3) ?? '';
      currentIsContext = match.group(4) != null;
    } else {
      if (line.trim().isNotEmpty) {
        currentBodyLines.add(line);
      }
    }
  }
  flush();

  return (userText: userText, evidenceMessages: messages);
}

class _EvidenceMessageCard extends StatelessWidget {
  const _EvidenceMessageCard({
    required this.message,
    required this.strings,
  });

  final _ParsedEvidenceMessage message;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final isReporter = message.isReporter;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final warningColor = context.gp.warning;
    final roleColor = isReporter ? primaryColor : warningColor;
    final roleBg = isReporter
        ? primaryColor.withValues(alpha: 0.12)
        : warningColor.withValues(alpha: 0.12);

    final roleLabel = isReporter
        ? strings.text('المُبلِّغ')
        : strings.text('المُبلَّغ عنه');

    final semanticsLabel = isReporter
        ? '${strings.text('المُبلِّغ')}: ${message.isVoice ? strings.text('رسالة صوتية من المُبلِّغ') : message.body}'
        : '${strings.text('المُبلَّغ عنه')}: ${message.isVoice ? strings.text('رسالة صوتية من المُبلَّغ عنه') : message.body}';

    return Semantics(
      label: semanticsLabel,
      child: Card(
        elevation: 0,
        color: roleBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: roleColor.withValues(alpha: 0.35),
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isReporter ? Icons.person : Icons.person_off_outlined,
                    size: 18,
                    color: roleColor,
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: roleColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: roleColor),
                    ),
                    child: Text(
                      roleLabel,
                      style: TextStyle(
                        color: roleColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (message.isContext) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        strings.text('سياق'),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                            ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (message.time.isNotEmpty)
                    Text(
                      message.time.length >= 16
                          ? message.time.substring(0, 16).replaceAll('T', ' ')
                          : message.time,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 11,
                          ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (message.isVoice && message.voiceEvidenceId != null)
                ReportEvidencePlayer(
                  evidenceId: message.voiceEvidenceId!,
                  label: isReporter
                      ? strings.text('رسالة صوتية من المُبلِّغ')
                      : strings.text('رسالة صوتية من المُبلَّغ عنه'),
                )
              else if (message.body.isNotEmpty)
                SelectableText(
                  message.body,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.4,
                      ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DescriptionTtsPlayer extends StatefulWidget {
  const _DescriptionTtsPlayer({required this.text});
  final String text;

  @override
  State<_DescriptionTtsPlayer> createState() => _DescriptionTtsPlayerState();
}

class _DescriptionTtsPlayerState extends State<_DescriptionTtsPlayer> {
  FlutterTts? _flutterTts;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() {
    try {
      final tts = FlutterTts();
      _flutterTts = tts;
      tts.setStartHandler(() {
        if (mounted) setState(() => _isPlaying = true);
      });
      tts.setCompletionHandler(() {
        if (mounted) setState(() => _isPlaying = false);
      });
      tts.setCancelHandler(() {
        if (mounted) setState(() => _isPlaying = false);
      });
      tts.setErrorHandler((_) {
        if (mounted) setState(() => _isPlaying = false);
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _flutterTts?.stop();
    super.dispose();
  }

  Future<void> _toggle() async {
    final tts = _flutterTts;
    if (tts == null) return;
    if (_isPlaying) {
      await tts.stop();
      if (mounted) setState(() => _isPlaying = false);
    } else {
      try {
        await tts.setLanguage('ar');
        await tts.setSpeechRate(0.5);
        await tts.speak(widget.text);
      } catch (_) {
        if (mounted) setState(() => _isPlaying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final isTextEmpty = widget.text.trim().isEmpty;
    return OutlinedButton.icon(
      onPressed: isTextEmpty ? null : _toggle,
      icon: Icon(
        _isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded,
        size: 18,
      ),
      label: Text(
        _isPlaying ? s.text('إيقاف الاستماع') : s.text('استمع للبلاغ'),
        style: const TextStyle(fontSize: 13),
      ),
      style: OutlinedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
    );
  }
}
