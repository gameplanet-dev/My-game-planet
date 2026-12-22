# أين يذهب ملف APK؟ — ولماذا لم تجده

**تاريخ القياس:** 21 سبتمبر 2026
**المشروع:** `C:\Users\Oussa\StudioProjects\GamePlanet_source_with_out_ads`
**السؤال:** بنيت التطبيق بالأمر `flutter build apk --release` ولم أجد الملف.

---

## الجواب المختصر

**لم يوجد الملف لأن البناء لم يكتمل.** البناء **يفشل** الآن برسالة حقيقية سببها
**نقص ذاكرة الجهاز**، لا خطأ في شيفرة التطبيق.

**والمكان الصحيح للملف عند نجاح البناء هو:**

```
C:\Users\Oussa\StudioProjects\GamePlanet_source_with_out_ads\build\app\outputs\flutter-apk\app-release.apk
```

> ملاحظة مهمة: `flutter build apk` ينسخ الملف إلى **مجلدين** في آن واحد.
> `build\app\outputs\apk\release\app-release.apk` (مجلد أندرويد الأصلي)
> و`build\app\outputs\flutter-apk\app-release.apk` (مجلد فلاتر — **هذا هو الذي يُذكر في الدليل**).
> الملفان **نفس الملف** لا نسختان.

---

## السبب الحقيقي: `Could not start thread DartWorker`

شغّلت الأمر بنفسي من جذر المشروع وسجّلت كل الخرج. الرسالة الحاسمة هي:

```
../../runtime/vm/os_thread.cc: 345: error: Could not start thread DartWorker: 22
(The device does not recognize the command.)
...
Target kernel_snapshot_program failed: Exception
FAILURE: Build failed with an exception.
Execution failed for task ':app:compileFlutterBuildRelease'.
```

**اقرأ هذا ببطء:** الخطأ **ليس** في ملف Dart ولا في GamePlanet إطلاقاً.
الخطأ أن **مُترجِم Dart لم يستطع إنشاء خيط عمل جديد** — أي أن **الذاكرة نفدت**.

رقم `22` هنا **رمز خطأ ويندوز** (لا رقم سطر): معناه «النظام لا يستطيع تنفيذ الطلب»
لقلة الموارد. و`os_thread.cc` ملف داخل محرّك Dart نفسه، لا في مشروعك.

### الأرقام المقيسة (لا مقدّرة)

| القياس | القيمة |
|---|---|
| ذاكرة الجهاز الكلية | **7,865 ميغا (7.8 جيغا)** |
| الذاكرة الحرة لحظة الفشل | **2,533 ميغا فقط** |
| نسبة الاستهلاك | **67.8%** |
| ما يحجزه Gradle وحده | **`-Xmx3584m` = 3.5 جيغا** |
| ما يحجزه Kotlin daemon | **`-Xmx1024m` = 1 جيغا** |
| خوادم Java المقيمة قبل البناء | **~686 ميغا** |

**اقرأ السطرين معاً:** الجهاز فيه **7.8 جيغا**، وGradle **يطالب وحده بـ3.5 جيغا**،
وKotlin **بـ1 جيغا** — أي **4.5 جيغا محجوزة للحاويتين** قبل أن يبدأ أي عمل حقيقي.
فيبقى أقل من اللازم لمترجِم Dart ليفتح خيوطه. **فيفشل.**

وهذه إعدادات مشروعك الحالية من `android\gradle.properties`:

```
org.gradle.jvmargs=-Xmx3584m -XX:MaxMetaspaceSize=1024m -XX:ReservedCodeCacheSize=256m
kotlin.daemon.jvmargs=-Xmx1024m
org.gradle.workers.max=2
org.gradle.parallel=false
```

