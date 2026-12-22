// إبطال حارس التشويه: حالات **يجب** رصدها، وحالات سليمة **يجب** ألا تُرصد.
//
// **القاعدة:** الحارس بلا إبطال دعوى. وكل حالة هنا مأخوذة من **عطل مقيس**
// (الشجرة المشوَّهة) أو من **ضابط إيجابي** أثبت أنه لا يُرصد.
//
// **وأهمّ ضابطين هنا هما الحالتان اللتان كذّبتَا الحارس فعلاً:**
// `ة،` و`ع،` — نصّ عربي سليم، بايتاه عبر CP1256 تسلسل UTF-8 صالح لمحرف
// عربي. فبلا هذين الضابطين يعود الحارس يصيح في شجرة سليمة (١٤٥ مرة) فيُعطَّل.
//
// **و`expectRecovered` هو السطر كاملاً بعد الاسترجاع** — لا المقطع وحده —
// لأن الحارس يُطبَّق على السطر، والتحقّق من السطر يمسك ما يفوت المقطع.
//
// **وهذا الملف بيانات لا منطق:** لا يستورد الحارس، لأن الحالات تُفحَص في
// `test/encoding_corruption_guard_test.dart` — فالفصل يمنع أن يُصلَّب
// الإبطال على تنفيذ الحارس فيصير تصديقاً له لا اختباراً عليه.

class FalsificationCase {
  const FalsificationCase({
    required this.description,
    required this.source,
    required this.shouldFlag,
    this.expectRecovered,
  });

  final String description;
  final String source;

  /// `true` = عطل يجب رصده · `false` = نصّ سليم يجب ألا يُرصد.
  final bool shouldFlag;

  /// السطر كاملاً كما يجب أن يعود بعد الاسترجاع (للأعطال فقط).
  final String? expectRecovered;
}

List<FalsificationCase> cp1256FalsificationCases() => const <FalsificationCase>[
  // ---------- أعطال يجب رصدها ----------
  FalsificationCase(
    description: 'عنوان صيانة مشوَّه (العطل الأصلي في مركز الإدارة)',
    source: "title: 'طھظ†ط¨ظٹظ‡ طµظٹط§ظ†ط© â€” GamePlanet',",
    shouldFlag: true,
    expectRecovered: "title: 'تنبيه صيانة — GamePlanet',",
  ),
  FalsificationCase(
    description: 'عبارة كاملة مشوَّهة',
    source: "s.text('طھظ… ط¥ط±ط³ط§ظ„ طھظ†ط¨ظٹظ‡ ط§ظ„طµظٹط§ظ†ط© ظ„ط¬ظ…ظٹط¹ ط§ظ„ظ„ط§ط¹ط¨ظٹظ† ط¨ظ†ط¬ط§ط­'),",
    shouldFlag: true,
    expectRecovered: "s.text('تم إرسال تنبيه الصيانة لجميع اللاعبين بنجاح'),",
  ),
  FalsificationCase(
    description: 'كلمة واحدة مشوَّهة',
    source: "s.text('ط§ظ„ط®ط±ظˆط¬')",
    shouldFlag: true,
    expectRecovered: "s.text('الخروج')",
  ),
  FalsificationCase(
    description: 'تعليق مشوَّه',
    source: '// ط¨ط¯ظ„ ظ…طµط¯ط±ظٹظ† ظ…ظ†ظپطµظ„ظٹظ†',
    shouldFlag: true,
    expectRecovered: '// بدل مصدرين منفصلين',
  ),
  FalsificationCase(
    description: 'ترقيم مشوَّه وحده (â€¢ = •) بلا حروف عربية',
    source: "'@handle â€¢ email',",
    shouldFlag: true,
    expectRecovered: "'@handle • email',",
  ),
  FalsificationCase(
    description: 'شرطة طويلة مشوَّهة وحده (â€” = —)',
    source: '/// نصّ â€” نصّ',
    shouldFlag: true,
    expectRecovered: '/// نصّ — نصّ',
  ),
  FalsificationCase(
    description: 'مقطع قصير مشوَّه — الطول لا يفصل، والمحرف الدخيل يفصل',
    source: "s.text('طŒ')",
    shouldFlag: true,
    expectRecovered: "s.text('،')",
  ),

  // ---------- ضوابط سليمة يجب ألا تُرصد ----------
  FalsificationCase(
    description: 'ضابط: نصّ عربي سليم — العنوان المُصلَح نفسه',
    source: "title: Text(s.text('مركز الصيانة والتحديثات')),",
    shouldFlag: false,
  ),
  FalsificationCase(
    description: 'ضابط: نصّ عربي سليم فيه شرطة وترقيم سليم',
    source: "title: 'تنبيه صيانة — GamePlanet',",
    shouldFlag: false,
  ),
  FalsificationCase(
    description: 'ضابط: الحالة التي كذّبت الحارس — «ة،» عربية سليمة تُفكّ إلى ɡ',
    source: '  /// الحالة، ثم التالي',
    shouldFlag: false,
  ),
  FalsificationCase(
    description: 'ضابط: «ع،» عربية سليمة تُفكّ إلى «ڡ» العربي — أخطر إنذار كاذب',
    source: '  /// العين، ع، ثم',
    shouldFlag: false,
  ),
  FalsificationCase(
    description: 'ضابط: نصّ عربي فيه أرقام وعلامات اتجاه مخفية',
    source: '  /// الصفر يبقى صفراً و\u200E1\u200E تبقى \u200E1\u200E.',
    shouldFlag: false,
  ),
  FalsificationCase(
    description: 'ضابط: نصّ عربي مختلط بكلمة لاتينية',
    source: "s.text('مركز Users Center')",
    shouldFlag: false,
  ),
  FalsificationCase(
    description: 'ضابط: نصّ لاتيني خالص',
    source: "const name = 'Users Center';",
    shouldFlag: false,
  ),
  FalsificationCase(
    description: 'ضابط: سلسلة فارغة',
    source: "const empty = '';",
    shouldFlag: false,
  ),
  FalsificationCase(
    description: 'ضابط: تعبير Dart عادي بلا نصوص',
    source: 'final total = items.length + 1;',
    shouldFlag: false,
  ),
];
