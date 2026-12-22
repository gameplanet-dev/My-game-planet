/// مرآة فحص مخزن أدلة البلاغ — تستورد **الملف الحقيقي**.
///
/// **ما الذي يستحق الفحص هنا:** ليس تشغيل `AudioPlayer` ولا الواجهة، بل
/// **حارس المعرّف**: هو الموضع الوحيد الذي يمنع أن يتحوّل المسار إلى مدخل
/// لتخمين مفاتيح الغير. وبقية الكائن تخزين مباشر لا ينتج قراراً يُختبر.

import { evidenceIdFromPath } from './report_evidence_store.js';

let passed = 0;
let failed = 0;

function check(label, condition) {
  if (condition) {
    passed++;
    console.log(`  [OK  ] ${label}`);
  } else {
    failed++;
    console.log(`  [FAIL] ${label}`);
  }
}

function section(title) {
  console.log('');
  console.log(`── ${title} ──`);
}

section('١. المسار السليم يُقبل');

check(
  'مسار دليل عادي',
  evidenceIdFromPath('/v1/report-evidence/ev_user1_msg1.m4a') ===
    'ev_user1_msg1',
);
check(
  'مسار بلا امتداد يُقبل',
  evidenceIdFromPath('/v1/report-evidence/ev_user1_msg1') === 'ev_user1_msg1',
);
check(
  'امتداد aac يُقبل',
  evidenceIdFromPath('/v1/report-evidence/ev_user1_msg1.aac') ===
    'ev_user1_msg1',
);
check(
  'معرّف بـ١٢٠ حرفاً يُقبل (الحدّ الأعلى)',
  evidenceIdFromPath(`/v1/report-evidence/${'a'.repeat(120)}.m4a`) !== null,
);
check(
  'معرّف بـ٨ حروف يُقبل (الحدّ الأدنى)',
  evidenceIdFromPath('/v1/report-evidence/abcdefgh.m4a') === 'abcdefgh',
);

section('٢. لا يُقبل ما يخرج عن الصيغة');

check(
  'معرّف ب٧ حروف يُرفض (أقصر من الحدّ)',
  evidenceIdFromPath('/v1/report-evidence/abcdefg.m4a') === null,
);
check(
  'معرّف بـ١٢١ حرفاً يُرفض (أطول من الحدّ)',
  evidenceIdFromPath(`/v1/report-evidence/${'a'.repeat(121)}.m4a`) === null,
);
check(
  'نقطة في المعرّف تُرفض',
  evidenceIdFromPath('/v1/report-evidence/ev_user1.msg1.m4a') !== 'ev_user1.msg1',
);
check(
  'شرطة مائلة إضافية ⇒ المقطع الأخير وحده يُفحص',
  evidenceIdFromPath('/v1/report-evidence/../../secret.m4a') === null,
);
check(
  'نقطتان فقط تُرفض',
  evidenceIdFromPath('/v1/report-evidence/..') === null,
);
check('نقطة واحدة تُرفض', evidenceIdFromPath('/v1/report-evidence/.') === null);
check(
  'معرّف فارغ يُرفض',
  evidenceIdFromPath('/v1/report-evidence/') === null,
);
// **هذا الفحص أمسك عطلاً حقيقياً:** بلا الحرمان صار مسار بلا معرّف يُنتج
// المفتاح `evidence_report-evidence`، لأن اسم المسار نفسه يطابق الصيغة.
check(
  'مسار بلا معرّف لا يتحوّل إلى مفتاح اسمه اسم المسار',
  evidenceIdFromPath('/v1/report-evidence') === null,
);
check(
  'اسم المسار مع امتداد لا يتحوّل إلى مفتاح',
  evidenceIdFromPath('/v1/report-evidence.m4a') === null,
);
check(
  'حرف عربي في المعرّف يُرفض (خارج الصيغة)',
  evidenceIdFromPath('/v1/report-evidence/دليل1234.m4a') === null,
);
check(
  'مسافة في المعرّف تُرفض',
  evidenceIdFromPath('/v1/report-evidence/ev 12345.m4a') === null,
);

section('٣. الشرطة والشرطة السفلية مقبولتان');

check(
  'الشرطة `-` مقبولة',
  evidenceIdFromPath('/v1/report-evidence/ev-abc-123.m4a') === 'ev-abc-123',
);
check(
  'الشرطة السفلية `_` مقبولة',
  evidenceIdFromPath('/v1/report-evidence/ev_abc_123.m4a') === 'ev_abc_123',
);

console.log('');
console.log('='.repeat(60));
console.log(
  failed === 0
    ? `  النتيجة: ${passed} نجحاً · 0 فشلاً`
    : `  النتيجة: ${passed} نجحاً · ${failed} فشلاً`,
);
console.log('='.repeat(60));

if (failed > 0) {
  throw new Error('REPORT_EVIDENCE_STORE_TESTS_FAILED');
}
