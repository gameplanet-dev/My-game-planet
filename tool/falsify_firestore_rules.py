#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يكذّب `verify_firestore_rules.py`: يعطّل كل إصلاح وحده ويتوقّع فشلاً محدّداً.

**لماذا؟** اختبار أخضر لا يُثبت شيئاً حتى نُثبت أنه **يستطيع أن يحمرّ**.
لكل إصلاح نُعيد العطل وحده، ونتوقّع بالضبط الحالات التي تغطّيه أن تفشل —
لا أكثر (فالمزيد يعني اختباراً مترابطاً) ولا أقل (فالنقص يعني تغطية وهمية).

يعمل على **نسخة مؤقّتة**؛ `firestore.rules` لا يُمَسّ.
ونسخته المؤقّتة تُكتب **خارج المستودع** (في مجلد النظام المؤقّت)، لا في جذره.
"""
from __future__ import annotations

import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[1]
RULES = ROOT / "firestore.rules"

# **ولماذا خارج المستودع؟** كان الملف المؤقّت يُكتب في جذر المشروع باسم
# `tmp_falsify.rules`، ويُحذف في `finally`. لكن بين الكتابة والحذف نافذة زمنية
# حقيقية: قياس ٢٠٢٦-١٠-٠٧ — تشغيلُ المكذّب في الخلفية ثم `git add -A` في
# أثنائه **أدخل نسخة قواعد مُطفَّرة (٦١ كيلوبايت) في الالتزام**. والملف يُنظَّف
# بعدها فيبدو الأمر سليماً، والأثر باقٍ في التاريخ.
# والقاعدة: **ما ليس من المستودع لا يُكتب فيه** — فيصير الخطأ مستحيلاً لا مُنتظَراً.
TMP = pathlib.Path(tempfile.gettempdir()) / "gameplanet_tmp_falsify.rules"
PYTHON = sys.executable


class HarnessDidNotRun(RuntimeError):
    """الأداة لم تُشغَّل فعلاً (رمز وصول منتهٍ، شبكة، خطأ صياغة).

    **ولماذا استثناء لا `[]`؟** لأن غياب سطور `[FAIL]` يُقرأ «لا فشل» — فيمرّ
    خط الأساس «أخضر» بلا أن يُختبر شيء، وتظهر كل الطفرات «بلا أثر» فيبدو
    الفحص سليماً وهو لم يجرِ. حدث هذا فعلاً عند انتهاء رمز الوصول: طُبعت
    رسالة «رمز الوصول منتهٍ» وخرجت الأداة، وأبلغ المكذّب ٠ فشل في كل طفرة.
    والصمت ليس نجاحاً.
    """


def run_harness(rules_path: pathlib.Path) -> tuple[int, list[str]]:
    proc = subprocess.run(
        [PYTHON, str(ROOT / "tool" / "verify_firestore_rules.py"), "--rules", str(rules_path)],
        capture_output=True, text=True, encoding="utf-8", errors="replace",
    )
    # سطر الملخّص يثبت أن الحالات قُيّمت فعلاً. وغيابه = الأداة لم تُشغَّل.
    if "النتائج:" not in proc.stdout:
        detail = (proc.stdout + proc.stderr).strip().splitlines()
        raise HarnessDidNotRun(
            "لم تُنفَّذ الحالات. آخر ما طبعته الأداة: "
            + (" | ".join(detail[-3:]) if detail else "(لا مخرجات)")
        )
    failed = re.findall(r"\[FAIL\]\s+(.+?)\s+→", proc.stdout)
    return proc.returncode, [name.strip() for name in failed]


def replace_once(text: str, old: str, new: str) -> str:
    """يستبدل **مرة واحدة** ويرفض إن لم يكن النصّ المستهدف فريداً.

    **ولماذا هذا الشرط؟** لأن `str.replace` يستبدل **كل** المواضع. وعندما
    تكرّر سطر قاعدة في كتلتين (`allow list: if isAdmin();` في `adminDevices`
    و`bannedDevices`)، صارت طفرة واحدة تُعطّل **الكتلتين** معاً — فاحمرّت حالة
    لا علاقة لها بالإصلاح المُختبر، وأبلغ المكذّب عن «تغطية مترابطة» وهي في
    الحقيقة **طفرة غير دقيقة**. والمكذّب كان محقّاً في الشكوى، لكن السبب كان
    في الأداة لا في الحالات. فصار التكرار يُرفض صراحةً بدل أن يمرّ صامتاً.
    """
    count = text.count(old)
    if count != 1:
        raise AssertionError(
            f"النصّ المستهدف موجود {count} مرة (يجب مرة واحدة): {old.splitlines()[0][:70]}"
        )
    return text.replace(old, new)


def sub_once(text: str, pattern: str, new: str) -> str:
    """مثل [replace_once] لكن بتعبير نمطي، ويرفض إن لم يطابق مرة واحدة."""
    result, count = re.subn(pattern, new, text, flags=re.S)
    if count != 1:
        raise AssertionError(f"التعبير النمطي طابق {count} مرة (يجب مرة واحدة): {pattern[:70]}")
    return result


def block_bounds(text: str, anchor: str) -> tuple[int, int]:
    """حدود الكتلة المحصورة بأقواس بعد [anchor] — (البداية، ما بعد النهاية).

    **ولماذا هذا اللازم؟** لأن مفتاحاً واحداً قد يكون مسموحاً في **أكثر من
    دالة**: `'forcedSpectatorIds'` مذكور في `isSafeRoomOwnerUpdate` **و**
    `isSafeRoomGameManagerUpdate`. فالاستبدال بالنصّ وحده يجد موضعين فيرفضه
    [replace_once] — وقد رُفض فعلاً («الموضع ليس وحيداً (2 مرة)») فتوقّف
    المكذّب كلّه عند هذه الطفرة. والتقييد بالكتلة يجعل الموضع فريداً
    **بالمكان** لا بالنصّ، فيبقى صحيحاً مهما أُعيد ترتيب القائمة أو أُضيف
    مفتاح قبل المفتاح المستهدف — وهو الدرس نفسه الذي جاء [replace_once] لأجله.
    """
    start = text.find(anchor)
    if start < 0:
        raise AssertionError(f"مرساة الكتلة غير موجودة: {anchor[:70]}")
    # **القوس من المرساة نفسها لا بعدها.** المرساة تنتهي بـ`{`، فالبحث عن أول
    # `{` **بعد** نهايتها يتخطّى قوس الدالة ويقع على قوس داخلي — فيُعاد نطاق
    # داخلي، ويُقاس التكرار في المكان الخطأ (رُصد فعلاً: أبلغ عن موضعين داخل
    # الدالة وهما ليسا فيها). و`find` من [start] يلتقط قوس المرساة أولاً.
    brace = text.find("{", start)
    if brace < 0:
        raise AssertionError(f"لا قوس كتلة بعد المرساة: {anchor[:70]}")
    depth = 0
    for position in range(brace, len(text)):
        if text[position] == "{":
            depth += 1
        elif text[position] == "}":
            depth -= 1
            if depth == 0:
                return start, position + 1
    raise AssertionError(f"الكتلة غير محصورة: {anchor[:70]}")


def replace_in_block(text: str, anchor: str, old: str, new: str) -> str:
    """يستبدل داخل كتلة بعينها، ويشترط أن يكون الموضع فريداً **فيها**."""
    start, end = block_bounds(text, anchor)
    block = text[start:end]
    count = block.count(old)
    if count != 1:
        raise AssertionError(
            f"الموضع داخل {anchor.split('(')[0].strip()} موجود {count} مرة "
            f"(يجب مرة واحدة): {old.splitlines()[0][:70]}"
        )
    return text[:start] + block.replace(old, new, 1) + text[end:]


MUTATIONS = [
    (
        "تعطيل إصلاح `details` (إعادته إلى أربعة مفاتيح)",
        lambda s: replace_once(
            s,
            ".hasOnly(['id', 'type', 'memberId', 'memberDisplayName', 'details']) &&\n"
            "          request.resource.data.lastModerationEvent.id is string",
            ".hasOnly(['id', 'type', 'memberId', 'memberDisplayName']) &&\n"
            "          request.resource.data.lastModerationEvent.id is string",
        ),
        {
            "kick: memberKicked (details فارغة)",
            "ban: memberBanned",
            "spectator on: spectatorEnabled + forcedSpectatorIds",
            "spectator off: spectatorDisabled + forcedSpectatorIds",
            "transferOwnership: ownerId + forcedSpectatorIds",
            "updatePrivacy: private",
            "updatePrivacy: public",
            # **وحالة مدير المباريات تنتمي هنا بالضرورة.** حدثها يحمل
            # `details` كما يحمله كل حدث إشراف، فإسقاط المفتاح من `hasOnly`
            # يُسقطها مع البقية. وإدراجها ليس توسيعاً للتغطية بل تصحيح
            # لتوقّع ناقص — ولو تُركت لظهرت «تغطية مترابطة» وهي في الحقيقة
            # الحارس نفسه يعمل على حالة أخرى.
            "ALLOW: مدير المباريات يفرض المتفرج على عضو آخر",
        },
    ),
    (
        "تعطيل إصلاح `forcedSpectatorIds` (إزالته من قائمة الحقول المسموحة)",
        # **التقييد بالدالة لا بالنصّ.** المفتاح مسموح في **دالتين**
        # (`isSafeRoomOwnerUpdate` للمالك و`isSafeRoomGameManagerUpdate`
        # لمدير اللعبة)، فالنصّ وحده لم يعد فريداً ورفض [replace_once] الطفرة
        # («2 مرة») فتوقّف المكذّب كلّه عندها. والحالات المتوقّعة هنا **أفعال
        # مالك** (تشغيل/إطفاء المتفرجين · نقل الملكية)، فالطفرة تُقيَّد بكتلة
        # دالة المالك صراحةً: تبقى دقيقة مهما تغيّر ترتيب القائمة، ولا تُعطّل
        # مسار مدير اللعبة الذي لا علاقة له بالحالات المُختبَرة.
        #
        # **وسجلّ الدرس من قبل:** كان النصّ المستهدف «`'forcedSpectatorIds'`
        # ثم `]) &&`» — أي «آخر عنصر في القائمة». فلمّا أُضيف `'roomLogSeq'`
        # بعده صار آخر عنصر غيره، فطابقت الطفرة **صفر مرة** وأبلغ المكذّب عن
        # مشكلة في **الأداة** لا في القواعد. فالمرساة تعلّقت بسطر المفتاح
        # وفاصلته — ثم تكرّر المفتاح في دالة ثانية فسقطت من جديد.
        lambda s: replace_in_block(
            s,
            "function isSafeRoomOwnerUpdate(roomId) {",
            "          'forcedSpectatorIds',\n",
            "",
        ),
        {
            "spectator on: spectatorEnabled + forcedSpectatorIds",
            "spectator off: spectatorDisabled + forcedSpectatorIds",
            "transferOwnership: ownerId + forcedSpectatorIds",
        },
    ),
    (
        "تعطيل إصلاح قائمة الأنواع (إزالة الأنواع الثلاثة)",
        # **ولماذا لم تعد [replace_once] كافية هنا؟** كانت الأنواع الثلاثة
        # متجاورة، فكانت طفرة واحدة تحذفها. ثم أُدرج بينها `'joinRequestWithdrawn'`
        # مع شرحه، فانفصلت `'joinRequestKnocked'` عن الأخوين — والنصّ القديم
        # صار يطابق **صفر مرة**، فأبلغ المكذّب عن «طفرة غير صالحة» في **الأداة**
        # لا في القواعد. والحذف صار حذفين، كلٌّ منهما فريد **داخل الدالة**:
        # `'privacyMadePrivate'` يظهر أيضاً في `validRoomLogEvent` بترتيب آخر،
        # فالتقييد بالكتلة يمنع أن تُعطَّل القائمتان معاً (وهو الدرس نفسه
        # المسجَّل في [replace_in_block]).
        lambda s: replace_in_block(
            replace_in_block(
                s,
                "function validModerationEvent() {",
                "            'joinRequestKnocked',\n",
                "",
            ),
            "function validModerationEvent() {",
            "            'privacyMadePrivate',\n"
            "            'privacyMadePublic'\n",
            "",
        ),
        {"updatePrivacy: private", "updatePrivacy: public"},
    ),
    (
        "تعطيل قاعدة الدقّ (إزالتها من قائمة allow)",
        # الدالة صارت تأخذ `roomId` لأنها تسأل عن `isBannedFromRoom` و
        # `isBlockedByRoomOwner`، وكلاهما يحتاج مسار الغرفة. والنصّ القديم بلا
        # وسيط صار يطابق صفر مرة — فلا تُحدَّث المراسي وحدها بلا سبب، بل يُقرأ
        # التوقيع الحالي من القواعد ويُنسخ كما هو.
        lambda s: replace_once(s, "        isSelfKnockAnnouncementUpdate(roomId) ||\n", ""),
        # **وحالتان لا واحدة — وهذا ترابط حقيقي لا خلل أداة.** القاعدة نفسها
        # صارت تحمل نوعَي الحدث (`joinRequestKnocked` و`joinRequestWithdrawn`)
        # لأن `withdrawJoinRequest` تكتب السحب في معاملة الإلغاء نفسها. فإسقاط
        # القاعدة من `allow update` يُسقط البابين معاً بالضرورة: الدقّ والسحب
        # كلاهما يمرّ من هنا. ولو أبقينا حالة واحدة لكانت التغطية ناقصة عن
        # قصد — وهذا يُخفي أن القاعدة تحرس موضعين لا موضعاً.
        {
            "knock: joinRequestKnocked + details{name}",
            "knock: joinRequestWithdrawn باسم فارغ ⇒ مقبول",
        },
    ),
    (
        "تعطيل إصلاح رفع الصلاحية (إزالة قائمة حقول وثيقة المستخدم)",
        lambda s: sub_once(
            s,
            r"request\.resource\.data\.diff\(resource\.data\)\.affectedKeys\(\)"
            r"\.hasOnly\(\[\s*'email',.*?'updatedAt'\s*\]\) &&\s*",
            "",
        ),
        {"NEGATIVE: المستخدم لا يمنح نفسه role=admin"},
    ),
    (
        "تعطيل كتلة `adminDevices` (إزالتها كاملة ⇒ الحظر العام يبتلعها)",
        lambda s: replace_once(
            s,
            "    match /adminDevices/{fingerprint} {\n"
            "      allow get: if signedIn();\n"
            "      allow list: if isAdmin();\n"
            "      allow write: if isAdmin();\n"
            "    }\n",
            "",
        ),
        {
            "adminDevices: المسؤول يعتمد جهازه (إنشاء)",
            "adminDevices: المسؤول يحدّث اعتماداً قائماً",
            "adminDevices: المسؤول يلغي اعتماد جهاز",
            "adminDevices: مستخدم مسجَّل يفحص بصمة جهازه",
            "adminDevices: المسؤول يعدّد الأجهزة المصرّحة",
        },
    ),
    (
        "تضييق قراءة `adminDevices` إلى الإشراف (get: isAdmin بدل signedIn)",
        lambda s: replace_once(
            s,
            "      allow get: if signedIn();\n      allow list: if isAdmin();",
            "      allow get: if isAdmin();\n      allow list: if isAdmin();",
        ),
        {"adminDevices: مستخدم مسجَّل يفحص بصمة جهازه"},
    ),
    (
        "توسيع تعداد `adminDevices` لأي مسجَّل (list: signedIn بدل isAdmin)",
        lambda s: replace_once(
            s,
            "      allow get: if signedIn();\n      allow list: if isAdmin();",
            "      allow get: if signedIn();\n      allow list: if signedIn();",
        ),
        {"NEGATIVE: مستخدم عادي لا يعدّد الأجهزة المصرّحة"},
    ),
    (
        "تعطيل إصلاح `recentMessages` (إعادته خارج قائمة مفاتيح المحادثة)",
        lambda s: replace_once(
            s,
            "          'lastMessage', 'updatedAt', 'unreadFor', 'profiles', 'participants',\n"
            "          'recentMessages'\n",
            "          'lastMessage', 'updatedAt', 'unreadFor', 'profiles', 'participants'\n",
        ),
        {"conversations: رسالة نصية ثانية (+ recentMessages)"},
    ),
    (
        "تعطيل قيد حجم `recentMessages` (عنصران ← خمسة)",
        lambda s: replace_once(
            s,
            "request.resource.data.recentMessages.size() <= 2 &&",
            "request.resource.data.recentMessages.size() <= 5 &&",
        ),
        {"NEGATIVE: recentMessages بثلاثة عناصر يُرفض"},
    ),
    (
        "تعطيل قيد طول نصّ المعاينة (٣٠٠ ← ٣٠٠٠)",
        lambda s: replace_once(
            s,
            "request.resource.data.recentMessages[0].body.size() <= 300 &&",
            "request.resource.data.recentMessages[0].body.size() <= 3000 &&",
        ),
        {"NEGATIVE: نص معاينة يتجاوز ٣٠٠ حرف يُرفض"},
    ),
    (
        "تضييق حدّ طول الرسالة (٣٠٠ ← ٢٠٠ حرفاً)",
        lambda s: replace_once(
            s,
            "request.resource.data.lastMessage is string && request.resource.data.lastMessage.size() <= 300",
            "request.resource.data.lastMessage is string && request.resource.data.lastMessage.size() <= 200",
        ),
        {"conversations: رسالة عربية بطول ٣٠٠ حرف"},
    ),
    (
        "تعطيل إصلاح بصمة الجهاز (إخراجها من قائمة حقول المستخدم)",
        # **المرساة تحدَّثت ٢٠٢٦-٠٩-٢٦.** كانت كتلة ثلاثة أسطر تفترض أن
        # `'deviceFingerprint'` يأتي مباشرةً بعد `'roomJoinPrivacy'`، ثم أُدخل
        # `'invisibleMode'` بينهما في `firestore.rules` فصار الزرع يجد **٠ مرّة**
        # وصارت هذه الحالة **بلا سنّ** بلا أن يشتكي شيء. والقاعدة التي وُلدت من
        # ذلك: مرساة الزرع تُبنى على **السطر المستهدف وحده** لا على جواره، لأن
        # الجوار يتغيّر بإضافة حقل مشروع.
        # **المرساة على السطر المستهدف وحده (٢٠٢٦-١١-٠١):** الجوار تغيّر
        # مرّة أخرى — أُدخل `'activeRoomId'` بين `'deviceFingerprint'` و
        # `'updatedAt'`، فعاد الزرع يجد ٠ مرّة. والدرس نفسه يتكرّر: كل مرساة
        # تُبنى على سطرين متجاورين تسقط عند أول حقل جديد. وهذه تُزيل السطر
        # وحده؛ وسطر قائمة الإنشاء يحمل مسافة بادئة مختلفة (١٠ لا ١٢) فلا
        # تتأثّر — وهو مقصود: الطفرة تعطّل **التحديث** لا الإنشاء.
        lambda s: replace_once(
            s,
            "            'deviceFingerprint',\n",
            "",
        ),
        {
            "users: تسجيل بصمة الجهاز (حقل واحد)",
            "users: حفظ الملف كاملاً مع البصمة",
        },
    ),
    (
        "تعطيل قيد نوع/طول بصمة الجهاز",
        lambda s: replace_once(
            s,
            "          (!request.resource.data.keys().hasAll(['deviceFingerprint']) ||\n"
            "            (request.resource.data.deviceFingerprint is string &&\n"
            "              request.resource.data.deviceFingerprint.size() > 0 &&\n"
            "              request.resource.data.deviceFingerprint.size() <= 100)) &&\n",
            "",
        ),
        {
            "NEGATIVE: بصمة بنوع غير نصّي تُرفض",
            "NEGATIVE: بصمة أطول من ١٠٠ حرف تُرفض",
            "NEGATIVE: بصمة فارغة تُرفض",
        },
    ),
    (
        "تعطيل قراءة `bannedDevices` بلا مصادقة (get: signedIn)",
        lambda s: replace_once(
            s,
            "    match /bannedDevices/{fingerprint} {\n      allow get: if true;\n",
            "    match /bannedDevices/{fingerprint} {\n      allow get: if signedIn();\n",
        ),
        {"bannedDevices: العميل يقرأ بصمة جهازه بلا تسجيل دخول"},
    ),
    (
        "تعطيل منع الكتابة في `bannedDevices` (write: isAdmin)",
        lambda s: replace_once(
            s,
            "      allow write: if false;\n    }",
            "      allow write: if isAdmin();\n    }",
        ),
        {"NEGATIVE: ولا المسؤول يكتب في قائمة الحظر"},
    ),
    (
        "تعطيل كتلة `bannedDevices` كاملة (إزالتها ⇒ الحظر العام يبتلعها)",
        lambda s: replace_once(
            s,
            "    match /bannedDevices/{fingerprint} {\n"
            "      allow get: if true;\n"
            "      allow list: if isAdmin();\n"
            "      allow write: if false;\n"
            "    }\n",
            "",
        ),
        {
            "bannedDevices: العميل يقرأ بصمة جهازه بلا تسجيل دخول",
            "bannedDevices: العميل يقرأ بصمة جهازه وهو مسجَّل",
            "bannedDevices: المسؤول يعدّد الأجهزة المحظورة",
        },
    ),
    # ── سجل الغرفة: عطلان مختلفان تماماً، أحدهما صامت محض ────────────────
    # (١) **إسقاط تثبيت نوع `occurredAt`.** هذا هو العطل الذي أعمى الميزة
    #     كلها بلا أثر مرئي: المحرّك يفسّر RFC3339 `timestamp`، فكان شرط
    #     `is string` يكذب على **كل** حدث ⇒ رفض صامت للسجل كله (لا
    #     `permission-denied` في أي سجل خادمي)، والسجل يظهر فارغاً أبداً.
    #
    #     **والطفرة تُسقط التثبيت ولا تُعيد `is string`:** إعادة الشرط
    #     القديم تُحمرّ **كل** حالات السجل (وهو صحيح، لكنه يُشوّش الصورة)،
    #     والمقصود هنا إثبات أن **الحالة السلبية** للوقت غير القابل للتحويل
    #     هي التي تحرس العودة إلى العطل. فبحذف تثبيت النوع تُقبل تلك
    #     الحالة ⇒ يُكشف العطل بمَخرج واحد لا بستة عشر.
    (
        "سجل الغرفة: إسقاط تثبيت نوع `occurredAt` (وقت غير قابل للتحويل)",
        lambda s: replace_once(
            s,
            "        (\n"
            "          (request.resource.data.occurredAt is timestamp &&\n"
            "            request.resource.data.occurredAt is int == false) ||\n"
            "          (request.resource.data.occurredAt is string &&\n"
            "            request.resource.data.occurredAt.matches('^[0-9]{4}-[0-9]{2}-[0-9]{2}T.*'))\n"
            "        ) &&\n",
            "",
        ),
        {"NEGATIVE: وقت سجل غير قابل للتحويل يُرفض"},
    ),
    # (٢) **إسقاط `roomLogSeq` من مسار المالك**: يُفشل **الفعل نفسه** (الطرد
    #     والكتم ونقل الملكية)، لا السجل وحده — لأن الحدث يُكتب في المعاملة
    #     الإشرافية نفسها فترفض المعاملة كلها لحقل غير مسموح. وهو نفس صنف
    #     العطل الذي سبّبه غياب `forcedSpectatorIds` من قبل.
    #
    #     **والحالة السلبية («العدّاد لا يُكتب صفراً») لا تحمرّ عمداً:** هي
    #     تتوقّع رفضاً، وبعد إسقاط المفتاح يُرفض الحقل لأن **اسمه غير مسموح**
    #     لا لأن قيمته صفر — فالرفض باقٍ لكن الحارس المُختبَر سقط. ولذلك لا
    #     تُدرَج في المتوقّع: إدراجها كان ادّعاءً أن الحارس هو ما يمنع، وهو
    #     غير صحيح. (وقد أُثبت ذلك بتشغيل الملف المطفَّر وقراءة أحمرّه.)
    (
        "سجل الغرفة: إسقاط `roomLogSeq` من كتابة المالك",
        lambda s: replace_once(
            s,
            "          'roomLogSeq'\n",
            "",
        ),
        {"roomLogSeq: المالك يكتب العدّاد مع الطرد"},
    ),
    # (٣) **إسقاط `roomLogSeq` من مسار العضو**: يمسّ التبويب **الافتراضي**
    #     وحده (الانضمام والمغادرة) — ولذلك حالة منفصلة عن مسار المالك: لو
    #     اكتُفي بحالة المالك لبدا الانضمام سليماً والسجل فارغاً من أعضائه.
    (
        "سجل الغرفة: إسقاط `roomLogSeq` من مسار العضو",
        lambda s: replace_once(
            s,
            "hasOnly(['memberCount', 'roomLogSeq', 'updatedAt'])" " &&\n",
            "hasOnly(['memberCount', 'updatedAt'])" " &&\n",
        ),
        {
            "roomLogSeq: عضو يكتب العدّاد مع الانضمام",
            "roomLogSeq: عضو يكتب العدّاد مع المغادرة",
        },
    ),
    # (٤) **إسقاط حارس «حدث الاتصال كتبه صاحبه»**: بلا الحارس يستطيع أي عضو
    #     أن ينتحل انقطاع غيره أو عودته، فيصير السجل شاهداً قابلاً للتزوير.
    #
    #     **والطفرة تُسقط شرطَي النوع معاً** (الفقدان والاستعادة) لأنهما في
    #     تعبير واحد؛ وإسقاط أحدهما وحده يحتاج إعادة كتابة القائمة لا حذفاً.
    #     والحالة السالبة وحدها هي ما يجب أن يحمرّ: الموجبان (كتبتُ عن نفسي)
    #     يمرّان قبل الإسقاط وبعده — فلا يُدرَجان، وإدراجهما ادّعاءٌ بأن الحارس
    #     يحرس شيئاً لا يحرسه.
    #
    #     **وتغيّر شكل الحارس فتغيّرت الطفرة.** كان شرطاً واحداً على النوع
    #     (`type != memberConnectionLost && type != memberConnectionRestored ||
    #     targetId == uid`). وصار الحارس **قسمة كاتبين**: المالك أو المشرف، أو
    #     العضو عن نفسه — والعضو عن نفسه يعني `actorId == uid` **و**
    #     `targetId in ['', uid]`. فإسقاط أحد الشرطين وحده لا يفتح الباب:
    #     الحالة السالبة تحمل `actorId` للمالك و`targetId` لعضو آخر، فيسقطها
    #     الشرط الباقي — وتبقى محميّة بالصدفة، فيبدو المكذّب أخضر وهو لم يجرّب
    #     شيئاً. فتُسقط الطفرة **الشرطين معاً**، وهو ما يعادل الحارس القديم
    #     بالضبط: «من كتب الحدث لا يلزم أن يكون صاحبه».
    (
        "سجل الغرفة: إسقاط حارس «كاتب حدث الاتصال هو صاحبه»",
        lambda s: replace_once(
            s,
            "            request.resource.data.actorId == request.auth.uid &&\n"
            "            (request.resource.data.targetId == '' ||\n"
            "              request.resource.data.targetId == request.auth.uid)\n",
            "            true\n",
        ),
        {"NEGATIVE: لا يكتب عضو حدث اتصال عن غيره"},
    ),
    # ── مدّة الحظر ────────────────────────────────────────────────────────
    (
        "الحظر: إسقاط حدّ الـ٣٠ يوماً (حظر «شهر» يصير سنة)",
        lambda s: replace_once(
            s,
            "request.resource.data.blockExpiresAt <= request.time + duration.value(30, 'd')",
            "request.resource.data.blockExpiresAt <= request.time + duration.value(365, 'd')",
        ),
        {
            "NEGATIVE: لحظة انتهاء بعد ٣١ يوماً ⇒ مرفوضة",
            "NEGATIVE: حظر سنة كاملة ⇒ مرفوضة",
        },
    ),
    (
        "الحظر: إسقاط قائمة المدّات (أي نصّ يُقبل)",
        # **وحالتان لا واحدة — وهذا ترابط حقيقي لا خلل أداة:** قائمة المدّات
        # هي الحارس المشترك بين «قيمة غريبة» و«دائم مع لحظة». فإسقاطها يفتح
        # البابين معاً بالضرورة. ولو أدخلنا حالة واحدة فقط لكانت التغطية
        # ناقصة عن قصد — وهذا يُخفي أن الحارس يحرس موضعين.
        lambda s: replace_once(
            s,
            "request.resource.data.blockDuration in ['day', 'week', 'month'] &&",
            "",
        ),
        {
            "NEGATIVE: مدّة غريبة (forever) ⇒ مرفوضة",
            "NEGATIVE: 'permanent' مع لحظة انتهاء ⇒ مرفوضة",
        },
    ),
    (
        "الحظر: إسقاط `hasAll(['blockDuration'])` (خطأ تنفيذ لا منع)",
        # **هذه الطفرة تحديداً تكشف الفرق بين «مُنع» و«تعطّل»:** بحذف حارس
        # الوجود يقرأ المحرّك `blockDuration` على وثيقة بلا هذا المفتاح فيخطئ
        # («Property blockDuration is undefined»). والمحرّك يُنفّذ الخطأ
        # كرفض — فتبدو الحالة محميّة وهي لم تُقيَّم أصلاً. ولا تكشفها إلا
        # الأداة التي تفرّق `error_signature` عن المنع.
        lambda s: replace_once(
            s,
            "              request.resource.data.keys().hasAll(['blockDuration']) &&\n",
            "",
        ),
        {"NEGATIVE: لحظة انتهاء بلا مدّة ⇒ مرفوضة"},
    ),
    (
        "الحظر: إسقاط شرط النوع `is timestamp` (خطأ تنفيذ لا منع)",
        lambda s: replace_once(
            s,
            "request.resource.data.blockExpiresAt is timestamp &&\n",
            "",
        ),
        {"NEGATIVE: لحظة انتهاء بنوع غير نصّي ⇒ مرفوضة"},
    ),
    (
        "الحظر: السماح بالدائم مع لحظة انتهاء (دائم متنكّر بمدّة)",
        # **والطفرة إضافة لا حذف:** «الدائم مع لحظة» يمرّ من قائمة المدّات
        # لأن `permanent` ليست فيها فيُرفض أصلاً — فالموضع هو الحارس كله.
        # وبإضافتها إلى القائمة المسموحة يصير دائمٌ له لحظة انتهاء مقبولاً،
        # وهو تناقض: المِكنسة ستحذفه عند تلك اللحظة، فهو ليس دائماً.
        lambda s: replace_once(
            s,
            "request.resource.data.blockDuration in ['day', 'week', 'month'] &&",
            "request.resource.data.blockDuration in ['day', 'week', 'month', 'permanent'] &&",
        ),
        {"NEGATIVE: 'permanent' مع لحظة انتهاء ⇒ مرفوضة"},
    ),
    (
        "الحظر: إسقاط شرط `> request.time` (يُقبل حظر ميت من لحظته)",
        lambda s: replace_once(
            s,
            "request.resource.data.blockExpiresAt > request.time &&\n",
            "",
        ),
        {"NEGATIVE: لحظة انتهاء في الماضي ⇒ مرفوضة (حظر ميت من لحظته)"},
    ),
    (
        "الحظر: إسقاط حماية الحذف (غريب يحذف حظر غيره)",
        lambda s: replace_once(
            s,
            "        allow delete: if signedIn() && request.auth.uid == userId;\n"
            "        allow update: if false;",
            "        allow delete: if signedIn();\n"
            "        allow update: if false;",
        ),
        {"NEGATIVE: غريب يحذف حظراً من قائمة غيره ⇒ مرفوض"},
    ),
    # ══════════════════════════════════════════════════════════════════════
    #  إصلاحات جلسة تدقيق الغرف (٢٠٢٦-١٠-٣١) — كل واحدة هنا لأن الحالات التي
    #  تغطّيها **لم تكن موجودة** قبلها، فكانت القواعد محميّة بلا شاهد.
    #  والقياس هو الحكم: كل طفرة أُضيفت بعد أن أحمرّت **هذه الحالات وحدها**
    #  على نسخة مُطفَّرة، لا بعد أن ظنّنا أنها ستحمرّ.
    # ══════════════════════════════════════════════════════════════════════
    (
        "المغادرة: إسقاط شرط `exists` (غير عضو يُنقص العدّاد درجةً كل طلب)",
        # **ولماذا لا تكفي حالة التصفير المباشر؟** لأنها تكتب ٣ ← ٠، وهي ليست
        # «نقصاناً واحداً» فيسقطها شرط المقدار ولو غاب `exists`. فالثغرة تحتاج
        # نزولاً متدرّجاً: ٣ ← ٢ ← ١ ← ٠. وهذا ما تُثبته الحالة المضافة.
        lambda s: replace_once(
            s,
            "            exists(/databases/$(database)/documents/rooms/$(roomId)/members/$(request.auth.uid)) &&\n"
            "            !existsAfter(/databases/$(database)/documents/rooms/$(roomId)/members/$(request.auth.uid)) &&\n",
            "            !existsAfter(/databases/$(database)/documents/rooms/$(roomId)/members/$(request.auth.uid)) &&\n",
        ),
        {"NEGATIVE: غير عضو لا يُنقص memberCount (المغادرة ليست للغرباء)"},
    ),
    (
        "الانضمام: إسقاط شرط `!exists` (عضو حالي يضخّم العدّاد)",
        lambda s: replace_once(
            s,
            "            !exists(/databases/$(database)/documents/rooms/$(roomId)/members/$(request.auth.uid)) &&\n"
            "            existsAfter(/databases/$(database)/documents/rooms/$(roomId)/members/$(request.auth.uid)) &&\n",
            "            existsAfter(/databases/$(database)/documents/rooms/$(roomId)/members/$(request.auth.uid)) &&\n",
        ),
        {"NEGATIVE: عضو حالي لا يزيد memberCount (كان يضخّم العدّاد)"},
    ),
    (
        "حذف الغرفة: إرجاع الشرط إلى `memberCount == 0` (عدّاد يكتبه العميل)",
        # **الفرق بين الحالتين هو جوهر الإصلاح:** حالة الحذف السابقة غرفتها
        # عدّادها ٣، فلا يتغيّر حكمها بإرجاع الشرط القديم. والحالة المضافة
        # غرفتها عدّادها صفر ومالكها حاضر — وهي بالضبط ما كان يُحذف.
        lambda s: replace_once(
            s,
            "          !exists(/databases/$(database)/documents/rooms/$(roomId)/members/$(get(/databases/$(database)/documents/rooms/$(roomId)).data.ownerId))\n",
            "          get(/databases/$(database)/documents/rooms/$(roomId)).data.memberCount == 0\n",
        ),
        {"NEGATIVE: عدّاد صفري ومالك حاضر ⇒ لا حذف لغريب"},
    ),
    (
        "مدير المباريات: إسقاط حصر الدور (يرقّي نفسه إلى owner)",
        lambda s: replace_once(
            s,
            "            request.resource.data.role in ['member', 'listener']\n",
            "            true\n",
        ),
        {"NEGATIVE: مدير المباريات لا يرقّي نفسه إلى owner"},
    ),
    (
        "مدير المباريات: إسقاط حماية وثيقة المالك (يجرّده أو يعدّلها)",
        lambda s: replace_once(
            s,
            "            memberId != get(/databases/$(database)/documents/rooms/$(roomId)).data.ownerId &&\n",
            "",
        ),
        {"NEGATIVE: مدير المباريات لا يعدّل وثيقة المالك"},
    ),
    (
        "صوت الهاتف: إسقاط القاعدة من قائمة allow (يعود مقصوراً على المالك)",
        # **وحالتان لا واحدة:** القاعدة نفسها تحمل الفرعين — الطلب من العضو،
        # وإيقاف المشاركة من صاحبها. فإسقاطها يُسقط الاثنين بالضرورة.
        lambda s: replace_once(s, "        isSafeMemberPhoneAudioUpdate(roomId) ||\n", ""),
        {
            "phoneAudio: عضو يطلب مشاركة صوت هاتفه",
            "phoneAudio: المصرّح له يوقف مشاركته بنفسه",
        },
    ),
    (
        "طلبات الدخول: السماح بحالة `approved` من الداقّ (يوافق على نفسه)",
        lambda s: replace_once(
            s,
            "request.resource.data.status in ['pending', 'cancelled']",
            "request.resource.data.status in ['pending', 'cancelled', 'approved']",
        ),
        {"NEGATIVE: الداقّ لا يوافق على طلبه بنفسه"},
    ),
    # ══════════════════════════════════════════════════════════════════════
    #  الجولة التكميلية: مدير المباريات على وثيقة الغرفة.
    #  والطفرتان تُسقطان القيدين الجديدين منفصلين، لأن كلاً منهما يحرس ثغرة
    #  مختلفة: من يُدرَج في القائمة، وما يُكتب في الحدث.
    # ══════════════════════════════════════════════════════════════════════
    (
        "مدير المباريات: السماح بإدراج المالك في قائمة المتفرجين",
        lambda s: replace_once(
            s,
            "            !(resource.data.ownerId in request.resource.data.forcedSpectatorIds))) &&\n",
            "            true)) &&\n",
        ),
        {"NEGATIVE: مدير المباريات لا يُقعد المالك متفرجاً"},
    ),
    (
        "مدير المباريات: إسقاط حصر نوع حدث الإشراف (يكتب «حُظر فلان»)",
        lambda s: replace_once(
            s,
            "        (!changed.hasAny(['lastModerationEvent']) ||\n"
            "          (request.resource.data.lastModerationEvent.type in ['spectatorEnabled', 'spectatorDisabled'] &&\n"
            "            request.resource.data.lastModerationEvent.memberId != resource.data.ownerId));\n",
            "        true;\n",
        ),
        {"NEGATIVE: مدير المباريات لا يزوّر حدث حظر على وثيقة الغرفة"},
    ),
    # ── حدود التذكرة: طرفان يُكذَّبان منفصلين ────────────────────────────
    #
    # **ولماذا طفرتان لا واحدة:** الحدّ الأدنى والسقف يحرسان عطلين مختلفين.
    # إسقاط الأدنى يجعل تذكرة من أربعة حروف تمرّ (فتبدو «ناجحة» بلا معنى)،
    # ورفع السقف يجعل تذكرة بعشرة آلاف حرف تمرّ (فتُثقل كل قراءة). ولو
    # اختبرنا واحداً لكذب الآخر.
    (
        "التذاكر: إسقاط الحدّ الأدنى لوصف التذكرة",
        lambda s: replace_once(
            s,
            "        request.resource.data.description.size() >= 20 &&\n",
            "        true &&\n",
        ),
        {"supportTickets: وصف بأربعة حروف يُرفض"},
    ),
    (
        "التذاكر: إسقاط سقف وصف التذكرة",
        lambda s: replace_once(
            s,
            "        request.resource.data.description.size() <= 6000 &&\n",
            "        true &&\n",
        ),
        {"supportTickets: وصف ٦١٠٠ حرف يُرفض — فوق سقف القاعدة"},
    ),
    # ── رفع الصلاحية عند الإنشاء ─────────────────────────────────────────
    #
    # **`hasAny` لا `hasOnly`:** القائمة نفسها تبقى، فيمرّ كل حقل شرعي —
    # لكن `hasAny` تسأل «هل فيه حقل من القائمة؟» لا «هل كله منها؟». فتصير
    # كل وثيقة تحمل `email` مقبولةً ولو حملت `role: 'admin'` معها. وهذا هو
    # العطل الأصلي بالضبط: باب بلا قيد على **مجموع** المفاتيح.
    (
        "تعطيل قائمة حقول الإنشاء (hasOnly ⇒ hasAny)",
        lambda s: replace_once(
            s,
            # **المرساة على سطر `allow create` نفسه:** المسافة البادئة
            # وحدها غير كافية — المقطع نفسه يتكرّر في ثلاث كتل أخرى.
            "      allow create: if signedIn() && request.auth.uid == userId &&\n"
            "        request.resource.data.keys().hasOnly([",
            "      allow create: if signedIn() && request.auth.uid == userId &&\n"
            "        request.resource.data.keys().hasAny([",
        ),
        {
            "NEGATIVE: الإنشاء بـrole=admin مرفوض (رفع صلاحية)",
            "NEGATIVE: الإنشاء بحقل إشراف آخر مرفوض",
        },
    ),
    # ── استيلاء المحظور على حظر خصمه ─────────────────────────────────────
    (
        "تعطيل شرط «محظورة بيد غيرك» في فرع الحظر",
        lambda s: replace_once(
            s,
            "            (!resource.data.keys().hasAll(['blockedBy']) ||\n"
            "              resource.data.blockedBy == null ||\n"
            "              resource.data.blockedBy == request.auth.uid)) ||",
            "            true) ||",
        ),
        {
            # **والثانية لا تنتمي هنا — وهذا قياس لا رأي:** المحرّك يقيّم
            # كل حالة على الوثيقة **المخزَّنة** قبلها. والخطوة الثانية من
            # الهجوم لا تصير ممكنة إلا بعد أن تُثبَّت الأولى فعلاً
            # (`blockedBy` يصير اسم المحظور)، فيقرأ فرع `rejected` حقلَه
            # الجديد. وبلا التثبيت تبقى الثانية DENY حتى مع الطفرة — فرُفعت
            # من التوقّع، وبقيت حالةً قائمة تحرس الشرط الثاني وحده.
            "NEGATIVE: المحظور لا يستولي على حقل blockedBy",
        },
    ),
]


def main() -> int:
    original = RULES.read_text(encoding="utf-8")

    print("── خط الأساس: القواعد المعدّلة (المتوقّع: لا فشل) " + "─" * 12)
    try:
        _, baseline_failed = run_harness(RULES)
    except HarnessDidNotRun as error:
        print(f"  [FAIL] خط الأساس لم يُختبر: {error}")
        return 1
    if baseline_failed:
        print(f"  [FAIL] خط الأساس ليس أخضر: {baseline_failed}")
        return 1
    print("  [OK]   لا فشل — الأساس سليم")

    problems = 0
    for label, mutate, expected in MUTATIONS:
        try:
            mutated = mutate(original)
        except AssertionError as error:
            # طفرة غير دقيقة (النصّ المستهدف غير فريد) تُوقف الفحص: لو مرّت
            # لعطّلت أكثر مما تقصد، فتُنسب الحالات الحمراء إلى الإصلاح خطأً.
            print(f"\n  [FAIL] {label}\n           ↳ طفرة غير صالحة: {error}")
            problems += 1
            continue
        if mutated == original:
            print(f"\n  [FAIL] {label}\n           ↳ الطفرة لم تُطبَّق (النصّ المستهدف تغيّر؟)")
            problems += 1
            continue

        TMP.write_text(mutated, encoding="utf-8")
        try:
            _, failed = run_harness(TMP)
        except HarnessDidNotRun as error:
            # لا نُكمل: كل النتائج التالية ستكون «صفر فشل» كذباً.
            print(f"\n  [FAIL] {label}\n           ↳ تعذّر التقييم: {error}")
            if TMP.exists():
                TMP.unlink()
            return 1

        print(f"\n── {label} " + "─" * 12)
        print(f"  المتوقّع أن يفشل: {len(expected)} حالة")
        print(f"  ما فشل فعلاً    : {len(failed)} حالة")

        missing = expected - set(failed)
        extra = set(failed) - expected
        if missing:
            print(f"  [FAIL] حالات لم تحمرّ مع أنها تغطّي الإصلاح: {sorted(missing)}")
            problems += 1
        if extra:
            print(f"  [FAIL] حالات احمرّت بلا علاقة بالإصلاح (تغطية مترابطة): {sorted(extra)}")
            problems += 1
        if not missing and not extra:
            print("  [OK]   الاحمرار مطابق تماماً للإصلاح المعطَّل")

    if TMP.exists():
        TMP.unlink()

    # التحقّق من أن الملف الحقيقي لم يُمَسّ.
    if RULES.read_text(encoding="utf-8") != original:
        print("\n  [FAIL] `firestore.rules` تغيّر أثناء التكذيب!")
        return 1

    print("\n" + "═" * 62)
    print(f"  نتيجة التكذيب: {'نجح — كل إصلاح له تغطية حقيقية' if not problems else f'{problems} مشكلة'}")
    print("═" * 62)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
