#!/usr/bin/env bash
#
# يشغّل مجموعة اختبارات Worker ملفاً ملفاً، بمهلة زمنية لكل ملف.
#
# لماذا لا نستدعي `npm run test:worker` مباشرة؟
# بعض اختبارات الألعاب تُسلّح مؤقتات حقيقية في حلقة أحداث Node (مهل دور البوت
# والبشري). فإذا نسي اختبار إلغاءها، تنتظر العملية انتهاء أطول مؤقّت — أو لا
# تنتهي أبداً إن كانت الحلقة تُعيد التسليح. النتيجة: توقّف صامت بلا أي رسالة،
# ويصعب تحديد الملف المسؤول لأن كل الملفات تعمل داخل أمر واحد.
#
# هذا السكربت يفصل كل ملف، ويقتله إن تجاوز المدة، ويطبع اسمه بوضوح.
#
# الاستخدام:
#   bash tool/run_worker_tests_with_timeout.sh [المهلة_بالثواني]
#
# القيمة الافتراضية للمهلة 120 ثانية — أوسع من أبطأ ملف (نحو 24 ثانية) بهامش
# كبير، فلا يقتل عملاً مشروعاً، لكنه يمنع انتظاراً لا نهائياً.

set -uo pipefail

TIMEOUT_SECONDS="${1:-120}"
FAILED=0
KILLED=0
PASSED=0
SKIPPED=0

# ─────────────────────────────────────────────────────────────────────────────
# جذر Worker — يُحسب من موقع السكربت نفسه، لا من مجلد العمل الحالي.
#
# **العطل الذي أمسكته هذه الأسطر:** كانت المسارات نسبية (`test/…`)، فتتبع
# **مجلد العمل الحالي**. وهذا السكربت يُستدعى من مكانين مختلفين:
#   • من `agora_token_worker/` ⇒ تعمل المسارات.
#   • من **جذر المستودع** ⇒ يفشل اختبار وجود كل ملف، فيُتجاوَز **بصمت**، ثم
#     يطبع السكربت «كل اختبارات Worker ناجحة» — **وهو لم يُشغّل اختباراً واحداً**.
#
# فصار **نجاحاً كاذباً**: الفشل الصاخب (`exit 127`) تحوّل إلى نجاح صامت، وهو
# أسوأ منه. و`BASH_SOURCE` هو ما يجعل الحساب صحيحاً في الحالتين معاً.
#
# (أول ما ظهر هذا العطل كان في CI حين كان قائماً. وهو اليوم يهمّ مباشرةً لأن
#  السكربت يُشغَّل يدوياً من أي مجلد.)
# ─────────────────────────────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKER_DIR="$(cd "$SCRIPT_DIR/../agora_token_worker" && pwd)"

# نفس ترتيب ملفات `test:worker` في package.json، حتى يبقى التشغيلان متطابقين.
# **وهذه القائمة تُفحَص آلياً ضدّ `package.json` بعد ثوانٍ من هنا** (بوابة
# التطابق) — فلا تكفي إرادةٌ بتوحيدهما، بل بوابة تُفشل التشغيل إن تباعدتا.
TEST_FILES=(
  test/password_attempt_limit_test.mjs
  test/knock_open_door_test.mjs
  test/room_invitation_accept_test.mjs
  src/goalball_tempo.test.js
  test/goalball_defense_test.mjs
  test/goalball_bot_timing_test.mjs
  test/goalball_deadline_eviction_test.mjs
  test/ninety_nine_rules_test.mjs
  test/ninety_nine_turn_deadline_test.mjs
  test/goalball_bot_test.mjs
  test/goalball_lifecycle_test.mjs
  test/goalball_orientation_test.mjs
  test/goalball_team_mode_test.mjs
  test/user_directory_presence_test.mjs
  test/user_directory_room_summary_test.mjs
  test/application_presence_room_test.mjs
  test/room_presence_timeline_test.mjs
  test/support_ticket_delivery_test.mjs
  test/user_directory_search_test.mjs
  test/password_room_privacy_event_test.mjs
  test/moderation_outcome_test.mjs
  test/moderation_guards_contract_test.mjs
  test/block_duration_expiry_test.mjs
  test/conversation_cleanup_test.mjs
  test/conversation_delete_flow_test.mjs
  test/app_status_contract_test.mjs
  test/account_deletion_contract_test.mjs
  test/account_deletion_cleanup_test.mjs
  test/banned_owner_exit_test.mjs
  test/voice_messages_delete_test.mjs
  test/imported_game_binding_test.mjs
)

