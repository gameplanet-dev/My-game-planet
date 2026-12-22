// v12 — مدة حفظ البلاغات ضد المستخدمين: ٧ أيام ثم تُحذف (قرار المالك).
//
// **ما هو «البلاغ»:** تذكرة في `supportTickets` فيها `reportedUserId` غير فارغ
// (الإبلاغ من الملف الشخصي). تذاكر الاقتراح والمشاكل لا تُمسّ هنا.
// **المدة تُحسب من `createdAt`** (يوم إرسال البلاغ). حقل غائب أو تالف يعني
// «لم تنتهِ»: الأرجح البقاء على الحذف الخاطئ لدليل مخالفة.
// **يُحذف مع البلاغ دليله الصوتي** في `REPORT_EVIDENCE` (بهوية مشرف داخلية).
// **وحذف حساب المُبلِّغ لا يحذف البلاغ** (انظر `account_deletion.js`)؛ يبقى
// حتى تنتهي الأيام السبعة ثم تحذفه هذه المكنسة.
import {
  deleteFirestoreDocument,
  queryFirestoreDocuments,
} from './firestore_admin.js';

export const REPORT_RETENTION_MS = 7 * 24 * 60 * 60 * 1000;
const SWEEP_BATCH_LIMIT = 200;

export function isUserReport(document) {
  const value = document?.fields?.reportedUserId?.stringValue;
  return typeof value === 'string' && value.trim().length > 0;
}

/// يختار البلاغات المنتهية فقط، ويعيد مسار الوثيقة ومعرّفات أدلتها.
export function selectExpiredReports(documents, now = Date.now()) {
  const expired = [];
  for (const document of documents || []) {
    if (!isUserReport(document)) continue;
    const raw = document.fields?.createdAt?.timestampValue;
    const createdAt = typeof raw === 'string' ? Date.parse(raw) : NaN;
    if (!Number.isFinite(createdAt)) continue;
    if (now - createdAt < REPORT_RETENTION_MS) continue;
    const path = String(document.name || '').split('/documents/')[1];
    if (!path || !/^supportTickets\/[A-Za-z0-9_-]{1,128}$/.test(path)) continue;
    const evidenceIds = (document.fields?.evidenceIds?.arrayValue?.values || [])
      .map((entry) => entry?.stringValue)
      .filter((id) => typeof id === 'string' && id.length > 0);
    expired.push({ path, evidenceIds });
  }
  return expired;
}

async function deleteEvidenceAsAdmin(env, evidenceId) {
  if (!env.REPORT_EVIDENCE) return false;
  const stub = env.REPORT_EVIDENCE.get(
    env.REPORT_EVIDENCE.idFromName('global_report_evidence'),
  );
  const result = await stub.fetch(
    new Request(`https://report-evidence.internal/v1/report-evidence/${evidenceId}`, {
      method: 'DELETE',
      headers: { 'X-Requester-Id': 'retention_sweep', 'X-Requester-Admin': 'true' },
    }),
  );
  return result.ok;
}

const defaultIo = {
  queryFirestoreDocuments,
  deleteFirestoreDocument,
  deleteEvidence: deleteEvidenceAsAdmin,
};

/// المكنسة: تحذف الدليل أولاً ثم التذكرة. فشل حذف دليل **يُبقي التذكرة**
/// لتُعاد المحاولة في الدورة التالية (التذكرة هي التي تحمل معرّفات الأدلة؛
/// حذفها أولاً يترك صوتاً يتيماً بلا مفتاح).
export async function sweepExpiredReports(env, now = Date.now(), io = defaultIo) {
  const cutoff = new Date(now - REPORT_RETENTION_MS).toISOString();
  const query = await io.queryFirestoreDocuments(env, {
    from: [{ collectionId: 'supportTickets' }],
    where: {
      fieldFilter: {
        field: { fieldPath: 'createdAt' },
        op: 'LESS_THAN_OR_EQUAL',
        value: { timestampValue: cutoff },
      },
    },
    limit: SWEEP_BATCH_LIMIT,
  });
  if (!query?.ok) return { ok: false, deleted: 0 };
  let deleted = 0;
  for (const report of selectExpiredReports(query.documents, now)) {
    let evidenceOk = true;
    for (const evidenceId of report.evidenceIds) {
      try {
        if (!(await io.deleteEvidence(env, evidenceId))) evidenceOk = false;
      } catch (_) {
        evidenceOk = false;
      }
    }
    if (!evidenceOk) continue;
    const result = await io.deleteFirestoreDocument(env, report.path);
    if (result?.ok) deleted += 1;
  }
  return { ok: true, deleted };
}
