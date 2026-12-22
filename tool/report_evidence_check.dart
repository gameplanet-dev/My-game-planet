// سكربت تحقّق يُشغَّل من سطر الأوامر: الطبع على stdout هو مُخرَجه المقصود،
// فقاعدة `avoid_print` موجَّهة لشيفرة الإنتاج لا لأداة مخرجاتها هي الطبع.
// ignore_for_file: avoid_print
/// مرآة فحص منطق دليل البلاغ.
///
/// **تستورد الملف الحقيقي** ولا تنسخ منطقاً: النسخة المكرّرة تنحرف عن الأصل
/// بصمت فتمر الفحوص ويفشل التطبيق. والنمط نفسه في `personal_mute_check.dart`
/// و`voice_retention_check.dart`.
/// **ولماذا كانت هذه المرآة تفشل في ١٣ فحصاً — العطل المقيس:**
///
/// كل فيكسترات «المسار السليم» هنا كانت تُبنى بـ`_text()` و`_voice()` وهما
/// `mine: false` افتراضاً، أي **رسائل من طرف واحد**. ثم أُضيفت قاعدة
/// `bothPartiesRequired` إلى المنطق («يجب أن يشمل الدليل رسائل من الطرفين»)،
/// فصار الرفض يقع **قبل** ما يقيسه الفحص أصلاً — فسقطت ١٣ حالة كلها **لسبب
/// واحد لا علاقة له بأسمائها**. وكانت `tool/dart_checks_baseline.txt` تصف
/// السبب بأنه «استثناء وقت التشغيل… يحتاج تشخيصاً»، **فقرأها القارئ كخلل أداة
/// لا كعقد انحرف**، وجلست ١٣ حالة معطّلة.
///
/// **ولم يكن عطلاً في التطبيق:** القاعدة مقصودة ومحروسة في اختبار Flutter ناجح
/// (`test/support_and_room_join_regression_test.dart` ← «رسائل من الطرفين شرط
/// لا بد منه»)، ولها رسالة عربية في الشاشة («يرجى تحقيق شروط الإبلاغ: رسائل من
/// الطرفين.»). **فالصحيح إصلاح هذه المرآة لا إصلاح المنطق.**
///
/// **ودرس عام:** مرآة تتأخّر عن عقد تتأخّر بصمت، وتُتَّهم بالكسر بدل أن تُتَّهم
/// بالتقادم. وحين يسقط فحص، اسأل: هل انحرف المنطق، أم أن الفحص لم يُحدَّث؟
library;

import 'package:gameplanet/src/core/support/report_evidence_logic.dart';

int _passed = 0;
int _failed = 0;

void _check(String label, bool condition) {
  if (condition) {
    _passed++;
    print('  [OK  ] $label');
  } else {
    _failed++;
    print('  [FAIL] $label');
  }
}

void _section(String title) {
  print('');
  print('── $title ──');
}

ReportEvidenceItem _text({
  String id = 'm1',
  bool mine = false,
  String body = 'نصّ الرسالة',
  String at = '2026-09-15T10:00:00Z',
}) => ReportEvidenceItem(
  messageId: id,
  authorId: mine ? 'me' : 'peer',
  authoredByMe: mine,
  text: body,
  sentAtIso: at,
);

ReportEvidenceItem _voice({
  String id = 'v1',
  bool mine = false,
  String url = 'https://example.com/voice/abc.m4a',
  int durationMs = 4200,
}) => ReportEvidenceItem(
  messageId: id,
  authorId: mine ? 'me' : 'peer',
  authoredByMe: mine,
  text: '',
  sentAtIso: '2026-09-15T10:05:00Z',
  audioUrl: url,
  durationMs: durationMs,
);

/// **دليل صالح: رسالة من المُبلِّغ ورسالة من المُبلَّغ عنه.**
///
/// وُجد هذا المُساعد لأن الفيكسترات القديمة كانت طرفاً واحداً، فصارت كل حالة
/// «سليمة» تُرفض بـ`bothPartiesRequired` قبل أن تُقاس. وكل فحص يقيس **طولاً**
/// أو **عدداً** أو **سبباً** يجب أن يبدأ من دليل مقبول، وإلا قاس الرفض الخطأ.
List<ReportEvidenceItem> _pair({
  String reporterId = 'm-me',
  String reportedId = 'm-peer',
  String reporterBody = 'كلامي أنا',
  String reportedBody = 'كلامه هو',
}) => [
  _text(id: reporterId, mine: true, body: reporterBody),
  _text(id: reportedId, mine: false, body: reportedBody),
];