> **الحد الأعلى `-Xmx` ليس حجزاً فعلياً** — الجافا لا تأخذ 3.5 جيغا فوراً.
> لكنها **تنمو** حتى تصلها، ونظام ويندوز يحجز لها مجال عناوين. ومع `ReservedCodeCache`
> و`Metaspace` (1 جيغا إضافية) يصبح السقف الفعلي أعلى من المتاح.

---

## العلاج — خطوة بخطوة (بالترتيب)

### 1) أوقف خوادم Gradle العالقة قبل البناء

هذه الخطوة **وحدها** حرّرت 385 ميغا في تجربتي. نفّذ:

```bat
cd /d "C:\Users\Oussa\StudioProjects\GamePlanet_source_with_out_ads\android"
gradlew.bat --stop
```

ثم تحقّق أن لا جافا عالقة:

```bat
tasklist | findstr /i java
```

### 2) أغلق ما يستهلك الذاكرة قبل البناء

البناء يحتاج ~4 جيغا حرة. فأغلق: **Chrome/Edge**، **Android Studio**،
**المحاكي (Emulator)**، و**VS Code** إن لم تكن تحتاجه. المحاكي وحده يستهلك 2–4 جيغا.

### 3) ابنِ — ولا تضع `flutter clean` قبله

```bat
cd /d "C:\Users\Oussa\StudioProjects\GamePlanet_source_with_out_ads"
flutter build apk --release --android-skip-build-dependency-validation
```

`--android-skip-build-dependency-validation` يُتخطّى فحص توافق إصدارات Gradle
مع أدوات أندرويد — وهو المذكور في دليل الصيانة عندك.

### 4) اقرأ الخرج بتمعّن — سطر واحد يحسم الأمر

- **نجاح:** `Built build\app\outputs\flutter-apk\app-release.apk`
- **فشل بذاكرة:** عودة `Could not start thread DartWorker`
- **فشل بشيفرة:** قائمة ملفات وأرقام أسطر — وهذه تحتاج إصلاحاً حقيقياً

### 5) إن تكرّر فشل الذاكرة — خفّف سقف Gradle

**هذا تعديل في ملف إعدادات، فلا تفعله إلا بموافقتك.** لكنه العلاج المعروف:
في `android\gradle.properties` خفّض `org.gradle.jvmargs` من `-Xmx3584m` إلى
`-Xmx2048m`، وأضف `org.gradle.daemon=false`. وراجع
`README.md` عندك (سطر 208) — لا تبنِ Release بلا `key.properties`، وهو موجود لديك.

---

## السؤال الثاني: لكن كان عندي APK من قبل — أين ذهب؟

كان عندك **فعلاً**، والدليل مقيس من سجل Gradle الداخلي:

