// سكربت تحقّق يُشغَّل من سطر الأوامر: الطبع على stdout هو مُخرَجه المقصود،
// فقاعدة `avoid_print` موجَّهة لشيفرة الإنتاج لا لأداة مخرجاتها هي الطبع.
// ignore_for_file: avoid_print
// حارس **ورقة «بدء المباراة» في كرة الهدف** — الاختيار، والعدّ، والحفظ.
//
// ── لماذا وُجد؟ ───────────────────────────────────────────────────────────
// لا حارس واحد في المشروع كان يقيس هذه الورقة. فمرّت فيها أربعة عيوب صامتة،
// وأخطرها أن **ميزة معلَنة كانت ميتة بالكامل**:
//
//   ١. **«نمط المباراة» ميت.** `selectedMode` كان يُعرَّف `normal` (سطر واحد)
//      ويُقرأ في موضعين، و**لا يُسند إليه شيء أبداً**. فصار `freeGoals` غير
//      قابل للوصول: تُجمع الدقائق ثم تُرمى، ويختم الخادم مباراة عادية.
//      والعنوان الفرعي يقرأ `selectedMode == normal` فيصدق دائماً — فلم يكن
//      العطل يشكو من نفسه، ولا يراه أحد. وهذا نظير «نجاح كاذب» بعينه:
//      الواجهة كاملة، والتحقّق كامل، والنتيجة لا شيء.
//   ٢. **عدّاد الحماية يعدّ البوتات.** الواجهة تعدّ كل الأعضاء، والخادم يشترط
//      `players.length === 4` أي **بشراً**. فلاعبان + بوتان يمرّان الحماية ثم
//      يهمل الخادم وضع الفرق ⇒ مباراة عادية **بلا أي رسالة**.
//   ٣. **وضع الفرق بلا زميل مختار.** الحماية كانت تفحص العدد وحده، فيبدأ
//      اللاعب ٢ ضد ٢ بلا رفيق ⇒ الخادم لا يفعّله ⇒ مباراة عادية بصمت.
//   ٤. **`orElse: () => room.members.first`.** زميل غادر الغرفة يُعرض باسم
//      **أول عضوية في الغرفة** — قد تكون اللاعب نفسه — فيقرأ الكفيف اسماً
//      خطأً بثقة تامة.
//
// **والدرس المتكرّر:** «الميزة موجودة في الواجهة» لا تعني «الميزة تعمل». فما
// لا يقيسه أحد هو حيث يعيش العطل — وهذه الورقة كانت كذلك.
//
// ── الإبطال ───────────────────────────────────────────────────────────────
// كل عقد له حالة مصابة **مشتقّة من الشيفرة الحيّة بتعديل واحد**، فيُثبَت أن
// الحارس يرى العطل لا أن الكود الحالي يمرّ. والزرع يُطابَق بتعبير نمطي لا بنصّ
// حرفيّ، لأن مطابقة الفراغات الحرفية تصير **بلا أسنان** بصمت عند أي إعادة
// تنسيق. وإن لم يجد الزرع مرساته **يفشل الحارس بصوت عالٍ** ولا يمرّ.
//
// التشغيل: `dart tool/goalball_start_sheet_shape_check.dart`
// الخروج بغير صفر عند أي انحراف.

import 'dart:io';

import 'phone_audio_dialog_shape_check.dart' show stripComments;

/// مخالفة واحدة في ورقة بدء المباراة.
class GoalballStartViolation {
  const GoalballStartViolation(this.code, this.message);

  /// مُعرّف ثابت يُستعمل في الفحص والطباعة.
  final String code;
  final String message;

  @override
  String toString() => '$code — $message';
}

/// الملفان المقيسان: ورقة البدء في الواجهة، والعميل الذي يُرسل الرسالة.
class GoalballStartSources {
  const GoalballStartSources({required this.screen, required this.client});

  final String screen;
  final String client;

  static const screenPath =
      'lib/src/features/rooms/presentation/room_detail/room_detail_goalball.dart';
  static const clientPath =
      'lib/src/features/games/data/goalball_live_client.dart';

