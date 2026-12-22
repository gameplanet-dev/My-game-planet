import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/support/report_evidence_logic.dart';
import '../../../core/support/support_ticket_client.dart';
import '../../../shared/models/support_ticket.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../auth/application/session_controller.dart';
import '../data/report_evidence_client.dart';
import '../data/support_ticket_repository.dart';

/// ما يُمرَّر إلى نموذج التذكرة عند فتحه من مسار البلاغ.
///
/// **ولماذا كائن مستقل لا معاملات متفرقة:** نموذج التذكرة يُفتح من مسارين:
/// من شاشة الدعم فارغاً، ومن الملف الشخصي **بدليل جاهز**. والتمييز بين
/// الحالتين في بناء الشاشة صار أسهل بمعامل واحد يُفحص وجوده.
class CreateTicketPrefill {
  const CreateTicketPrefill({
    required this.type,
    required this.subject,
    required this.description,
    this.attachedVoiceMessages = const [],
    this.reportedUserId,
    this.reportedUserName,
    this.hasVoiceEvidence = false,
  });

  final SupportTicketType type;
  final String subject;

  /// نصّ الدليل المرتّب — يُوضع في الوصف مباشرةً ليقدر المُبلِّغ أن يزيد عليه.
  final String description;

  /// الرسائل الصوتية المختارة، نسخها تُرفع مع التذكرة.
  final List<ReportEvidenceItem> attachedVoiceMessages;

  final String? reportedUserId;
  final String? reportedUserName;
  final bool hasVoiceEvidence;
}

class CreateTicketScreen extends ConsumerStatefulWidget {
  const CreateTicketScreen({super.key, this.prefill});

  /// يملأ الحقول مسبقاً عند الفتح من مسار البلاغ، ويكون `null` عند الفتح
  /// العادي من شاشة الدعم.
  final CreateTicketPrefill? prefill;

  @override
  ConsumerState<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends ConsumerState<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  SupportTicketType? _type;
  bool _isSending = false;
  SupportTicket? _savedTicket;

  bool get _isReport => widget.prefill != null;