# ─────────────────────────────────────────────────────────────────────────────
# **بوابة التطابق بين القائمتين — العطل الذي أمسكته هذه الأسطر:**
#
# القائمة أعلاه يدوية، و`package.json` يحمل قائمة ثانية لنفس الغرض. وقد
# **تباعدتا فعلاً**: كانت هنا ١٢ ملفاً وهناك ٢١، فتسعة ملفات اختبار — البحث في
# الدليل، ملخّص الغرفة، خط زمن الحضور، الإشراف، مدة الحظر، خصوصية كلمة المرور،
# إشعارات الدعم، تنظيف المحادثات وحذفها — **لم تُشغَّل قطّ**. وكان يُقال عن
# الفحوص إنها ناجحة وهي لا تُجرَّب. والتعليق كان **يدّعي** التطابق، فلم يراجع
# أحد قائمةً يظنّها موثّقة.
#
# وهذا هو **نفس صنف العطل** الذي أُصلح أعلاه في حساب `WORKER_DIR` — «نجاح
# كاذب» — لكنه عاد من باب آخر: لم يكن صفراً مُنفَّذاً بل **قائمة ناقصة**. ولأن
# الدرس أن النيّة لا تكفي، فالحكم هنا آليّ: أي اختلاف في المجموعة (ملف ناقص أو
# زائد) يُفشل التشغيل **فوراً وقبل تشغيل أي اختبار**، برسالة تسمّي الملفات.
# ─────────────────────────────────────────────────────────────────────────────
if [ -f "$WORKER_DIR/package.json" ] && command -v node >/dev/null 2>&1; then
  # `cd` إلى مجلد Worker ثم قراءة `package.json` باسم نسبي: تمرير مسار
  # `$WORKER_DIR` مباشرةً إلى node يفشل على Windows لأن bash يعطيه `/c/...`
  # وnode (وهو برنامج Windows) يقرأه `C:\c\...`. والاسم النسبي يعمل في
  # النظامين معاً.
  PARITY_FILES="$(cd "$WORKER_DIR" && node -e '
    const fs = require("fs");
    const pkg = JSON.parse(fs.readFileSync("package.json", "utf8"));
    const script = (pkg.scripts || {})["test:worker"] || "";
    const files = [...script.matchAll(/(?:^|&& )node (?:--test )?([^ ]+\.m?js)/g)]
      .map((match) => match[1]);
    process.stdout.write(files.join("\n"));
  ')"
  PARITY_STATUS=$?

  # **التمييز بين «قائمة فارغة» و«استخراج فشل» هو كل الفرق:** لو مرّ الفشل
  # بصمت لصار كل ملف «زائداً هنا» — اتهامٌ كاذب للقائمة السليمة، وهو أسوأ من
  # عدم الفحص. وفحص لا يقرأ مرجعه فحصٌ أعمى، لا فحص ناجح.
  if [ "$PARITY_STATUS" -ne 0 ] || [ -z "$PARITY_FILES" ]; then
    echo "❌ تعذّر استخراج قائمة test:worker من package.json (رمز $PARITY_STATUS)."
    echo "   لا تُتابَع الفحوص بمرجع مفقود — النتيجة ستصف غير الواقع."
    exit 1
  fi

  MISSING_HERE=""
  while IFS= read -r file; do
    [ -z "$file" ] && continue
    printf '%s\n' "${TEST_FILES[@]}" | grep -qxF "$file" || MISSING_HERE="$MISSING_HERE $file"
  done <<< "$PARITY_FILES"

  EXTRA_HERE=""
  for file in "${TEST_FILES[@]}"; do
    printf '%s\n' "$PARITY_FILES" | grep -qxF "$file" || EXTRA_HERE="$EXTRA_HERE $file"
  done

  if [ -n "$MISSING_HERE" ] || [ -n "$EXTRA_HERE" ]; then
    echo "❌ قائمة TEST_FILES تباعدت عن test:worker في package.json."
    [ -n "$MISSING_HERE" ] && echo "   في package.json ولا يُشغَّل هنا:$MISSING_HERE"
    [ -n "$EXTRA_HERE" ] && echo "   يُشغَّل هنا وليس في package.json:$EXTRA_HERE"
    echo "   وحّد القائمتين قبل المتابعة — وإلا فالفحص يغطّي أقلّ ممّا يظنّ."
    exit 1
  fi

  echo "✅ تطابق القائمتين مع package.json (${#TEST_FILES[@]} ملفاً)."
