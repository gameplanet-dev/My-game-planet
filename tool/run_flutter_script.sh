#!/usr/bin/env bash
# تشغيل فحوص الوصولية (أو أي سكربت يلمس dart:ui) بمُشغّل لا يمرّ بـ`package:test`.
#
# **القصة — وقد صُحِّح نصفها بالقياس:**
#   ١. `PROGRAMFILES(X86)` غير معرَّف — يُحلّ بتعريفه. **صحيح ومُثبَت.**
#   ٢. «ثم `WebSocketException: Invalid WebSocket upgrade request` عند الاتصال
#      بـflutter_tester — **عطل في طبقة النقل لا يُتجاوز من جهة الكود**».
#      **هذا الاستنتاج خاطئ، وهذا تصحيحه:** السبب **البروكسي المحلي**، فهو
#      يعترض `127.0.0.1`، و`flutter_tester` يتصل بالمُشغّل عبر WebSocket على
#      العنوان المحلي — فيُقرأ الاعتراض كعطل في النقل. **والقياس الذي يهدم
#      الاستنتاج:** بنزع متغيّرات البروكسي (`http_proxy` وأخواتها) من بيئة
#      الأمر، **يعمل `flutter test` فعلًا** على ثلاث أدوات في `tool/`
#      (٩٧ فحصاً خضراء) — انظر `tool/run_flutter_checks.sh`.
#      فـ«لا يُتجاوز من جهة الكود» غير صحيح: يُتجاوز من جهة **البيئة**.
#
# **وما يبقى صحيحاً ولهذا الملف فائدته:** أدوات تُنهي العملية بـ`exit(...)`
# **و**تحتاج `dart:ui` — هذان معاً يجعلان `flutter test` يقول
# «Connection closed before test suite loaded» **حتى بعد نزع البروكسي**.
# فلمثلها يبقى هذا المسار، ولا يُستبدل. انظر `tool/flutter_script_checks.txt`.
#
# **ودرس يُقيَّد:** تشخيص مكتوب في رأس ملف يُقرأ كحقيقة ويُبنى عليه. وهذا
# الاستنتاج بالذات أُنتج مُشغّلاً بديلاً كاملاً **لبعض الوقت** قبل أن يُقاس.
# فحين يُكتب «لا يمكن» في تعليق، يجب أن يُكتب **القياس** الذي أثبته — وإلا صار
# التعليق سجلاً لظنّ لا لمعرفة.
#
# **فالمسار المستعمل هنا يتخطّى `package:test` كلّه:** يُترجم السكربت إلى
# kernel بـfrontend_server، ثم يُشغَّل مباشرة بـflutter_tester (فيه dart:ui).
#
# ## مزالق ثبُتت بالتجربة (فلا تُعِد اكتشافها)
#
#   • `--platform` يجب أن يكون **URI** (`file:///...`) بينما `--sdk-root`
#     يجب أن يكون **مساراً عادياً** (`C:/.../flutter_patched_sdk/`) — والعكس
#     يُنتج إمّا «StandardFileSystem only supports file:* and data:* URIs»
#     أو «Illegal character in path».
#   • `--output-dill` **مسار عادي** لا URI، و**المجلّد يجب أن يكون موجوداً**.
#   • `--target` الافتراضي (dartdevc) يفشل على `platform_strong.dill`؛
#     الصواب `--target=flutter`.
#   • `dart:ui` لا يوجد في `dart run` العادي إطلاقاً: `dart run` على ملفّ
#     يستورد `package:flutter` يُنتج مئات الأخطاء («'Offset' isn't a type»).
#     ولذلك لا بدّ من flutter_tester.
#   • أي إعداد وسوم فيه `label` **يلزمه `textDirection`** وإلا يفشل بناء
#     `SemanticsData` بادّعاء.
#
# الاستعمال:
#   bash tool/run_flutter_script.sh tool/report_evidence_semantics_check.dart
set -euo pipefail

ENTRY="${1:?مرّر مسار سكربت Dart — مثال: tool/report_evidence_semantics_check.dart}"

ROOT="C:/Users/Oussa/StudioProjects/GamePlanet_source_with_out_ads"
FLUTTER="C:/flutter"
ENGINE="$FLUTTER/bin/cache/artifacts/engine"
SDK_DIR="$ENGINE/common/flutter_patched_sdk"
DART_SDK="$FLUTTER/bin/cache/dart-sdk/bin"
OUT_DIR="$ROOT/build/msem"
OUT_DILL="$OUT_DIR/$(basename "${ENTRY%.dart}").dill"

mkdir -p "$OUT_DIR"

echo "· ترجمة $ENTRY ..."
"$DART_SDK/dartaotruntime.exe" \
  "$ENGINE/windows-x64/frontend_server_aot.dart.snapshot" \
  --sdk-root "$SDK_DIR/" \
  --target=flutter \
  --packages "$ROOT/.dart_tool/package_config.json" \
  --platform "file:///$SDK_DIR/platform_strong.dill" \
  --output-dill "$OUT_DILL" \
  --verbosity=error \
  "$ROOT/$ENTRY" >/dev/null

if [ ! -f "$OUT_DILL" ]; then
  echo "✘ لم يُنتَج الـkernel — راجع الأخطاء أعلاه."
  exit 1
fi

echo "· تشغيل ..."
"$ENGINE/windows-x64/flutter_tester.exe" \
  --disable-vm-service \
  --use-test-fonts \
  "$OUT_DILL"