  factory GoalballStartSources.fromRepo() => GoalballStartSources(
    screen: File(screenPath).readAsStringSync(),
    client: File(clientPath).readAsStringSync(),
  );

  GoalballStartSources withScreen(String value) =>
      GoalballStartSources(screen: value, client: client);

  GoalballStartSources withClient(String value) =>
      GoalballStartSources(screen: screen, client: value);
}

/// يفحص ورقة بدء المباراة ويعيد كل مخالفة وجدها. القائمة الفارغة = سليم.
List<GoalballStartViolation> auditGoalballStartSheet(
  GoalballStartSources sources,
) {
  final out = <GoalballStartViolation>[];
  final screen = stripComments(sources.screen);
  final client = stripComments(sources.client);

  // (١) «أهداف حرة» قابل للاختيار فعلاً. هذا هو العطل الأكبر: التعريف وحده
  //     كان موجوداً، والإسناد غائباً — فبدت الميزة مبنيّة وهي ميتة.
  if (!RegExp(
    r'selectedMode\s*=\s*GoalballGameMode\.freeGoals',
  ).hasMatch(screen)) {
    out.add(
      const GoalballStartViolation(
        'free_goals_not_selectable',
        'لا إسناد `selectedMode = ...freeGoals` — «أهداف حرة» غير قابل '
            'للاختيار، فالدقائق تُجمع ثم تُرمى.',
      ),
    );
  }

  // (٢) والعودة إلى «خمس أهداف» ممكنة كذلك — وإلا صار النمط فخّاً بلا مخرج.
  if (!RegExp(
    r'selectedMode\s*=\s*GoalballGameMode\.normal',
  ).hasMatch(screen)) {
    out.add(
      const GoalballStartViolation(
        'normal_not_selectable',
        'لا إسناد `selectedMode = ...normal` — لا سبيل للعودة إلى '
            '«خمس أهداف» بعد اختيار «أهداف حرة».',
      ),
    );
  }

  // (٣) عدّاد اللاعبين **يستثني البوتات**، لأن قاعدة الخادم
  //     (`players.length === 4`) تعدّ البشر والبوت عضو في `room.members`.
  if (!RegExp(
    r'where\([\s\S]{0,240}?!m\.isBot[\s\S]{0,240}?\)[\s\S]{0,24}?\.length',
  ).hasMatch(screen)) {
    out.add(
      const GoalballStartViolation(
        'player_count_excludes_bots',
        'لا عدّاد لاعبين يستثني البوتات — الحماية تعدّ ما لا يعدّه الخادم.',
      ),
    );
  }

  // (٤) والصيغة المعطوبة نفسها ممنوعة صراحةً: عدّ بـ`isListener` ثم الحالة
  //     بلا `isBot`. (والعدّاد المشروع للمتفرّجين وحده لا يُطابق هذا.)
  if (RegExp(
    r'!m\.isListener\s*&&\s*m\.roomConnectionStatus[\s\S]{0,140}?\.length',
  ).hasMatch(screen)) {
    out.add(
      const GoalballStartViolation(
        'player_count_includes_bots',
        'عدّاد اللاعبين يشمل البوتات — لاعبان + بوتان يمرّان الحماية ثم '
            'تبدأ مباراة عادية بلا رسالة.',
      ),
    );
  }

  // (٥) زرّ البدء يشترط **العدد والزميل معاً**. كان يفحص العدد وحده.
  if (!RegExp(
    r'if\s*\(\s*isTeamMode[\s\S]{0,260}?humanPlayers\s*<\s*4'
    r'[\s\S]{0,260}?selectedTeamMateId\s*==\s*null',
  ).hasMatch(screen)) {
    out.add(
      const GoalballStartViolation(
        'start_guard_missing_teammate',
        'زرّ البدء لا يشترط اختيار الزميل — «٢ ضد ٢» بلا رفيق يبدأ '
            'مباراة عادية بصمت.',
      ),
    );
  }

  // (٦) ولا سقوط إلى «أول عضوية في الغرفة» عند عرض اسم الزميل.
  if (RegExp(
    r'orElse\s*:[\s\S]{0,60}?room\.members\.first',
  ).hasMatch(screen)) {
    out.add(
      const GoalballStartViolation(
        'unsafe_members_first_fallback',
        'سقوط `orElse` إلى `room.members.first` — يُعرض اسم عضو لا علاقة له '
            'بالاختيار (وقد يكون اللاعب نفسه).',
      ),
    );
  }

  // (٧) النمط **يُكتب** في التخزين. كان يُضاع كل مرة بخلاف بقية الإعدادات.
  //     **والفحص على الكتابة لا على ذكر المفتاح**: المفتاح يُقرأ أيضاً، فذكرُه
  //     وحده يمرّ حتى لو أُزيل سطر الكتابة — وقد وقع ذلك في أول كتابة لهذا
  //     الحارس: حالة الإبطال بقيت **عمياء** لأن القراءة أرضت الشرط.
  if (!RegExp(
    r"prefs\.setString\(\s*'goalball_game_mode'",
  ).hasMatch(screen)) {
    out.add(
      const GoalballStartViolation(
        'mode_not_persisted',
        'النمط لا يُكتب في التخزين — يعود «خمس أهداف» كل مرة بخلاف '
            '«نفس الجهة» و«وضع الفرق» وهما محفوظان.',
      ),
    );
  }

  // (٨) والدقائق تُمرَّر للنمط الذي يقرؤها وحده. بلا هذا تحمل مباراة عادية
  //     مدّة أهداف حرة.
  if (!RegExp(
    r'GoalballGameMode\.freeGoals\s*\?[\s\S]{0,60}?freeGoalsMinutes',
  ).hasMatch(screen)) {
    out.add(
      const GoalballStartViolation(
        'minutes_passed_for_normal_mode',
        'الدقائق تُمرَّر بلا شرط النمط — مباراة «خمس أهداف» تحمل مدّة.',
      ),
    );
  }

  // (٩) العميل يرسل `durationMinutes` في نمط الأهداف الحرة وحده — **في كل
  //     موضع إرسال**، لا في واحد منها. ولذلك يُعَدّ الطرفان: المواضع المُرسِلة
  //     والمواضع المحروسة. كان الفحص يسأل «هل وُجد حارس؟» فيمرّ وفي العميل
  //     موضعان أحدهما مكشوف — وهي **نفس العلّة** التي كشفتها حالة الإبطال.
  final durationSends = RegExp(r"'durationMinutes'").allMatches(client).length;
  final guardedSends = RegExp(
    r"gameMode\s*==\s*GoalballGameMode\.freeGoals"
    r"[\s\S]{0,90}?'durationMinutes'",
  ).allMatches(client).length;
  if (durationSends == 0 || guardedSends < durationSends) {
    out.add(
      GoalballStartViolation(
        'client_duration_unguarded',
        'العميل يرسل `durationMinutes` بلا شرط النمط — '
            '$guardedSends محروساً من $durationSends.',
      ),
    );
  }

  // (١٠) ورمز خطأ المدّة مُعالَج. كان غائباً فيسقط إلى «تعذر إكمال العملية».
  if (!screen.contains('invalid_free_goal_duration')) {
    out.add(
      const GoalballStartViolation(
        'free_goal_error_unmapped',
        'رمز `invalid_free_goal_duration` بلا معالجة — يسقط إلى رسالة عامة.',
      ),
    );
  }

  return out;
}

