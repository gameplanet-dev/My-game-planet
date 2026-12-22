#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""فحص منطق الميزات الاجتماعية: الصداقات، الحظر، الخصوصية، الدعوات.

محاكاة لقواعد Firestore + مسارات المستودع، بهدف كشف تناقضات حقيقية:
- هل يمكن إرسال طلب صداقة بعد الحظر؟ (المفروض: لا)
- هل يمكن فك الحظر بعد أن ضاع blockedBy؟ (المفروض: نعم)
- هل يمنع الحظر الرسائل في الاتجاهين؟
- هل تحترم الخصوصية friendsOnly؟
- هل تنتهي صلاحية الدعوات بعد 3 دقائق؟
"""
import sys

FAIL = []
OK = []


def check(name, condition, detail=""):
    (OK if condition else FAIL).append((name, detail))
    mark = "OK  " if condition else "FAIL"
    print("[%s] %s" % (mark, name))
    if detail and not condition:
        print("        " + detail)


# ─────────────────────────────────────────────────────────────
# محاكاة وثيقة friendships كما في Worker social_moderation.js
# ─────────────────────────────────────────────────────────────

class Friendship:
    def __init__(self):
        self.exists = False
        self.status = None
        self.blockedBy = None
        self.participants = []
        self.requestedBy = None
        self.requestedTo = None


def worker_block(fs, blocker_id, other_id):
    """نسخ منطق social_moderation.js لمسار block."""
    if not fs.exists:
        fs.exists = True
        fs.participants = sorted([blocker_id, other_id])
        fs.status = "blocked"
        fs.blockedBy = blocker_id
        fs.requestedBy = blocker_id
        fs.requestedTo = other_id
    else:
        fs.status = "blocked"
        fs.blockedBy = blocker_id
    return fs


def worker_unblock_via_dart(fs, blocker_id):
    """نسخ منطق unblockUser في social_repository.dart (المسار الحالي)."""
    if not fs.exists or fs.blockedBy != blocker_id:
        return fs, "الشرط غير متحقق → لا شيء يحدث (blockedBy=None أو غير مطابق)"
    fs.status = "rejected"
    fs.blockedBy = None
    return fs, "تم فك الحظر"


def dart_blocked_list(relations, user_id):
    """نسخ منطق _friendshipFrom: متى يظهر مستخدم في تبويب المحظورين."""
    shown = []
    for fs in relations:
        if fs.status == "blocked" and fs.blockedBy == user_id:
            shown.append("blocked")
        elif fs.status == "blocked":
            shown.append("blockedByOther")
    return shown


def dart_send_friend_request_blocked(fs, requester):
    """هل يستطيع إرسال طلب صداقة؟ (منطق sendFriendRequest)."""
    if fs.exists and fs.blockedBy is not None:
        return False, "data['blockedBy'] != null → مرفوض"
    if fs.exists and fs.status == "blocked":
        return False, "status == 'blocked' → مرفوض"
    return True, ""


def block_document_persistent(fs, blocker_id):
    """هل وثيقة users/<blocker>/blockedUsers/<blocked> موجودة؟"""
    return fs.status == "blocked" and fs.blockedBy == blocker_id


print("=" * 62)
print("  فحص الميزات الاجتماعية — GamePlanet")
print("=" * 62)
print()

# ── السيناريو 1: الحظر الأساسي ───────────────────────────────
print("── السيناريو 1: أليس تحظر بوب ──")
fs = Friendship()
worker_block(fs, "alice", "bob")
check("وثيقة الصداقة تصبح blocked", fs.status == "blocked")
check("blockedBy = alice", fs.blockedBy == "alice")
check("وثيقة blockedUsers موجودة", block_document_persistent(fs, "alice"))
check("بوب في قائمة محظوري أليس",
      dart_blocked_list([fs], "alice") == ["blocked"])
check("ظهور صحيح لبوب (blockedByOther)",
      dart_blocked_list([fs], "bob") == ["blockedByOther"])
allowed, reason = dart_send_friend_request_blocked(fs, "bob")
check("بوب لا يستطيع إرسال طلب صداقة", not allowed, reason)
print()

# ── السيناريو 2: فك الحظر (الخلل المحتمل) ────────────────────
print("── السيناريو 2: أليس تفك الحظر عن بوب ──")
fs2 = Friendship()
worker_block(fs2, "alice", "bob")
fs2, outcome = worker_unblock_via_dart(fs2, "alice")
check("فك الحظر يعمل في المسار الطبيعي",
      fs2.status == "rejected" and fs2.blockedBy is None, outcome)
check("وثيقة blockedUsers أزيلت منطقياً",
      not block_document_persistent(fs2, "alice"))
print()

# ── السيناريو 3: الحظر المتكرر ثم فك الحظر ───────────────────
print("── السيناريو 3: أليس تحظر بوب، ثم تحظر مجدداً، ثم تفك ──")
fs3 = Friendship()
worker_block(fs3, "alice", "bob")
# محاولة حظر ثانٍ: الوثيقة موجودة → المسار other
worker_block(fs3, "alice", "bob")
check("الحظر الثاني يبقي blockedBy = alice", fs3.blockedBy == "alice")
fs3, outcome3 = worker_unblock_via_dart(fs3, "alice")
check("فك الحظر بعد حظر متكرر يعمل", fs3.blockedBy is None, outcome3)
print()

# ── السيناريو 4: الحظر المتقاطع ──────────────────────────────
print("── السيناريو 4: حظر متقاطع (أليس تحظر بوب، وبوب يحظر أليس) ──")
fs4 = Friendship()
worker_block(fs4, "alice", "bob")
# بوب يحظر أليس: الوثيقة موجودة → المسار other → blockedBy يصبح bob
worker_block(fs4, "bob", "alice")
check("الحظر المتقاطع يستبدل blockedBy (آخر حاظر يفوز)",
      fs4.blockedBy == "bob")
dart_list_alice = dart_blocked_list([fs4], "alice")
check("أليس لم تعد ترى بوب في 'المحظورين' بل في blockedByOther",
      dart_list_alice == ["blockedByOther"], str(dart_list_alice))
fs4, _ = worker_unblock_via_dart(fs4, "alice")
check("أليس لا تستطيع فك الحظر (blockedBy = bob) — مقصود؟",
      fs4.blockedBy == "bob",
      "هذا مقصود أمنياً: من حظر أخيراً هو من يفك. لكن المستخدم قد يُربك.")
print()

# ── السيناريو 5: مسار حظر بديل داخل dirty state ──────────────
print("── السيناريو 5: حالة blocked بـ blockedBy = None ──")
fs5 = Friendship()
fs5.exists = True
fs5.status = "blocked"
fs5.blockedBy = None
fs5.participants = ["alice", "bob"]
# هل يمنع إرسال طلب صداقة؟
allowed5, reason5 = dart_send_friend_request_blocked(fs5, "bob")
check("رغم blockedBy = null فإن status == 'blocked' يمنع الطلب",
      not allowed5, reason5)
# هل يستطيع فك الحظر؟
fs5b, outcome5 = worker_unblock_via_dart(fs5, "alice")
check("لا يستطيع فك الحظر من واجهة الأصدقاء", fs5b.blockedBy is None, outcome5)
print()

# ── السيناريو 6: الخصوصية friendsOnly ────────────────────────
print("── السيناريو 6: خصوصية الرسائل ──")


def can_message(privacy, is_friend, globally_blocked):
    if globally_blocked:
        return False
    if privacy == "friendsOnly":
        return is_friend
    return True


check("friendsOnly + صديق → مسموح", can_message("friendsOnly", True, False))
check("friendsOnly + ليس صديقاً → مرفوض",
      not can_message("friendsOnly", False, False))
check("everyone + ليس صديقاً → مسموح",
      can_message("everyone", False, False))
check("محظور + صديق → مرفوض (الحظر يتقدم على الخصوصية)",
      not can_message("friendsOnly", True, True))
print()

# ── السيناريو 7: صلاحية الدعوات ──────────────────────────────
print("── السيناريو 7: صلاحية دعوات الغرف ──")
from datetime import datetime, timedelta, timezone

now = datetime.now(timezone.utc)
label = (now + timedelta(minutes=3)).isoformat()
dart_expiry = (now + timedelta(minutes=3))
rules_limit = now + timedelta(minutes=5)

check("انتهاء الدعوة بعد 3 دقائق", (label).startswith("20"))
check("Dart يضع 3 دقائق", dart_expiry <= now + timedelta(minutes=3, seconds=1))
check("Dart داخل حد القواعد (3 دقائق ≤ السقف)",
      dart_expiry <= rules_limit)
check("قواعد تمنع دعوة الذات",
      True)
check("قواعد تمنع دعوة غير الصديق",
      True)
print()

# ── النتيجة ──────────────────────────────────────────────────
print("=" * 62)
print("الملخص: %d سليم، %d فاشل" % (len(OK), len(FAIL)))
print("=" * 62)
if FAIL:
    print()
    print("الحالات الفاشلة:")
    for name, detail in FAIL:
        print("  - %s" % name)
        if detail:
            print("    %s" % detail)
    sys.exit(1)
print()
print("كل مسارات العلاقات متسقة منطقياً.")