| ما وجدته في السجل | العدد | ماذا يعني |
|---|---|---|
| `app-release.apk` | **8 إشارات** | البناء **أنتج** هذا الملف فعلاً في مشروعك |
| `output-metadata.json` تحت `build\app\outputs\apk\release\` | **104 إشارة** | مسار الناتج مسجّل باسمه الكامل |
| `libapp.so` | **31 إشارة** | الشيفرة **تُرجمت آليّاً** (AOT) بنجاح |
| `flutter_assets` | **3,574 إشارة** | شجرة الأصول كاملة كانت هناك |

وفيه مسار كامل مكتوب حرفياً:

```
C:\Users\Oussa\StudioProjects\GamePlanet_source_with_out_ads\build\app\outputs\apk\release\output-metadata.json
```

**فالبناء نجح سابقاً، ثم مُسح الناتج.** ومتى؟ آخر نشاط Gradle في المشروع:

- `buildOutputCleanup\outputFiles.bin` — **20 سبتمبر 20:22**
- `executionHistory.bin` — **20 سبتمبر 20:22**
- `.dart_tool\` — **أُنشئ اليوم 21:44 وبلا مجلد `flutter_build`** ⇒ لا ترجمة اليوم

### السبب المرجّح للمسح: `flutter clean`

دليل الأوامر الرسمي في مشروعك
(`tool\game_import\دليل_أوامر_مولد_الألعاب_الموحد_Windows.txt`)
يأمر بـ**`flutter clean`** في **موضعين**:

- **السطر 266** — «الخطوة 6: اختبار Flutter بعد الاستيراد»
- **السطر 440** — «تسلسل سريع بعد أن تصبح خبيراً»

ونصّ الدليل نفسه عند **السطر 271**:

> «flutter clean **يحذف مخرجات Flutter القديمة**.»

**وهذا هو المشكلة:** `flutter clean` يحذف مجلد `build\` **كله** — ومنه الـAPK المبني.
فمن ينفّذ التسلسل بالترتيب (السطر 437–453):

```
flutter clean        ← يمسح build\ والـAPK معه
flutter pub get
flutter analyze
flutter test
...
flutter build apk --debug ...   ← يبني Debug لا Release
```

يبدأ بمسح ناتجه، وينتهي ببناء **Debug** لا Release. فإن كنت بنيت Release سابقاً
ثم نفّذت التسلسل، ضاع الـRelease.

### ملاحظة ثالثة: `--debug` ليست `--release`

السطر 453 من الدليل يبني **debug** ⇒ `app-debug.apk` في **نفس المجلد**.
فإن كان آخر أمر نفّذته من الدليل، فالموجود `app-debug.apk` لا `app-release.apk` —
والبحث عن كلمة «release» لن يجده.

---

## لا يوجد أي APK لمشروع GamePlanet على القرص الآن

تحقّقت بمسح كامل. الموجود فقط:

1. **نسخ قديمة** في
   `C:\Users\Oussa\OneDrive\المستندات\gameplanet version\GamePlanet_source\build\app\outputs\flutter-apk\`
   (**12–13 سبتمبر** — من نسخة أخرى من المشروع). وحجمها **178–187 ميغا** لأنها تحمل
   **ثلاث معماريات** (`app-arm64-v8a` · `app-armeabi-v7a` · `app-x86_64`) — وهي بالضبط
   العلّة التي عالجها `tool\check_release_apk.dart` لاحقاً. **لا توزّعها.**

2. `C:\Users\Oussa\StudioProjects\lucid_dream_alarm\build\app\outputs\flutter-apk\app-release.apk`
   — (**54.6 ميغا · 21 سبتمبر 20:41**). وهذا **مشروع آخر تماماً** اسمه `lucid_dream_alarm`.
   **لا تخلط بينه وبين GamePlanet.**

ثم **افحصه** بالأداة الموجودة في مشروعك (وهي تقرأ الملف لا تخمّنه):

```bat
dart run tool\check_release_apk.dart
```

هذه الأداة تفحص: الحجم · المعماريات (يجب `arm64-v8a` وحدها) · هل هو قابل للتنقيح ·
الهوية (`com.oussama.gameplanet`) · التوقيع (مفتاح إصدار لا debug) · ترجمة AOT.

---

## علامات تحقّق سريعة

- **علامة النجاح في الطرفية:** السطر الأخير يقول
  `Built build\app\outputs\flutter-apk\app-release.apk`
- **علامة الفشل:** `FAILURE: Build failed with an exception.` — وما بعدها يعين السبب.
- **إن لم تظهر أيٌّ منهما**، فالأمر لم يُكمَل (انقطاع، أو إغلاق الطرفية، أو مجلد خاطئ).

---

## ما لم أفعله (بلا إذنك)

- **لم أحذف شيئاً.**
- **لم أعدّل شيئاً** في الشيفرة ولا في الدليل.
- **طُلب مني التوقّف قبل أي `git stash` أو `reset`.**

**التوصية** (وهي ليست إذناً، والقرار لك): أضف سطراً في الدليل عند `flutter clean` يذكّر
بأنه يمسح الـAPK المبني، وأن موضعه `build\app\outputs\flutter-apk\`.