/// حالة إبطال واحدة: شيفرة مصابة، أو ضابط سليم يجب أن يمرّ.
class GoalballStartCase {
  const GoalballStartCase(
    this.name,
    this.sources, {
    required this.mustBeCaught,
    this.expectCode,
  });

  final String name;
  final GoalballStartSources sources;
  final bool mustBeCaught;

  /// المخالفة المتوقّعة تحديداً — حتى لا يمرّ العطل من باب آخر.
  final String? expectCode;
}

/// يزرع تعديلاً واحداً بمطابقة **نمطية** لا حرفية، ويرمي إن لم يجد مرساته.
String _cut(String source, Pattern pattern, String replacement) {
  final regex = pattern is RegExp
      ? pattern
      : RegExp(RegExp.escape(pattern as String));
  if (!regex.hasMatch(source)) {
    throw StateError('الزرع لم يجد مرساته — الحارس يحتاج تحديثاً: $pattern');
  }
  return source.replaceFirst(regex, replacement);
}

List<GoalballStartCase> goalballStartFalsificationCases() {
  final live = GoalballStartSources.fromRepo();
  final screen = live.screen;
  final client = live.client;

  return [
    // ── حالات يجب أن تُلتقط ───────────────────────────────────────────────
    GoalballStartCase(
      '«أهداف حرة» لا يُختار — الإسناد مُزيل (العطل الأصلي بعينه)',
      live.withScreen(
        _cut(
          screen,
          RegExp(r'\s*\(\)\s*=>\s*selectedMode\s*=\s*GoalballGameMode\.freeGoals,'),
          '',
        ),
      ),
      mustBeCaught: true,
      expectCode: 'free_goals_not_selectable',
    ),
    GoalballStartCase(
      'لا سبيل للعودة إلى «خمس أهداف»',
      live.withScreen(
        _cut(
          screen,
          RegExp(r'\s*selectedMode\s*=\s*GoalballGameMode\.normal;'),
          '',
        ),
      ),
      mustBeCaught: true,
      expectCode: 'normal_not_selectable',
    ),
    GoalballStartCase(
      'عدّاد الحماية يشمل البوتات (العطل الأصلي: `!m.isBot` مُزيل من العدّ)',
      // **المرساة مُقيَّدة بما قبل `m.roomConnectionStatus`.** أول `!m.isBot`
      // في الملف يقع في `otherMembers`، وإزالته لا تمسّ العدّاد إطلاقاً —
      // فجعلت هذه الحالة **عمياء** في أول كتابة للحارس. والدرس: مرساة الزرع
      // جزء من الفحص، لا تفصيل كتابي.
      live.withScreen(
        _cut(
          screen,
          RegExp(r'!m\.isBot\s*&&\s*(?=m\.roomConnectionStatus)'),
          '',
        ),
      ),
      mustBeCaught: true,
      expectCode: 'player_count_excludes_bots',
    ),
    GoalballStartCase(
      'زرّ البدء يفحص العدد وحده ولا يشترط الزميل',
      live.withScreen(
        _cut(screen, RegExp(r'\s*\|\|\s*selectedTeamMateId\s*==\s*null'), ''),
      ),
      mustBeCaught: true,
      expectCode: 'start_guard_missing_teammate',
    ),
    GoalballStartCase(
      'السقوط إلى `room.members.first` (العطل الأصلي بعينه)',
      live.withScreen(
        _cut(
          screen,
          RegExp(r'String _goalballTeamMateLabel\([\s\S]*?\n  \}\n'),
          'String _goalballTeamMateLabel(\n'
              '    List<RoomMember> candidates,\n'
              '    String? id,\n'
              '    String fallback,\n'
              '  ) => otherMembers.firstWhere((m) => m.userId == id,\n'
              '      orElse: () => room.members.first).displayName;\n',
        ),
      ),
      mustBeCaught: true,
      expectCode: 'unsafe_members_first_fallback',
    ),
    GoalballStartCase(
      'النمط لا يُحفظ',
      live.withScreen(
        _cut(
          screen,
          RegExp(r"\s*prefs\.setString\('goalball_game_mode',[^;]*;"),
          '',
        ),
      ),
      mustBeCaught: true,
      expectCode: 'mode_not_persisted',
    ),
    GoalballStartCase(
      'الدقائق تُمرَّر في كل الأنماط',
      live.withScreen(
        _cut(
          screen,
          RegExp(
            r'selectedMode\s*==\s*GoalballGameMode\.freeGoals\s*\?\s*'
            r'freeGoalsMinutes\s*:\s*null',
          ),
          'freeGoalsMinutes',
        ),
      ),
      mustBeCaught: true,
      expectCode: 'minutes_passed_for_normal_mode',
    ),
    GoalballStartCase(
      'العميل يرسل المدّة بلا شرط النمط',
      live.withClient(
        _cut(
          client,
          RegExp(r'if \(gameMode == GoalballGameMode\.freeGoals\)\s*\n\s*'),
          '',
        ),
      ),
      mustBeCaught: true,
      expectCode: 'client_duration_unguarded',
    ),
    GoalballStartCase(
      'رمز خطأ المدّة بلا معالجة',
      live.withScreen(
        _cut(
          screen,
          RegExp(r"\s*'invalid_free_goal_duration'\s*=>\s*\n[^;]*;"),
          '',
        ),
      ),
      mustBeCaught: true,
      expectCode: 'free_goal_error_unmapped',
    ),

    // ── الضوابط السليمة ───────────────────────────────────────────────────
    GoalballStartCase(
      '**الشيفرة الحيّة نفسها** — الضابط الإيجابي الأهم',
      live,
      mustBeCaught: false,
    ),
    GoalballStartCase(
      'عدّاد متفرّجين مشروع لا يُشوّش الفحص',
      live.withScreen(
        _cut(
          screen,
          RegExp(r'(extension _RoomDetailGoalball on _RoomDetailScreenState \{)'),
          r'$1\n'
              '  int _decoyListenerCount(Room room) =>\n'
              '      room.members.where((m) => m.isListener).length;\n',
        ),
      ),
      mustBeCaught: false,
    ),
    GoalballStartCase(
      'تعليق يذكر الصيغة الممنوعة لا يُشوّش الفحص (نزع التعليقات يعمل)',
      live.withScreen(
        _cut(
          screen,
          RegExp(r'(extension _RoomDetailGoalball on _RoomDetailScreenState \{)'),
          r'$1\n'
              '  // orElse: () => room.members.first\n'
              '  // selectedMode = GoalballGameMode.freeGoals;\n',
        ),
      ),
      mustBeCaught: false,
    ),
  ];
}