void main() {
  // ─────────────────────────────────────────────────────────────────────
  _section('١. المسار السليم');

  final ok = resolveReportEvidence(_pair());
  _check('رسالتان من الطرفين ⇒ يُقبل', ok.allowed);
  _check('القائمة تعود كما أُدخلت', ok.items.length == 2);
  _check('لا سبب رفض عند القبول', ok.rejection == null);
  _check('الطول محسوب أكبر من صفر', ok.totalChars > 0);

  final withVoice = resolveReportEvidence([
    _text(id: 'm-me', mine: true, body: 'كلامي'),
    _voice(id: 'v1', mine: false),
  ]);
  _check('كتابية مع صوتية من الطرفين ⇒ يُقبل', withVoice.allowed);

  // ── شرط الطرفين — القاعدة التي لم تكن في هذه المرآة ────────────────────
  // **وكان هنا فحص يقول «رسالة واحدة تكفي (لا حدّ أدنى)» وهو كاذب بعد إضافة
  // الشرط: الحدّ الأدنى رسالتان، واحدة من كل طرف. فسقوطه كان صحيحاً، وتصحيحه
  // واجب لا تجميل.**
  final reporterOnly = resolveReportEvidence([_text(id: 'only-me', mine: true)]);
  _check('طرف واحد (المُبلِّغ وحده) ⇒ يُرفض', !reporterOnly.allowed);
  _check('المُبلِّغ وحده ⇒ السبب bothPartiesRequired',
      reporterOnly.rejection == ReportEvidenceRejection.bothPartiesRequired);

  final reportedOnly = resolveReportEvidence([_text(id: 'only-peer')]);
  _check('طرف واحد (المُبلَّغ عنه وحده) ⇒ يُرفض', !reportedOnly.allowed);
  _check('المُبلَّغ عنه وحده ⇒ السبب bothPartiesRequired',
      reportedOnly.rejection == ReportEvidenceRejection.bothPartiesRequired);

  final solo = resolveReportEvidence([_text(id: 'solo', mine: true)]);
  _check('الحدّ الأدنى رسالتان لا واحدة (واحدة من كل طرف)',
      solo.rejection == ReportEvidenceRejection.bothPartiesRequired);

  // ─────────────────────────────────────────────────────────────────────
  _section('٢. لا بلاغ بلا دليل (أخطر عطل صامت)');

  final empty = resolveReportEvidence([]);
  _check('قائمة فارغة ⇒ يُرفض', !empty.allowed);
  _check('قائمة فارغة ⇒ السبب empty',
      empty.rejection == ReportEvidenceRejection.empty);
  _check('قائمة فارغة ⇒ لا عناصر تُحفظ', empty.items.isEmpty);

  // ─────────────────────────────────────────────────────────────────────
  _section('٣. حدّ العدد — ورسالة الرفض تدلّ على الفعل الصحيح');

  // **والرسالة الأولى من المُبلِّغ:** بلاها كان الرفض يقع على شرط الطرفين قبل
  // أن يُقاس حدّ العدد، فيمرّ «أكثر من الحدّ ⇒ يُرفض» للسبب الخطأ ويسقط
  // «بالضبط الحدّ الأقصى ⇒ يُقبل» بلا سبب حقيقي.
  final exactly = resolveReportEvidence(
    List.generate(
      reportEvidenceMaxMessages,
      (i) => _text(id: 'm$i', mine: i == 0),
    ),
  );
  _check('بالضبط الحدّ الأقصى ⇒ يُقبل', exactly.allowed);

  final over = resolveReportEvidence(
    List.generate(
      reportEvidenceMaxMessages + 1,
      (i) => _text(id: 'm$i', mine: i == 0),
    ),
  );
  _check('أكثر من الحدّ ⇒ يُرفض', !over.allowed);
  _check('أكثر من الحدّ ⇒ السبب tooMany',
      over.rejection == ReportEvidenceRejection.tooMany);

  // الفراغ يُفحص قبل العدد: لو عُكس الترتيب لقال لمن لم يختر شيئاً
  // «أكثر من الحدّ» وهو لم يختر شيئاً أصلاً.
  _check('الفراغ يسبق العدد في الفحص (لا لبس في السبب)',
      resolveReportEvidence([]).rejection == ReportEvidenceRejection.empty);

  // ─────────────────────────────────────────────────────────────────────
  _section('٤. حدّ الطول — النص والصوت يستهلكان معاً');

  final longText = resolveReportEvidence(
    _pair(reportedBody: 'ا' * (reportEvidenceMaxChars + 10)),
  );
  _check('نصّ أطول من الحدّ ⇒ يُرفض', !longText.allowed);
  _check('نصّ أطول من الحدّ ⇒ السبب tooLong',
      longText.rejection == ReportEvidenceRejection.tooLong);
  _check('سبب الطول يحمل المجموع ليُعلَن للمستخدم', longText.totalChars > 0);

  // الرسالة الصوتية بلا نصّ، فلو أُسقطت من حساب الطول لمرّت مئات المقاطع
  // بلا أن يظهر تجاوز — والحدّ يصير بلا معنى.
  //
  // **والمقطع الأول من المُبلِّغ:** بلاها كان الرفض يقع على شرط الطرفين،
  // فيمرّ `!manyVoices.allowed` **للسبب الخطأ** — فحص أجوف: أخضر لأن الشرط
  // الآخر رفض، لا لأن حساب الطول يعمل. ولذلك يُؤكَّد **السبب** لا النفي وحده.
  final manyVoices = resolveReportEvidence([
    _voice(id: 'v-me', mine: true),
    ...List.generate(
      reportEvidenceMaxMessages - 1,
      (i) => _voice(id: 'v$i', url: 'https://example.com/voice/${'x' * 400}.m4a'),
    ),
  ]);
  _check('الصوتيات تُحسب في الطول لا تُسقط منه', !manyVoices.allowed);
  _check('ورفضها لطولها لا لسبب آخر (كان يمرّ بالسبب الخطأ)',
      manyVoices.rejection == ReportEvidenceRejection.tooLong);

  _check('نصّ قصير مع صوت قصير من الطرفين ⇒ يُقبل',
      resolveReportEvidence([
        _text(id: 's-me', mine: true, body: 'قصير'),
        _voice(id: 's-v', mine: false),
      ]).allowed);

  // ─────────────────────────────────────────────────────────────────────
  _section('٥. الجهة في نصّ الدليل — تحمي الطرفين');

  final mixed = resolveReportEvidence([
    _text(id: 'a', mine: false, body: 'رسالة منه'),
    _text(id: 'b', mine: true, body: 'ردّي عليه'),
  ]);
  _check('دليل مختلط الجهتين ⇒ يُقبل', mixed.allowed);

  final body = buildReportEvidenceText(mixed.items);
  // **والوسم بالاسم الصريح لا بالضمير.** القارئ الوحيد لهذا النصّ هو المُشرف،
  // و«منك» و«منه» مكتوبتان من منظور المُبلِّغ — فيقرأ المُشرف «منك» على أنها
  // تعني نفسه و«منه» على أنها تعني المُبلِّغ، فينقلب المعنى. والفحص هنا يحرس
  // الصيغة الجديدة صراحةً حتى لا يعود الضمير في تعديل لاحق بلا انتباه.
  _check('النصّ يذكر الطرف بالاسم الصريح «[المُبلَّغ عنه]»',
      body.contains('[المُبلَّغ عنه]'));
  _check('النصّ يذكر الطرف بالاسم الصريح «[المُبلِّغ]»',
      body.contains('[المُبلِّغ]'));
  _check('لا ضمير ملتبس في وسم الجهة',
      !body.contains('[منك]') && !body.contains('[منه]'));
  _check('النصّ يبدأ بترويسة الدليل', body.startsWith('— دليل البلاغ —'));
  _check('النصّ يحفظ نصّ رسالة الطرف الآخر', body.contains('رسالة منه'));
  _check('النصّ يحفظ نصّ رسالتي أيضاً (لا انتقاء لصالح أحد)',
      body.contains('ردّي عليه'));

  // ─────────────────────────────────────────────────────────────────────
  _section('٦. وصف الرسالة الصوتية في النصّ');

  final voiceOnly = buildReportEvidenceText([_voice(durationMs: 5000)]);
  _check('الصوتية تُوسم بأنها صوتية', voiceOnly.contains('رسالة صوتية'));
  _check('مدّتها تُذكر بالثواني لا بالمللي', voiceOnly.contains('5 ثانية'));
  _check('تُشار إلى المرفق ليعرف المشرف أنه يشغّله',
      voiceOnly.contains('المرفق'));

  // **ولا فاصل بعد الرسالة الأخيرة:** الفاصل وظيفته الفصل، فلا معنى له في
  // النهاية. ولو نتج لظهر سطران فارغان في شاشة المشرف في موضع لا معنى له.
  _check('لا سطر فارغ زائد في نهاية النصّ',
      !voiceOnly.endsWith('\n') && !voiceOnly.contains('\n\n'));

  final two = buildReportEvidenceText([_text(body: 'أولى'), _text(body: 'ثانية')]);
  _check('الفاصل يُفصل بين رسالتين فعلاً', two.contains('\n\n'));
  _check('ولا يتكرر الفاصل ثلاثاً', !two.contains('\n\n\n'));
  _check('النصّ ينتهي بمحتوى لا بفراغ', !two.endsWith('\n'));

  // ─────────────────────────────────────────────────────────────────────
  _section('٧. لا نصّ فارغ يتسرّب — الدليل بلا محتوى كذبة');

  // **وثلاث رسائل لا واحدة، ولماذا:** بالرسالة الواحدة كان الرفض يقع على شرط
  // الطرفين فتُبنى القائمة فارغة، فيمرّ الفحص بلا أن يقيس شيئاً. والفراغ في
  // الوسط يكشف السطر الفارغ الوهمي (لو كُتب سطر المحتوى بلا شرط لصار `\n\n\n`)،
  // والفراغ في النهاية يحرس أن يبقى سطر الوصف آخر سطر.
  final blankPeer = ReportEvidenceItem(
    messageId: 'x',
    authorId: 'peer',
    authoredByMe: false,
    text: '   ',
    sentAtIso: '2026-09-15T10:00:00Z',
  );
  final blankText = resolveReportEvidence([
    blankPeer,
    _text(id: 'y', mine: true, body: 'ردّي عليه'),
    ReportEvidenceItem(
      messageId: 'z',
      authorId: 'peer',
      authoredByMe: false,
      text: '  ',
      sentAtIso: '2026-09-15T10:00:00Z',
    ),
  ]);
  final blankBody = buildReportEvidenceText(blankText.items);
  _check('الدليل مقبول فعلاً (لم يُرفض بسبب آخر)', blankText.allowed);
  _check('رسالة فراغها فقط لا تُنتج سطر محتوى وهمياً',
      !blankBody.contains('\n\n\n'));
  // **سطر الوصف يبقى، وهذا مقصود:** المشرف يقرأ «المُبلَّغ عنه · رسالة كتابية ·
  // وقتها» فيعرف أن ثمة رسالة من الطرف الآخر في تلك اللحظة، حتى مع نصّ فراغه
  // فقط. ولو حذفنا السطر كلّه لبدا البلاغ وكأن المُبلِّغ لم يُرفق شيئاً.
  _check('سطر الوصف يبقى ليُعرف المُرسل ووقته',
      blankBody.contains('[المُبلَّغ عنه]') && blankBody.contains('2026-09-15'));
  _check('ولا نصّ محتوى يُدَّعى بعد سطر الوصف',
      blankBody.trimRight().endsWith('2026-09-15T10:00:00Z]'));
  _check('والفاصل مرّة واحدة بين كل رسالتين لا أكثر',
      '\n\n'.allMatches(blankBody).length == 2);

  // ── ٨. معرّف الدليل — ثباته هو ما يبقي المرفق موجوداً ──────────────────
  _section('٨. معرّف الدليل ثابت ويصلح للمسار');

  final idOne = reportEvidenceId(reporterId: 'user_abc', messageId: 'msg_1');
  final idTwo = reportEvidenceId(reporterId: 'user_abc', messageId: 'msg_1');
  _check('المعرّف نفسه لنفس المدخلين', idOne == idTwo);

  // **الفحص الأهم في هذا القسم:** لا يظهر في المعرّف أي حرف يكسر المسار.
  _check('لا نقطة ولا شرطة مائلة ولا فراغ في المعرّف',
      !idOne.contains('.') && !idOne.contains('/') && !idOne.contains(' '));
  _check('المعرّف مطابق لصيغة المسار المقبولة على الخادم',
      RegExp(r'^[A-Za-z0-9_-]{8,120}$').hasMatch(idOne));

  // بلاغان لنفس الرسالة من شخصين مختلفين لا يتشاركان مقطعاً، وإلا حذف بلاغ
  // دليل البلاغ الآخر.
  final idOther = reportEvidenceId(reporterId: 'user_xyz', messageId: 'msg_1');
  _check('بلاغان لنفس الرسالة من شخصين يفترقان', idOne != idOther);

  // معرّف Firebase قد يحمل نقطة (`user.name`) فتُكسر امتداد الملف.
  final idDotted = reportEvidenceId(
    reporterId: 'weird.user+tag@mail',
    messageId: 'msg_2',
  );
  _check('النقطة وعلامة الجمع تُستبدلان في المعرّف',
      !idDotted.contains('.') && !idDotted.contains('+') && !idDotted.contains('@'));
  _check('المعرّف المنقّى يبقى مطابقاً لصيغة المسار',
      RegExp(r'^[A-Za-z0-9_-]{8,120}$').hasMatch(idDotted));

  // معرّف فارغ لا يُنتج معرّفاً فارغاً (وإلا صار مفتاحاً مشتركاً بين الكل).
  final idBlank = reportEvidenceId(reporterId: '  ', messageId: '  ');
  _check('المدخل الفراغي لا ينتج مفتاحاً فارغاً', idBlank.length >= 8);

  // ── ٩. المقاطع الصوتية وحدها تُنسخ ─────────────────────────────────────
  _section('٩. الصوت يُنسخ والكتابة لا');

  final mixedForClips = resolveReportEvidence([
    _text(id: 't1', mine: true, body: 'قال لي كذا'),
    _voice(id: 'v1', mine: false),
    _voice(id: 'v2', mine: true),
  ]);
  final clips = reportEvidenceClips(
    items: mixedForClips.items,
    reporterId: 'user_abc',
  );
  _check('المقاطع اثنان للصوتيتين فقط', clips.length == 2);
  _check('لا مقطع للرسالة الكتابية', clips.every((c) => c.messageId != 't1'));
  _check('معرّف كل مقطع محسوب من الرسالة والمبلِّغ',
      clips.every((c) => c.evidenceId.startsWith('ev_user_abc_')));
  _check('رابط المصدر محفوظ كبديل للتنزيل',
      clips.every((c) => c.sourceUrl != null && c.sourceUrl!.isNotEmpty));
  _check('الجهة تُنقل إلى المقطع', clips.any((c) => c.authoredByMe));

  // **والتأكيد على أن القرار مقبول:** بلا `isNotEmpty` كان الفحص يمرّ لأن
  // القائمة فارغة بسبب رفض شرط الطرفين، لا لأن الكتابة لا تُنتج مقاطع — فحص
  // أجوف آخر من العطل نفسه.
  final textOnly = resolveReportEvidence(_pair());
  _check('دليل كتابي خالص لا ينتج طلبات رفع',
      textOnly.items.isNotEmpty &&
          reportEvidenceClips(items: textOnly.items, reporterId: 'u').isEmpty);

  // ── ١٠. سقف الطول يشترك مع سقف حقل التذكرة ────────────────────────────
  //
  // **الفحص الأهم في الملف كله:** نصّ الدليل يُوضع في **وصف التذكرة** نفسه،
  // والوصف محدود بـ١٥٠٠ حرف في النموذج والقاعدة والخادم. فلو تجاوز سقفُ الدليل
  // سقفَ الوصف لصار بلاغ كامل يُبنى ثم يُرفض عند الزرّ بخطأ طول لا يفهمه
  // المُبلِّغ — فهو لم يكتب شيئاً طويلاً، الدليل هو الطويل.
  _section('١٠. سقف الدليل لا يتجاوز سقف حقل التذكرة');

  // الحدّ الأدنى المسموح للمُبلِّغ أن يكتبه بعد الدليل: لا يملأ الدليل الحقل
  // كله، وإلا لتعذّر عليه أن يضيف جملة واحدة تشرح ما جرى.
  const ticketDescriptionMax = 1500;
  const reservedForReporter = 200;
  _check('سقف الدليل يترك متسعاً لكلام المُبلِّغ',
      reportEvidenceMaxChars <= ticketDescriptionMax - reservedForReporter);

  // ولا يتجاوز السقفَ نفسه في أي حال.
  _check('سقف الدليل داخل سقف الوصف',
      reportEvidenceMaxChars < ticketDescriptionMax);

  // **والحمل الثابت يُقاس من المنطق لا يُكتب هنا.** الطول لا يُحسب من نصّ
  // الرسالة وحده بل مع `sentAtIso` و`authorId` وثوابت، وكان الرقم ٦٤ مكتوباً
  // هنا — ورقم مكتوب يصير بائتاً بصمت لو تغيّر طول أيّ حقل، فيقيس الفحص شيئاً
  // آخر بلا أن يسقط. فنقيسه من المنطق نفسه، فيبقى الحدّ صحيحاً بعده.
  //
  // **وشكل الدليل يُعرَّف مرّة واحدة هنا، وهذا ليس تجميلاً:** أوّل محاولة قاست
  // الحمل على دليل بنصّ فارغ من الطرفين، ثم قاست الحدّ على دليل فيه نصّ
  // افتراضي للمُبلِّغ — **فاختلف الشكل بسبعة حروف**، وصار «عند السقف تماماً»
  // سبعةً فوقه، فسقط. فحين يُقاس حملٌ ثم يُبنى عليه، **يجب أن يُبنى من الشكل
  // نفسه لا من شكل يشبهه.**
  List<ReportEvidenceItem> ceilingCase(String reportedBody) =>
      _pair(reporterBody: '', reportedBody: reportedBody);

  final overhead = resolveReportEvidence(ceilingCase('')).totalChars;

  // ودليل عند السقف تماماً يمرّ، وواحد فوقه بحرف واحد يُرفض.
  final atLimit = ceilingCase('ط' * (reportEvidenceMaxChars - overhead));
  _check('دليل عند السقف تماماً يُقبل',
      resolveReportEvidence(atLimit).allowed);

  final overLimit = ceilingCase('ط' * (reportEvidenceMaxChars - overhead + 1));
  _check('دليل فوق السقف يُرفض',
      resolveReportEvidence(overLimit).rejection ==
          ReportEvidenceRejection.tooLong);

  // ── ١١. السياق المحيط — يُوسَّع ولا يُلغي اختيار المُبلِّغ ──────────────
  _section('١١. السياق المحيط موسوم ولا يُنسب للمُبلِّغ');

  // محادثة من ٧ رسائل مرتّبة زمنياً؛ نختار الرسالة الوسطى (الفهرس ٣).
  final conversation = <ReportEvidenceItem>[
    for (var i = 0; i < 7; i++)
      _text(id: 'c$i', mine: i.isEven, body: 'رسالة $i'),
  ];
  final expanded = expandWithContext(
    conversation: conversation,
    selectedIds: {'c3'},
  );

  // نصف قطر ٢ ⇒ c1..c5 = ٥ رسائل.
  _check('التوسيع يشمل نصف القطر حول المختارة', expanded.length == 5);
  _check('أولى الرسائل هي c1', expanded.first.messageId == 'c1');
  _check('آخرها c5', expanded.last.messageId == 'c5');

  // **الفحص الأهم:** المختارة وحدها بلا وسم سياق، والباقي موسوم.
  final selectedInExpanded =
      expanded.where((e) => e.messageId == 'c3').toList();
  _check('المختارة واحدة في الموسَّع', selectedInExpanded.length == 1);
  _check('المختارة بلا وسم سياق', selectedInExpanded.first.isContext == false);
  _check('الباقي كله موسوم سياقاً',
      expanded.where((e) => e.messageId != 'c3').every((e) => e.isContext));

  // الترتيب الزمني محفوظ: لا تُقدَّم المختارة على ما قبلها.
  final ids = expanded.map((e) => e.messageId).toList();
  _check('الترتيب الزمني محفوظ', ids.join(',') == 'c1,c2,c3,c4,c5');

  // عند حدود المحادثة لا يتجاوز المدى: مختارة الأولى ⇒ c0..c2.
  final atStart = expandWithContext(
    conversation: conversation,
    selectedIds: {'c0'},
  );
  _check('عند بداية المحادثة لا يُتجاوز المدى', atStart.length == 3);
  _check('البداية تبدأ من c0', atStart.first.messageId == 'c0');

  final atEnd = expandWithContext(
    conversation: conversation,
    selectedIds: {'c6'},
  );
  _check('عند نهاية المحادثة لا يُتجاوز المدى', atEnd.length == 3);
  _check('النهاية تنتهي عند c6', atEnd.last.messageId == 'c6');

  // اختياران متباعدان: c0 يغطي 0..2 وc6 يغطي 4..6، فتبقى **فجوة عند c3**.
  // **والفجوة صحيحة لا عطل:** لا نملؤها برسالة لم يخترها أحد، فنحن نضيف سياقاً
  // للمختار لا محادثة كاملة. ونتحقق من الفجوة نفسها لا من امتلاء المدى.
  final twoFar = expandWithContext(
    conversation: conversation,
    selectedIds: {'c0', 'c6'},
  );
  _check('المتباعدان يُنتجان مجموعتين لا مدىً ممتلئاً', twoFar.length == 6);
  _check('الفجوة عند c3 محفوظة (لم يخترها أحد)',
      twoFar.every((e) => e.messageId != 'c3'));
  _check('لا تكرار في المدى', twoFar.map((e) => e.messageId).toSet().length == 6);

  // بلا اختيار لا توسيع (لا نبني دليلاً من فراغ).
  _check('بلا اختيار لا يوجد توسيع',
      expandWithContext(conversation: conversation, selectedIds: {}).isEmpty);

  // **والوسم يظهر في النصّ:** بلا ظهوره لا يفرّق المشرف المختار من السياق.
  final contextText = buildReportEvidenceText(expanded);
  _check('وسم [سياق] يظهر في نصّ الدليل', contextText.contains('[سياق]'));
  // وعدد الوسوم = ٤ (كل ما ليس مختاراً).
  _check('أربعة أسطر موسومة سياقاً ولا وسم على المختارة',
      contextText.split('[سياق]').length - 1 == 4);

  // ── ١٢. مقاطع السياق لا تُرفع ──────────────────────────────────────────
  _section('١٢. الصوت السياقي لا يُرفع إلى المخزن');

  final voiceConversation = <ReportEvidenceItem>[
    _voice(id: 'v0', mine: false),
    _voice(id: 'v1', mine: true),
    _voice(id: 'v2', mine: false),
    _voice(id: 'v3', mine: false),
  ];
  final voiceExpanded = expandWithContext(
    conversation: voiceConversation,
    selectedIds: {'v1'},
  );
  // v1 في الفهرس ١ ونصف القطر ٢ ⇒ كل المحادثة (0..3) تدخل.
  _check('الموسَّع يحمل المحادثة كلها (نصف القطر يغطيها)', voiceExpanded.length == 4);

  final voiceClips = reportEvidenceClips(
    items: voiceExpanded,
    reporterId: 'reporter1',
  );
  // المختارة v1 وحدها تُرفع، لا v0 ولا v2 اللتان أُضيفتا سياقاً.
  _check('يُرفع المقطع المختار وحده', voiceClips.length == 1);
  _check('المرفوع هو v1', voiceClips.first.messageId == 'v1');
  _check('لا يُرفع مقطع سياقي',
      voiceClips.every((c) => c.messageId != 'v0' && c.messageId != 'v2'));

  print('');
  print('=' * 66);
  if (_failed == 0) {
    print('  النتيجة: $_passed نجحاً · 0 فشلاً');
  } else {
    print('  النتيجة: $_passed نجحاً · $_failed فشلاً');
  }
  print('=' * 66);

  if (_failed > 0) {
    throw StateError('REPORT_EVIDENCE_TESTS_FAILED');
  }
}