fi

echo "================================================================"
echo "مجموعة اختبارات Worker — ${#TEST_FILES[@]} ملفاً، مهلة ${TIMEOUT_SECONDS}s لكل ملف"
echo "مجلد Worker: $WORKER_DIR"
echo "================================================================"

for file in "${TEST_FILES[@]}"; do
  if [ ! -f "$WORKER_DIR/$file" ]; then
    echo "⏭️  متجاوَز (غير موجود): $file"
    SKIPPED=$((SKIPPED + 1))
    continue
  fi

  start=$(date +%s)
  # `cd` إلى مجلد Worker لأن الاختبارات تستورد مسارات نسبية إلى جذره،
  # ولأن `node_modules` هناك. فالتشغيل من مكان آخر يكسر الاستيراد.
  ( cd "$WORKER_DIR" && timeout "$TIMEOUT_SECONDS" node "$file" )
  code=$?
  elapsed=$(( $(date +%s) - start ))

  if [ "$code" -eq 0 ]; then
    printf '✅ %3ds  %s\n' "$elapsed" "$file"
    PASSED=$((PASSED + 1))
  elif [ "$code" -eq 124 ]; then
    printf '⏱️  %3ds  %s  ← تجاوز المهلة وقتل\n' "$elapsed" "$file"
    printf '        السبب الأرجح: مؤقّت مسلَّح لم يُلغَ في نهاية الاختبار.\n'
    printf '        راجع: cancelBotTimer() أو إلغاء مؤقتات الكائنات المحلية.\n'
    KILLED=$((KILLED + 1))
    FAILED=$((FAILED + 1))
  else
    printf '❌ %3ds  %s  ← رمز الخروج %s\n' "$elapsed" "$file" "$code"
    FAILED=$((FAILED + 1))
  fi
done

echo "================================================================"
echo "النتيجة: $PASSED ناجح · $FAILED فاشل (منها $KILLED تجاوز المهلة) · $SKIPPED متجاوَز"
echo "================================================================"

# ─────────────────────────────────────────────────────────────────────────────
# **البوابة التي كانت غائبة:** لا يكفي ألّا يفشل اختبار — يجب أن يكون قد
# **شُغِّل** اختبار فعلاً. فسكربت يشغّل صفراً ويقول «ناجحة» هو باب خلفي
# لدخول أي عطل، ويُطمئن كذباً.
#
# فالحكم الآن: فشلٌ ⇒ فشل. وصفرٌ مُنفَّذ ⇒ فشل أيضاً.
# ─────────────────────────────────────────────────────────────────────────────
if [ "$FAILED" -gt 0 ]; then
  echo "❌ فشل $FAILED ملف اختبار."
  exit 1
fi

if [ "$PASSED" -eq 0 ]; then
  echo "❌ لم يُشغَّل أي اختبار — و«النجاح» هنا كذب."
  echo "   تحقّق أن $WORKER_DIR يحتوي مجلدي test/ وsrc/ فعلاً."
  exit 1
fi

echo "كل اختبارات Worker ناجحة ($PASSED ملفاً)"