void main() {
  final List<GoalballStartCase> cases;
  try {
    cases = goalballStartFalsificationCases();
  } on StateError catch (error) {
    stderr.writeln('✗ تعذّر بناء حالات الإبطال: ${error.message}');
    stderr.writeln('  الحارس يحتاج تحديثاً — ومروره بلا حالات إبطال أسوأ من غيابه.');
    exit(1);
  }

  final failures = <String>[];
  var caught = 0;
  var clean = 0;

  for (final testCase in cases) {
    final found = auditGoalballStartSheet(testCase.sources);
    final codes = found.map((v) => v.code).toList();
    final expected = testCase.expectCode;
    final ok = testCase.mustBeCaught
        ? found.isNotEmpty && (expected == null || codes.contains(expected))
        : found.isEmpty;
    if (ok) {
      testCase.mustBeCaught ? caught++ : clean++;
    } else {
      failures.add(
        '${testCase.mustBeCaught ? 'أعمى' : 'كاذب'} — ${testCase.name}\n'
        '      ${testCase.mustBeCaught ? 'لم يُلتقط${expected == null ? '' : ' ($expected)'} — وُجد: $codes' : 'التقط: $codes'}',
      );
    }
    print(
      '${ok ? '✓' : '✗'} ${testCase.mustBeCaught ? '[يجب أن يُلتقط]' : '[يجب أن يمرّ ]'} ${testCase.name}',
    );
  }

  print('');
  final live = auditGoalballStartSheet(GoalballStartSources.fromRepo());
  if (live.isEmpty) {
    print('الشيفرة الحيّة: لا مخالفة. ✓');
  } else {
    failures.add(
      'الشيفرة الحيّة فيها ${live.length} مخالفة:\n'
      '      ${live.join('\n      ')}',
    );
  }

  print('');
  print('النتيجة: التُقط $caught عطلاً، ومرّ $clean ضابطاً سليماً.');
  if (failures.isEmpty) {
    print('الحارس يرى العطل ولا يكذب على السليم. ✓');
    exit(0);
  }
  stderr.writeln('');
  stderr.writeln('الحارس مشوّه في ${failures.length} حالة:');
  for (final failure in failures) {
    stderr.writeln('  - $failure');
  }
  exit(1);
}
