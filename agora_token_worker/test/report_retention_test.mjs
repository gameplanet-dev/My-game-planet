// اختبار مدة حفظ البلاغات (٧ أيام) — بلا شبكة: الدخل والخرج مُحقَنان.
import assert from 'node:assert/strict';
import { selectExpiredReports, sweepExpiredReports, REPORT_RETENTION_MS } from '../src/report_retention.js';

const NOW = Date.parse('2026-11-25T12:00:00Z');
const day = 24 * 60 * 60 * 1000;
const doc = (id, ageMs, extra = {}) => ({
  name: `projects/p/databases/(default)/documents/supportTickets/${id}`,
  fields: {
    createdAt: { timestampValue: new Date(NOW - ageMs).toISOString() },
    reportedUserId: { stringValue: 'bad1' },
    evidenceIds: { arrayValue: { values: [{ stringValue: 'evidence_id_01' }] } },
    ...extra,
  },
});
let passed = 0;
const ok = (name, fn) => Promise.resolve(fn()).then(() => { passed += 1; console.log('  ✓', name); });

await ok('بلاغ عمره ٨ أيام يُختار، وعمره ٦ أيام لا', () => {
  const r = selectExpiredReports([doc('a1', 8 * day), doc('a2', 6 * day)], NOW);
  assert.deepEqual(r.map((x) => x.path), ['supportTickets/a1']);
  assert.deepEqual(r[0].evidenceIds, ['evidence_id_01']);
});
await ok('عند ٧ أيام بالضبط يُحذف', () => {
  assert.equal(selectExpiredReports([doc('a3', REPORT_RETENTION_MS)], NOW).length, 1);
});
await ok('تذكرة عادية بلا reportedUserId لا تُمسّ مهما قدمت', () => {
  const d = doc('a4', 30 * day);
  delete d.fields.reportedUserId;
  assert.equal(selectExpiredReports([d], NOW).length, 0);
});
await ok('reportedUserId فارغ لا يُعدّ بلاغاً', () => {
  assert.equal(selectExpiredReports([doc('a5', 30 * day, { reportedUserId: { stringValue: '  ' } })], NOW).length, 0);
});
await ok('createdAt غائب أو تالف: تبقى', () => {
  const d1 = doc('a6', 30 * day); delete d1.fields.createdAt;
  const d2 = doc('a7', 30 * day, { createdAt: { timestampValue: 'not-a-date' } });
  assert.equal(selectExpiredReports([d1, d2], NOW).length, 0);
});
await ok('مسار غريب لا يُحذف', () => {
  const d = doc('a8', 30 * day); d.name = 'projects/p/databases/(default)/documents/users/x';
  assert.equal(selectExpiredReports([d], NOW).length, 0);
});
await ok('المكنسة تحذف الدليل ثم التذكرة', async () => {
  const calls = [];
  const io = {
    queryFirestoreDocuments: async () => ({ ok: true, documents: [doc('b1', 9 * day)] }),
    deleteEvidence: async (_e, id) => { calls.push('ev:' + id); return true; },
    deleteFirestoreDocument: async (_e, path) => { calls.push('doc:' + path); return { ok: true }; },
  };
  const r = await sweepExpiredReports({}, NOW, io);
  assert.deepEqual(calls, ['ev:evidence_id_01', 'doc:supportTickets/b1']);
  assert.equal(r.deleted, 1);
});
await ok('فشل حذف الدليل يُبقي التذكرة للدورة التالية', async () => {
  const calls = [];
  const io = {
    queryFirestoreDocuments: async () => ({ ok: true, documents: [doc('b2', 9 * day)] }),
    deleteEvidence: async () => false,
    deleteFirestoreDocument: async (_e, path) => { calls.push(path); return { ok: true }; },
  };
  const r = await sweepExpiredReports({}, NOW, io);
  assert.equal(calls.length, 0);
  assert.equal(r.deleted, 0);
});
await ok('فشل الاستعلام لا يحذف شيئاً', async () => {
  const io = { queryFirestoreDocuments: async () => ({ ok: false, documents: [] }) };
  assert.equal((await sweepExpiredReports({}, NOW, io)).ok, false);
});
console.log(`ALL PASS — ${passed} نجحت، 0 فشلت`);