  @override
  void initState() {
    super.initState();
    final prefill = widget.prefill;
    if (prefill != null) {
      _type = prefill.type;
      // لا نملأ العنوان أو الوصف مسبقاً في مسار البلاغ:
      // يجب على المُبلِّغ كتابة عنوان ووصف صريحين لبلاغه
      // (العنوان 10-30 حرفاً، والوصف 50-300 حرفاً)،
      // ودليل المحادثة يُدمج تلقائياً عند الإرسال.
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_type == null || !(_formKey.currentState?.validate() ?? false)) {
      final message = _isReport
          ? AppStrings.of(context).text('يرجى استكمال الحقول المطلوبة.')
          : AppStrings.of(context)
              .text('يرجى إكمال نوع التذكرة وجميع الحقول المطلوبة.');
      Accessibility.announce(context, message);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }
    if (_isSending) {
      return;
    }
    final user = ref.read(authControllerProvider).user;
    if (user == null) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('انتهت جلسة تسجيل الدخول. سجّل الدخول ثم حاول مجدداً.'),
      );
      return;
    }

    final userEmail = user.email.trim();

    // **قبل أول `await`، لا بعده.** كانت هذه السطرين بعد رفع المقاطع، فيقع
    // استعمال `context` بعد فجوة غير متزامنة (`use_build_context_synchronously`)
    // — والشاشة قد تكون أُغلقت في تلك الأثناء. ونقلها للأعلى صحيح دائماً:
    // جدول الترجمة لا يتغيّر في منتصف العملية.
    final translateEmailError = AppStrings.of(context).errorText;
    final ticketId = const Uuid().v4();
    final prefill = widget.prefill;

    // ── الأدلة الصوتية تُرفع **قبل** حفظ التذكرة ──────────────────────────
    //
    // **والترتيب مقصود:** المعرّفات المرفوعة تُكتب مع التذكرة في الكتابة نفسها.
    // ولو حفظنا التذكرة أولاً ثم رفعنا لكانت بينهما فجوة: لو فشل الرفع أو انقطع
    // الاتصال لبقي بلاغ مكتوب بلا دليل، وهو أسوأ من بلاغ تأخّر — لأن المُبلِّغ
    // يظن أنه أرفق.
    //
    // **ولا نُفشل البلاغ إن فشل الرفع:** بعض الدليل خير من لا دليل. نرفع ما
    // أمكن، ونُعلن ما سقط بعد الحفظ. وإسقاط البلاغ كله بسبب مقطع تالف يمنع
    // المُبلِّغ من الإبلاغ أصلاً.
    var evidenceIds = const <String>[];
    var failedClips = 0;
    if (prefill != null) {
      final clips = reportEvidenceClips(
        items: prefill.attachedVoiceMessages,
        reporterId: user.id,
      );
      if (clips.isNotEmpty) {
        setState(() => _isSending = true);
        final uploaded = await ref
            .read(reportEvidenceClientProvider)
            .uploadAll(ticketId: ticketId, clips: clips);
        evidenceIds = uploaded.map((e) => e.evidenceId).toList(growable: false);
        failedClips = clips.length - uploaded.length;
      }
    }

    final userDescription = _descriptionController.text.trim();
    // **الدمج لا الجمع الساذج:** كان هنا `'$userDescription\n\n${prefill.description}'`،
    // فوصف بلاغ فيه عشرون رسالة يتجاوز الحدّ ويُرفض بعد رفع المقاطع. والآن
    // يُحفظ كلام المُبلِّغ كاملاً ويُقتطع سرد الدليل على حدود السطور، مع وسم
    // صريح بأنه مقتطع. انظر `mergeReportDescription`.
    final combinedDescription = prefill != null
        ? mergeReportDescription(
            userDescription: userDescription,
            evidenceText: prefill.description,
            maxLength: SupportTicket.descriptionMax,
          )
        : userDescription;

    final ticket =
        _savedTicket ??
        SupportTicket(
          id: ticketId,
          ownerId: user.id,
          type: _type!,
          subject: _subjectController.text.trim(),
          description: combinedDescription,
          email: userEmail,
          status: SupportTicketStatus.underReview,
          createdAt: DateTime.now().toUtc(),
          updatedAt: DateTime.now().toUtc(),
          evidenceIds: evidenceIds,
          reportedUserId: prefill?.reportedUserId,
        );
    setState(() => _isSending = true);
    if (_savedTicket == null) {
      try {
        await ref.read(supportTicketRepositoryProvider).create(ticket);
        _savedTicket = ticket;
      } catch (error) {
        await _discardUploadedEvidence(evidenceIds);
        if (!mounted) return;
        final message = switch (error) {
          StateError(:final message) => message,
          FirebaseException(:final code, :final message) =>
            'خطأ في حفظ التذكرة ($code): ${message ?? ''}',
          _ => 'تعذر حفظ التذكرة: $error',
        };
        Accessibility.announce(context, message);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
        setState(() => _isSending = false);
        return;
      }
    }

    String? emailWarning;
    try {
      await ref.read(supportTicketClientProvider).send(ticket);
    } on SupportTicketSubmissionException catch (error) {
      emailWarning = translateEmailError(error.message);
    } catch (_) {
      // نص تقني خام لا يصل إلى مستخدم قارئ الشاشة؛ التفصيل يبقى في سجلات الخادم.
      emailWarning = translateEmailError(
        'تعذر إرسال التذكرة إلى الدعم حالياً. حاول لاحقاً.',
      );
    }

    if (!mounted) return;
    // **الإعلان عن المقاطع التي سقطت قبل النجاح لا بعده:** لو أعلنّا النجاح
    // ثم أضفنا «لكن مقطعان لم يُرفعا» لسمع المستخدم رسالتين متضادتين. فالأدقّ
    // أن تُذكر الحصيلة كاملة في عبارة واحدة.
    if (failedClips > 0) {
      final partial = AppStrings.of(context).text(
        'تم حفظ تذكرتك، لكن {count} مقطعاً صوتياً تعذر إرفاقه. باقي الدليل مرفق.',
        {'count': '$failedClips'},
      );
      Accessibility.announce(context, partial);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(partial)));
    }
    if (emailWarning != null) {
      final savedButEmailFailed = AppStrings.of(context).text(
        'تم حفظ التذكرة، لكن تعذر إرسالها بالبريد. حاول لاحقًا.',
      );
      // **السبب المحدّد يُعرض ولا يُهمَل.** كان الكود يحسب `emailWarning`
      // (السبب القادم من الخادم) ثم يرميه ويعرض الجملة العامة وحدها، فصار كل
      // عطل — نطاق بريد غير موثّق، مفتاح منتهٍ، تجاوز حدّ الإرسال — يبدو
      // عطلاً واحداً غامضاً لا يقود إلى أي إجراء. الشكوى الأصلية وُلدت هنا:
      // «تم حفظ التذكرة بنجاح ولكن تعذر إرسالها إلى البريد الإلكتروني».
      final warning = emailWarning.isEmpty
          ? savedButEmailFailed
          : '$savedButEmailFailed $emailWarning';
      Accessibility.announce(context, warning);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(warning)));
      setState(() => _isSending = false);
      return;
    }
    Accessibility.announce(
      context,
      AppStrings.of(context).text('تم حفظ تذكرتك بنجاح.'),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.of(context).text('تم حفظ تذكرتك بنجاح.')),
      ),
    );
    if (mounted) {
      setState(() => _isSending = false);
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.support);
    }
  }

  /// يحذف المقاطع التي رُفعت ثم فشل حفظ التذكرة.
  ///
  /// **ولا يُبلَّغ المستخدم بفشل التنظيف:** هو ينتظر سبب فشل بلاغه، لا تقريراً
  /// عن مخزن لا يعرف بوجوده. والمقطع الذي بلا وثيقة يشير إليه لا يظهر في أي
  /// شاشة، ولا يُقرأ إلا بمعرّفه، والقراءة أصلاً للمشرف وحده.
  Future<void> _discardUploadedEvidence(List<String> evidenceIds) async {
    if (evidenceIds.isEmpty) return;
    final client = ref.read(reportEvidenceClientProvider);
    for (final id in evidenceIds) {
      try {
        await client.deleteEvidence(id);
      } catch (_) {
        // تنظيف أفضل الجهد: لا نُفشل رسالة الخطأ الأصلية من أجله.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(authControllerProvider).user?.email.trim() ?? '';
    final strings = AppStrings.of(context);

    return GamePlanetScaffold(
      title: _isReport
          ? strings.text('تقديم بلاغ')
          : strings.text('إنشاء تذكرة دعم'),
      showBackButton: true,
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Semantics(
              header: true,
              child: Text(
                _isReport
                    ? strings.text('تقديم بلاغ')
                    : strings.text('مرحباً بكم في دعم التذاكر'),
              ),
            ),
            const SizedBox(height: 18),
            if (_isReport) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primaryContainer
                      .withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.prefill?.reportedUserName != null
                            ? strings.text('إبلاغ عن {name}', {
                                'name': widget.prefill!.reportedUserName!,
                              })
                            : strings.text('مشاكل الحسابات'),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ] else ...[
              DropdownButtonFormField<SupportTicketType>(
                initialValue: _type,
                decoration: InputDecoration(
                  labelText: strings.text('نوع التذكرة'),
                ),
                items: SupportTicketType.values
                    .map(
                      (type) => DropdownMenuItem(
                        value: type,
                        child: Text(_ticketTypeLabel(context, type)),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _type = value),
                validator: (value) => value == null
                    ? strings.text('اختر نوع التذكرة.')
                    : null,
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _subjectController,
              maxLength:
                  _isReport ? SupportTicket.reportSubjectMax : SupportTicket.subjectMax,
              decoration: InputDecoration(
                labelText: _isReport
                    ? strings.text('عنوان البلاغ')
                    : strings.text('عنوان التذكرة'),
                helperText: _isReport
                    ? strings.text('بين {min} و{max} حرفاً.', {
                        'min': '${SupportTicket.reportSubjectMin}',
                        'max': '${SupportTicket.reportSubjectMax}',
                      })
                    : strings.text('بين {min} و{max} حرفاً.', {
                        'min': '${SupportTicket.subjectMin}',
                        'max': '${SupportTicket.subjectMax}',
                      }),
              ),
              validator: (value) {
                final length = value?.trim().runes.length ?? 0;
                final min =
                    _isReport ? SupportTicket.reportSubjectMin : SupportTicket.subjectMin;
                final max =
                    _isReport ? SupportTicket.reportSubjectMax : SupportTicket.subjectMax;
                return length < min || length > max
                    ? strings.text('العنوان يجب أن يكون بين {min} و{max} حرفاً.', {
                        'min': '$min',
                        'max': '$max',
                      })
                    : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              minLines: 4,
              maxLines: 8,
              maxLength: _isReport
                  ? SupportTicket.reportDescriptionMax
                  : SupportTicket.descriptionMax,
              decoration: InputDecoration(
                labelText: _isReport
                    ? strings.text('وصف البلاغ')
                    : strings.text('وصف تفصيلي للتذكرة'),
                helperText: _isReport
                    ? strings.text('بين {min} و{max} حرفاً.', {
                        'min': '${SupportTicket.reportDescriptionMin}',
                        'max': '${SupportTicket.reportDescriptionMax}',
                      })
                    : strings.text('بين {min} و{max} حرفاً.', {
                        'min': '${SupportTicket.descriptionMin}',
                        'max': '${SupportTicket.descriptionMax}',
                      }),
              ),
              validator: (value) {
                final length = value?.trim().runes.length ?? 0;
                final min = _isReport
                    ? SupportTicket.reportDescriptionMin
                    : SupportTicket.descriptionMin;
                final max = _isReport
                    ? SupportTicket.reportDescriptionMax
                    : SupportTicket.descriptionMax;
                return length < min || length > max
                    ? strings.text('الوصف يجب أن يكون بين {min} و{max} حرفاً.', {
                        'min': '$min',
                        'max': '$max',
                      })
                    : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: ValueKey(email),
              initialValue: email,
              readOnly: true,
              decoration: InputDecoration(
                labelText: strings.text('البريد الإلكتروني'),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _isSending ? null : _submit,
              icon: _isSending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_outlined),
              label: Text(
                _isSending
                    ? (_isReport
                        ? strings.text('جارٍ إرسال الإبلاغ...')
                        : strings.text('جار إرسال التذكرة'))
                    : (_isReport
                        ? strings.text('إبلاغ')
                        : strings.text('إرسال التذكرة')),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.support);
                }
              },
              child: Text(strings.text('إلغاء')),
            ),
          ],
        ),
      ),
    );
  }
}

String _ticketTypeLabel(BuildContext context, SupportTicketType type) =>
    switch (type) {
      SupportTicketType.suggestion => AppStrings.of(context).text('اقتراح'),
      SupportTicketType.appProblem => AppStrings.of(
        context,
      ).text('مشكلة في التطبيق'),
      SupportTicketType.accountProblem => AppStrings.of(
        context,
      ).text('مشاكل الحسابات'),
    };
