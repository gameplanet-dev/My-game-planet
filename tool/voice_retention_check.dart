// مرآة تشغيلية لعقد بقاء الرسالة الصوتية — تُشغَّل بـ`dart run` بلا Flutter.
//
// **لماذا مرآة؟** `flutter test` لا يقلع في هذه البيئة
// (`WebSocketException: Invalid WebSocket upgrade request`)، فبدل ترك المنطق
// بلا اختبار نستورد **الملف الحقيقي** هنا ونحكم عليه. الاختبار على نسخة منقولة
// لا قيمة له: ينجح دائماً ويخفي العطل الحقيقي.
//
// التشغيل:  dart run tool/voice_retention_check.dart

import 'dart:io';

import 'package:gameplanet/src/core/voice/voice_message_retention.dart';

int _passed = 0;
int _failed = 0;

void _check(String label, bool condition, [String? detail]) {
  if (condition) {
    _passed++;
    stdout.writeln('  [OK  ] $label');
  } else {
    _failed++;
    stdout.writeln('  [FAIL] $label${detail == null ? '' : ' — $detail'}');
  }
}

/// وقت مرجعي ثابت. **لا تستعمل `DateTime.now()` في الاختبار**: النتيجة تتغيّر
/// بحسب متى شُغّل، فيصير الفشل غير قابل لإعادة الإنتاج.
final DateTime _now = DateTime.utc(2026, 9, 15, 12, 0, 0);

void main() {
  stdout.writeln('=' * 66);
  stdout.writeln('  عقد بقاء الرسالة الصوتية — مرآة تشغيلية');
  stdout.writeln('=' * 66);

  // ── ١. الحدود الثلاث للحالة ────────────────────────────────────────────
  stdout.writeln('\n── ١. الحالات الثلاث ──');

  final fresh = computeVoiceRetention(
    sentAt: _now.subtract(const Duration(hours: 2)),
    now: _now,
  );
  _check(
    'رسالة عمرها ساعتان ⇒ متاحة',
    fresh.state == VoiceRetentionState.available,
    'الحالة=${fresh.state.name}',
  );

  final soon = computeVoiceRetention(
    sentAt: _now.subtract(const Duration(days: 6, hours: 20)),
    now: _now,
  );
  _check(
    'بقي ٤ ساعات ⇒ قاربت على الانتهاء',
    soon.state == VoiceRetentionState.expiringSoon,
    'الحالة=${soon.state.name}',
  );

  final gone = computeVoiceRetention(
    sentAt: _now.subtract(const Duration(days: 8)),
    now: _now,
  );
  _check(
    'عمرها ٨ أيام ⇒ منتهية',
    gone.state == VoiceRetentionState.expired,
    'الحالة=${gone.state.name}',
  );

  // ── ٢. الحالات الحدّية الدقيقة ─────────────────────────────────────────
  stdout.writeln('\n── ٢. الحدود الدقيقة (موضع الأعطال الصامتة) ──');

  final exactlyNow = computeVoiceRetention(
    sentAt: _now.subtract(const Duration(days: 7)),
    now: _now,
  );
  _check(
    'بقي صفر بالضبط ⇒ منتهية لا «قاربت»',
    exactlyNow.state == VoiceRetentionState.expired,
    'الحالة=${exactlyNow.state.name}',
  );

  final exactlyDay = computeVoiceRetention(
    sentAt: _now.subtract(const Duration(days: 6)),
    now: _now,
  );
  _check(
    'بقي ٢٤ ساعة بالضبط ⇒ متاحة لا «قاربت»',
    exactlyDay.state == VoiceRetentionState.available,
    'الحالة=${exactlyDay.state.name}',
  );

  final justUnder = computeVoiceRetention(
    sentAt: _now.subtract(const Duration(days: 6, hours: 1)),
    now: _now,
  );
  _check(
    'بقي ٢٣ ساعة ⇒ قاربت على الانتهاء',
    justUnder.state == VoiceRetentionState.expiringSoon,
    'الحالة=${justUnder.state.name}',
  );

  // ── ٣. الأرقام المعروضة ───────────────────────────────────────────────
  stdout.writeln('\n── ٣. الأرقام التي تُنطق للمستخدم ──');

  _check(
    'المتاحة تُذكر بالأيام (٥ لا ١٢٠ ساعة)',
    computeVoiceRetention(
              sentAt: _now.subtract(const Duration(days: 2)),
              now: _now,
            ).remainingDays ==
        5,
  );

  _check(
    'القاربة تُذكر بالساعات (٥ لا صفر يوم)',
    computeVoiceRetention(
              sentAt: _now.subtract(const Duration(days: 6, hours: 19)),
              now: _now,
            ).remainingHours ==
        5,
  );

  // ── ٤. احتمال البقاء محلياً ───────────────────────────────────────────
  stdout.writeln('\n── ٤. عدم الجزم بالضياع ──');

  _check('المتاحة ⇒ يُحتمل وجودها محلياً', fresh.mayExistLocally);
  _check('القاربة ⇒ يُحتمل وجودها محلياً', soon.mayExistLocally);
  // المنتهية: يُحتمل أنها نُزّلت قبل الانتهاء فبقيت على الجهاز — ولهذا
  // `mayExistLocally` صحيح لها أيضاً، ولا نقول للمستخدم «ضاعت» جزماً.
  _check('المنتهية ⇒ يُحتمل وجودها محلياً أيضاً (لا نجزم بالضياع)', gone.mayExistLocally);

  // ── ٥. تدفّق الزمن طبيعياً ────────────────────────────────────────────
  stdout.writeln('\n── ٥. لا قفزات في الحالة ──');

  final sent = _now.subtract(const Duration(days: 3));
  final states = <VoiceRetentionState>[
    computeVoiceRetention(sentAt: sent, now: sent).state,
    computeVoiceRetention(sentAt: sent, now: sent.add(const Duration(days: 6))).state,
    computeVoiceRetention(sentAt: sent, now: sent.add(const Duration(days: 6, hours: 12))).state,
    computeVoiceRetention(sentAt: sent, now: sent.add(const Duration(days: 7, hours: 1))).state,
  ];
  _check(
    'التسلسل: متاحة ← متاحة ← قاربت ← منتهية',
    states[0] == VoiceRetentionState.available &&
        states[1] == VoiceRetentionState.available &&
        states[2] == VoiceRetentionState.expiringSoon &&
        states[3] == VoiceRetentionState.expired,
    'الفعلي=${states.map((s) => s.name).join(' ← ')}',
  );

  stdout.writeln('\n${'=' * 66}');
  stdout.writeln('  النتيجة: $_passed نجحاً · $_failed فشلاً');
  stdout.writeln('=' * 66);
  if (_failed > 0) exitCode = 1;
}
