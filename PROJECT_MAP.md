<USER_REQUEST>
سأعطيك خريطة مشروعي لتفهمه أكثر وكل ميزاته وهل يمكنني بناء النسخة دون كل هذه اروابط فقط بأمر البناء وتبنا بكل شيء تلقائيا خريطة مشروع GamePlanet المرجعية
===============================

الإصدار المرجعي: 1.0.5+7 — **مقيس من `pubspec.yaml`**، وهو المصدر الوحيد للرقم: `android/app/build.gradle.kts` يقرأ `flutter.versionName` و`flutter.versionCode` منه، ولا ثابت إصدار في شيفرة Dart ولا في `agora_token_worker`. (كان مكتوباً هنا 1.10.17+33، وهو رقم مصدرٍ قديم — لا رقم هذا المستودع.)
المصدر المقصود بهذه الخريطة: مجلد `GamePlanet_source_with_out_ads`
تاريخ آخر تحديث لهذه الخريطة: ٧ أكتوبر ٢٠٢٦ — أُعيد جردها بالكامل من الشجرة نفسها، لا من نسخة سابقة.

> **هذه الخريطة لها ثلاث نسخ في المستودع، وهي متطابقة الآن:**
> `PROJECT_MAP.md` (الجذر — **وهو المرجع**) · `خريطة_مشروع_GamePlanet_المرجعية.txt` (الجذر) · `docs/game planet map.txt`.
> كانت الثلاث تفترق: نسختان تحملان `1.10.17+33` و`GamePlanet-v1.10.13+29-source`، أي مصدراً آخر لا هذا المستودع. **والتكرار نفسه هو سبب الانحراف**: كل تعديل يلمس نسخة ويترك الأخرى. عند أي تعديل قادم، **حدّث `PROJECT_MAP.md` ثم انسخه على الاثنتين**، أو احسم الأمر واحتفظ بواحدة.

هذه الخريطة تشرح ملفات المصدر والتكوين التي تملكها أنت، وما وظيفة كل مجموعة، وأين تبدأ عندما تريد تغيير ميزة. لا تعني "كل الملفات" ملفات البناء المؤقتة أو مكتبات Flutter وNode التي ينشئها الكمبيوتر؛ تلك لا تعدّل يدوياً. المقصود هو كل ملفات GamePlanet الأصلية المهمة للتشغيل والتعديل والاختبار.

**أرقام هذا الإصدار — كلها مقيسة لا منقولة**
-------------------------------------------

| المقياس | القيمة | كيف قيست |
|---|---|---|
| إصدار التطبيق | 1.0.5+7 | `pubspec.yaml` سطر ١٩ |
| معرّف التطبيق | `com.oussama.gameplanet` | `android/app/build.gradle.kts` |
| ملفات Dart في `lib/` | **١٨٥** ملفاً | جرد الشجرة |
| ملفات اختبار Flutter | **٦٦** ملفاً (٤٨ في الجذر + ١٨ في مجلدات الألعاب) | `find test -name '*_test.dart'` |
| أوامر اختبار Worker | **٢٦** أمراً | عدّ `&&` في `test:worker` بملف `package.json` |
| ملفات اختبار Worker | **٣٩** ملفاً في `test/` + **٣** في `src/` | جرد الشجرة |
| ملفات منطق Worker | **٣٨** ملفاً في `src/` | جرد الشجرة |
| أدوات `tool/` | **٣٧٦** ملفاً (٣٠٢ `.py` · ٣٥ `.dart` · ٢٣ `.mjs` · ٦ `.sh` · ٧ `.txt` · ٢ `.json` · ١ `.ps1`) | جرد الشجرة |
| أدوات `agora_token_worker/tool/` | ٧ ملفات | جرد الشجرة |
| الألعاب المتاحة | **٦** ألعاب (+ طاولة الدردشة) | `lib/src/shared/models/game_definition.dart` |
| الأصول الصوتية | ١٦٨ ملفاً في ٥ مجلدات لعب + ٣٤ ملفاً خارجها | جرد `assets/audio/` |
| لغات الواجهة | العربية · الإنجليزية · الفرنسية · الإسبانية | `lib/src/core/l10n/strings/` |

**قاعدة العمل الذهبية**
-------------------

لا تعدّل ملفاً لأن اسمه يبدو مناسباً فقط. ابدأ دائماً من جدول "أريد تغيير ماذا؟" في هذا الملف، ثم عدّل أقل عدد ممكن من الملفات، وبعد ذلك نفّذ التحليل والاختبارات. ملف واجهة لا يكفي لتغيير قاعدة خادمية، وملف Worker لا يكفي لتغيير نص ظاهر في التطبيق.

> أي تغيير في لعبة مباشرة أو نقاط أو دور أو بوت يجب أن يمر من Worker السلطوي واختباراته، وليس من Flutter وحده.

**المشهد العام للتطبيق**
--------------------

1. يبدأ Android التطبيق من lib/main.dart.
2. main يجهز Firebase وخدمة الصوت في الخلفية وFCM، ثم يفتح GamePlanetApp.
3. GamePlanetApp يطبق اللغة والمظهر والمسارات والإعلانات العامة والحضور العام.
4. الشاشات داخل lib/src/features تعرض الواجهة وتستدعي Controllers وRepositories.
5. Firebase/Firestore يحمل بيانات الحسابات والغرف والرسائل والصداقة، وفق firestore.rules.
6. Worker في agora_token_worker يتحقق من Firebase، ويصدر رموز Agora، ويتحكم في الألعاب الفورية والحضور وكلمات مرور الغرف والإشعارات.
7. Durable Objects داخل Worker تمسك الحالة الحية للألعاب والحضور والحماية الزمنية، ثم تعود Flutter لعرضها صوتياً ومرئياً.
8. **والألعاب المستوردة** (حجر ورقة مقص · جزيرة الظلام · صراع العباقرة) تدخل من الطريق نفسه: Flutter يبني لوحة اللعبة داخل الغرفة المشتركة عبر `imported_games_registry.dart`، وWorker يفتح لها مساراً خاصاً عبر `src/imported_games/imported_games_registry.js`. **ولا تُنسخ شاشة الغرفة أبداً.**

**خريطة سريعة: أريد تغيير ماذا؟**
------------------------------

| ما الذي تريد تغييره؟ | ابدأ من هذه الملفات | هل يحتاج Worker أو قواعد؟ |
|---|---|---|
| صفحة رئيسية أو أزرار التنقل الرئيسية | lib/src/features/home/presentation/home_shell_screen.dart، lib/src/core/router/app_router.dart | لا غالباً |
| شاشة أو مسار جديد | app_router.dart ثم ملف الشاشة داخل features المناسبة | لا، إلا إذا لها بيانات أو صلاحية |
| نص ثابت وترجمته إلى أربع لغات | lib/src/core/l10n/strings/ — المفتاح نصّ عربي وقيمته ترجمته، وملف لكل لغة (`english` · `french` · `spanish`) وملف لكل مجموعة ميزات — ثم lib/src/core/l10n/app_strings.dart الذي يبني `_catalog` منها، ثم الشاشة المستعملة للنص | لا غالباً |
| شكل الألوان والخطوط العام | lib/src/core/theme/gameplanet_theme.dart مع gameplanet_tokens.dart وgameplanet_typography.dart وgameplanet_depth.dart | لا |
| تسجيل الدخول أو الملف الشخصي | features/auth وfeatures/profile، مع app_user.dart | Firestore rules عند تغيير البيانات أو الخصوصية |
| شاشة قفل الجهاز أو الحساب | features/auth/presentation/system_lock_screen.dart مع core/device/device_ban_check_service.dart | نعم عند تغيير سبب القفل |
| أصدقاء أو طلبات صداقة | features/friends وfeatures/social/data/social_repository.dart | Firestore rules عند تغيير الصلاحيات |
| حظر مستخدم لمدة محددة | shared/models/block_duration.dart وblock_expiry_firestore.dart، features/profile/presentation/block_duration_dialog.dart، core/social/social_moderation_client.dart، وWorker src/block_duration.js وblock_expiry_sweep.js | نعم، والقواعد |
| رسالة خاصة | features/messages، direct_message.dart، firestore.rules | نعم: قواعد Firestore، وإشعار Worker إذا تغير الإرسال الخارجي |
| رسالة صوتية | core/voice/voice_message_client.dart وvoice_storage_service.dart وvoice_message_retention.dart، features/messages/presentation/voice_message_card.dart، وWorker src/voice_messages.js | نعم |
| بلاغ بدليل صوتي | features/support/presentation/report_evidence_screen.dart، core/support/report_evidence_logic.dart، shared/models/report_parties.dart في القواميس، وWorker src/report_evidence_store.js | نعم |
| إنشاء أو انضمام أو مغادرة غرفة | create_room_screen.dart، rooms_screen.dart، rooms_controller.dart، firestore_rooms_repository.dart | Firestore rules، وأحياناً Worker للحضور أو كلمة المرور |
| غرفة بنظام «دق الباب» | rooms/application/knock_wait_controller.dart، rooms/presentation/knock_wait_dialog.dart، shared/widgets/password_room_join_dialog.dart | نعم |
| إجراءات غرفة مشتركة أو الميكروفون أو الأعضاء أو المغادرة | room_detail_screen.dart ومجلد room_detail/ (controls · dialogs · presence · voice)، voice_room_controller.dart، agora_voice_service.dart | نعم عند الحضور الفعلي أو التحقق الخادمي |
| غرفة بكلمة مرور | room_password_client.dart، room_detail_screen.dart، password_rooms.js، index.js، firestore.rules | نعم، ويجب نشر Worker بعد الاختبارات |
| سجل أحداث الغرفة | shared/models/room_log_event.dart وroom_log_event_type.dart، core/rooms/room_log_logic.dart، rooms/presentation/room_log_screen.dart، وقواميس room_log.dart | لا للعرض؛ نعم إن تغيّر ما يُسجَّل |
| حضور متصل أو فاقد اتصال | application_presence_client.dart وroom_presence_client.dart، ثم Worker application_presence.js وroom_presence.js. **مهلة الفقد ٧٠ ثانية ونبضة العميل ٢٠ (هامش ٣٫٥ نبضات)، وإخفاء الشاشة ليس فقداناً** | نعم |
| إعلان دخول صديق أو خروجه | features/home/application/presence_announcement_policy.dart وfeatures/home/presentation/online_friends_screen.dart | لا |
| لعبة كرة الهدف | goalball_* في Flutter (ومنها `domain/goalball_gesture_logic.dart`)، goalball_match.js وgoalball_tempo.js في Worker، وassets/audio/games/goalball | نعم دائماً |
| لعبة 99 | ninety_nine_* في Flutter وninety_nine_match.js في Worker وassets/audio/games/ninety_nine | نعم دائماً |
| لعبة حجر ورقة مقص | features/games/imported/rock-paper-scissors/ وWorker src/imported_games/rock-paper-scissors/ وassets/audio/games/rock-paper-scissors | نعم دائماً |
| لعبة جزيرة الظلام | features/games/imported/dark-island/ وWorker src/imported_games/dark-island/ وassets/audio/games/dark-island وDarkIsland_Audio_Scripts/ | نعم دائماً |
| لعبة صراع العباقرة | features/games/imported/clash-of-geniuses/ وWorker src/imported_games/clash-of-geniuses/ ومجلد questions/ | نعم دائماً |
| لعبة مستقبلية مثل دومينو أو لودو | لا تعدّل الملفات يدوياً؛ استعمل `node tool/game_generator.mjs` وملفات tool/game_import | نعم، لكن المولّد يربطها محلياً |
| أصوات التطبيق أو الألعاب | assets/audio/ ثم audio_feedback_service.dart، ومنازلقه الثلاثة في settings_screen.dart | لا للأصوات وحدها؛ نعم إذا تغير توقيت قرار اللعبة في Worker |
| أصوات محيطة (ambient) | assets/audio/ambient/، core/audio/ambient_sound_service.dart، وقواميس ambient_sounds.dart | لا |
| الصوت المكاني في الألعاب | core/voice/spatial_audio_layout.dart، وقواميس spatial_audio.dart | لا |
| إشعارات الهاتف | gameplanet_notification_service.dart، app_permissions_service.dart، Worker fcm_notifications.js وnotification_delivery.js | نعم |
| أذونات Android أو البقاء في الخلفية | AndroidManifest.xml، app_permissions_service.dart، voice_foreground_service.dart | لا غالباً |
| Firebase أو صلاحيات قراءة وكتابة البيانات | firestore.rules وfirestore.indexes.json وFirebase Console | نعم: انشر قواعد Firestore، ولا تغيّرها بلا اختبار حسابين |
| Worker أو مسار API جديد | agora_token_worker/src/index.js وملف الخدمة وwrangler.toml عند Durable Object | نعم: npm tests ثم `cd agora_token_worker && npm run deploy` |
| لوحة الإدارة أو البلاغات | features/admin/ وWorker src/maintenance_control.js وmoderation_outcome.js وreport_evidence_store.js | نعم |
| وضع الصيانة أو التحديث الإجباري | Worker src/maintenance_control.js وapp_status.js، core/network/app_status_client.dart، features/admin/presentation/admin_maintenance_screen.dart | نعم |
| بناء APK Debug | pubspec.yaml وandroid/ ثم دليل الأوامر الموحد | لا، إلا إذا عدّلت Worker فيجب نشره أولاً |
| إصدار Google Play | android/app/build.gradle.kts وkey.properties ومفتاح Release الخاص بك | لا تبنِ Release قبل تجهيز التوقيع وapplicationId |
| تغيير معرّف التطبيق | دليل_تغيير_applicationId.txt ثم android/app/build.gradle.kts وFirebase Console | نعم: أعد تسجيل التطبيق في Firebase |

**أولاً: ملفات جذر المشروع**
------------------------

| الملف أو المجلد | المسؤولية | متى تعدله؟ | تحذير |
|---|---|---|---|
| pubspec.yaml | اسم حزمة Flutter، الإصدار 1.0.5+7، الاعتمادات، وتعريف assets/audio | عند إضافة مكتبة موثوقة أو رفع رقم الإصدار أو إضافة أصل جديد خارج المسار المعتمد | نفّذ flutter pub get بعد التعديل. لا تغيّر الاسم أو نسخة SDK بلا سبب. |
| pubspec.lock | نسخ الاعتمادات المقفلة | لا تعدّله يدوياً | يتغير تلقائياً بعد flutter pub get. |
| analysis_options.yaml | سياسة التحليل وقواعد الجودة (`include: package:flutter_lints/flutter.yaml`) | عند تعديل سياسة التحليل فقط | لا تعطل التحذيرات لإخفاء مشكلة. **وكان غائباً من المستودع**: `flutter_lints` مُعلَن في `pubspec.yaml` ومحلول في `pubspec.lock`، لكن بلا هذا الملف يبقى **خاملاً** — لا قاعدة واحدة تُفعَّل. فالحلّال كان يبلّغ عن أخطاء التصريف وحدها دون قواعد الجودة. أُضيف ٢٠٢٦-١٠-٠٧، والقياس: ٠ ملاحظة ← **١٦٨ ملاحظة في ٣٩ ملفاً بـ١١ قاعدة** (كلها `info`، و٠ خطأ و٠ تحذير). |
| firebase.json | إعداد نشر Firebase مثل قواعد Firestore | عند تغيير مسار القواعد أو إعداد Firebase CLI | لا يحتوي أسراراً، لكنه ليس مكان منطق التطبيق. |
| .firebaserc | اسم مشروع Firebase الافتراضي | عند تغيير مشروع Firebase | صغير لكن خطأه يوجّه النشر إلى مشروع آخر. |
| firestore.rules | صلاحيات Firestore للغرف والرسائل والأصدقاء والملفات الشخصية | عند تغيير من يقرأ أو يكتب أي نوع بيانات | خطير: اختبر حسابين مختلفين قبل النشر. |
| firestore.indexes.json | فهارس Firestore المركّبة المطلوبة للاستعلامات | عند إضافة استعلام يحتاج فهرساً | انشره مع القواعد (`--only firestore:rules,firestore:indexes`)، وإلا فشل الاستعلام في الإنتاج وحده. |
| README.md | ملاحظات عامة عن المشروع | للتوثيق فقط | لا يؤثر في تشغيل التطبيق. |
| .gitattributes | عقد نهايات الأسطر: `*.sh` و`*.py` و`*.dart` و`*.md` بـLF، و`*.bat`/`*.ps1` بـCRLF، والثنائيات بلا تحويل | عند إضافة نوع ملف جديد | عطله CI فعلاً: شيْبَنگ `bash\r` يردّ «No such file or directory» برمز ١٢٧. |
| .gitignore | ما لا يدخل المستودع: build · .dart_tool · node_modules · أسرار التوقيع · نسخ الاستيراد الاحتياطية · مخرجات wrangler المؤقتة · APK | عند اكتشاف ملف لا يجب أن يُرفع | كل سطر فيه وُلد من حادثة حقيقية — اقرأ تعليقاته قبل الحذف. |
| wrangler.web.jsonc | إعداد عامل الويب (`ame-lanet-source`) | عند تعديل تطبيق الويب فقط | **الاسم مقصود**: اسم غير معروف لـwrangler فلا يزاحم إعداد العامل. لا تُعِد تسميته إلى `wrangler.jsonc` وإلا نُشر عامل آخر بلا خطأ ظاهر. |
| check_enum.dart | سكربت صغير في الجذر لفحص القيم المذكورة في التعدادات | عند فحص تعداد أضفت إليه قيمة | ليس جزءاً من التطبيق ولا يُحزَّم. |
| gameplanet games promt.txt | تنبيه فقط: نُقلت المطالبة إلى tool/game_import/GAME_PACKAGE_PROMPT.md | لا يُستعمل | ليس كوداً. |
| خريطة_مشروع_GamePlanet_المرجعية.txt | نسخة نصية من هذه الخريطة | تُحدَّث مع هذا الملف | **أُبقيت متطابقة معه** حتى لا تتناقض نسختان. |
| دليل نظام الصيانة.md | ٣٦٧ سطراً: نظام الصيانة والتحديث الإجباري وحمايته | قبل لمس مسار الصيانة | يشرح لماذا لا يُكتب `MAINTENANCE_ADMIN_TOKEN` نصاً في أي ملف. |
| دليل التحديث الداخلي عبر Pages.md | ١٥٢ سطراً: توزيع تحديثات داخلية عبر Cloudflare Pages | عند تحديث النسخ خارج Play | لا يمسّ متجر Play. |
| دليل_أوامر_مولد_الألعاب_الموحد_Windows.txt | أوامر Windows الدائمة: dry-run والاستيراد والاختبار والنشر وDebug APK | مرجع عند إضافة لعبة | للدليل الأحدث استعمل `tool/game_import/`. |
| دليل_إضافة_لعبة_جديدة.txt | دليل مختصر سابق لإضافة ألعاب | مرجع تعليمي | استعمل `node tool/game_generator.mjs` بدلاً منه. |
| دليل_استعداد_إصدار_Play.txt | ما ينقص قبل Play Release | عندما تبدأ مرحلة Play | لا تتجاوز تحذير التوقيع. |
| دليل_تغيير_applicationId.txt | خطوات تغيير معرّف التطبيق بلا كسر Firebase ولا التوقيع | عند تغيير المعرّف | خطأه يقطع تسجيل الدخول عن كل المستخدمين. |
| $log | **ليس ملف مشروع.** سجل `pub get` التصق في الجذر باسم متغيّر فارغ | لا تعدّله — يُنقل خارج الشجرة أو يُحذف بقرارك | ناتج آلة لا مصدر. |
| .flutter-plugins-dependencies | ملف مولّد يصف إضافات Flutter | لا تعدّله يدوياً | يتجدد تلقائياً. |

**ثانياً: نقطة بدء Flutter والطبقة العامة**
---------------------------------------

| المسار | المسؤولية الدقيقة | تعديل مناسب |
|---|---|---|
| lib/main.dart | أول ملف Dart. يهيئ Flutter وFirebase وFCM وخدمة الصوت الخلفية وProviderScope ثم يشغل التطبيق. | تعديل ترتيب تهيئة خدمة عامة فقط. لا تضع واجهة لعبة هنا. |
| lib/src/app/gameplanet_app.dart | الغلاف العام: MaterialApp.router، اللغة، الثيم، إشعارات عامة، إعلانات قارئ الشاشة، مراقبة دورة حياة التطبيق، حضور التطبيق، واستعادة/فتح الإشعار. | عند تغيير سلوك عام يعمل في كل الشاشات. |
| lib/src/core/router/app_router.dart | كل المسارات والشاشات وروابط الرجوع. | عند إضافة شاشة جديدة أو تعديل اسم/عنوان مسار. |
| lib/src/core/router/last_route_memory.dart | تذكر آخر مسار آمن للعودة بعد الفتح أو الاستعادة. | عند تغيير منطق استعادة آخر شاشة فقط. |
| lib/src/core/theme/gameplanet_theme.dart | ThemeData والألوان والحالات البصرية العامة. | تغيير المظهر العام لا نصوص شاشة واحدة. |
| lib/src/core/theme/gameplanet_tokens.dart | الرموز الرقمية للمسافات والأنصاف والأحجام. | تغيير مقياس بصري في كل التطبيق. |
| lib/src/core/theme/gameplanet_typography.dart | مقاسات الخطوط وأوزانها. | تغيير الطباعة العامة. |
| lib/src/core/theme/gameplanet_depth.dart | الظلال والطبقات. | تغيير العمق البصري العام. |
| lib/src/core/theme/gameplanet_semantics.dart | قواعد الدلالة المشتركة للعناصر. | عند إضافة نمط دلالي يعاد استعماله. |
| lib/src/core/l10n/app_strings.dart | يجمع معاجم `lib/src/core/l10n/strings/` في `_catalog` ويبحث عن النصّ بلغة الواجهة (`text`)، مع رجوع إلى العربية عند غياب الترجمة. | إضافة عبارة عامة متكررة، أو تعديل ترتيب بثّ المعاجم عند تصادم مفتاح. |
| lib/src/core/accessibility/accessibility.dart | أدوات semantics وإعلانات/تركيز قارئ الشاشة المشتركة. | عند إضافة نمط إتاحة يعاد استعماله في شاشات كثيرة. |
| lib/src/core/accessibility/game_announcer.dart | إعلان نصّي موحّد لأحداث اللعبة. | عند إضافة حدث لعبة يحتاج إعلاناً. |
| lib/src/core/accessibility/speaking_announcer.dart | إدارة «من يتكلم الآن» وإعلان الأدوار. | عند تغيير منطق إعلان المتحدث. |
| lib/src/core/async/serial_operation_queue.dart | طابور عمليات متسلسل يمنع تداخل عمليتين على المورد نفسه. | عند ظهور تداخل حقيقي بين عمليتين. |

**قواميس الترجمة — `lib/src/core/l10n/strings/`**
------------------------------------------------

كل ملف يحمل كتلاً من `const Map<String, String>`، المفتاح نصّ عربي والقيمة ترجمته. و`app_strings.dart` يبني `_catalog` منها.

| الملف | ما يحمله |
|---|---|
| english.dart · french.dart · spanish.dart | المعجم الأساسي لكل لغة (١٩٣٢ مفتاحاً لكل لغة) |
| settings_screen_strings.dart | نصوص شاشة الإعدادات |
| ambient_sounds.dart | أسماء الأصوات المحيطة |
| appearance_options.dart | خيارات المظهر والتباين |
| block_duration.dart | مدد الحظر |
| goalball_start_settings.dart | إعدادات بداية كرة الهدف |
| legal.dart | الشروط والصفحات القانونية |
| phone_audio.dart | نصوص مشاركة صوت الهاتف |
| report_parties.dart | أطراف البلاغ |
| room_log.dart | سجل أحداث الغرفة |
| rps_match.dart | نصوص حجر ورقة مقص |
| spatial_audio.dart | الصوت المكاني |
| speaking_announcements.dart | إعلانات المتحدث |
| voice_effects.dart | مؤثرات الصوت |
| voice_quality.dart | جودة الصوت |

**ثالثاً: خدمات Core المشتركة**
---------------------------

| المسار | وظيفته | استخدمه عندما تريد… |
|---|---|---|
| core/audio/audio_feedback_service.dart | خريطة أسماء الأصوات وتشغيل أصوات التطبيق و99 وGoalball وترتيب تسلسلها. **ونغمة الاتصال (`connectionLost`/`connectionRestored`) معناها اتصالي أنا وحدها** — لا تُشغَّل لانقطاع غيري. ومطفأة **بنوع النغمة** (٣ ثوان) تمنع نغمتين لحادثة واحدة، و«استُعيد» بعد «فُقد» **تُسمع دائماً**. ويحكمها `systemVolume` لا `voiceVolume`، وقرار الكتم في `shouldSuppressConnectionSound` النقيّة. | إضافة صوت موجود فعلاً أو تغيير متى يسمع العميل حدثاً. لا يجبر Worker على إرسال حدث. |
| core/audio/ambient_sound_service.dart | الأصوات المحيطة ومدة حياتها داخل الغرفة/اللعبة. | إضافة خلفية صوتية أو تغيير متى تبدأ وتنتهي. |
| core/audio/system_audio_service.dart | مشغّل أصوات النظام والتنبيهات على مسار `systemVolume`. | تغيير مشغّل مستقل عن أصوات الألعاب. |
| core/audio/voice_recorder_service.dart | تسجيل الرسائل الصوتية. | تغيير التسجيل أو صيغته. |
| core/audio/startup_audio_controller.dart | أصوات/سلوك بداية الجلسة. | تعديل الصوت عند تشغيل التطبيق فقط. |
| core/device/android_log_service.dart | خدمة جمع سجلات Android للتشخيص. | تحقيق خطأ حقيقي على هاتف. |
| core/device/screen_awake_service.dart | إبقاء الشاشة مستيقظة عند الحاجة. | تعديل سياسة الشاشة أثناء الغرفة/اللعب. |
| core/device/device_id_service.dart | معرّف الجهاز المستعمل في الحماية. | تغيير أساس منع الجهاز. |
| core/device/device_ban_check_service.dart | فحص حظر الجهاز عند الإقلاع. | تغيير متى يُمنع الجهاز. |
| core/device/admin_device_service.dart | خدمات جهاز المشرف. | تغيير أدوات المشرف على الجهاز. |
| core/firebase/firebase_runtime.dart | تهيئة Firebase ومصدر FirebaseRuntime. | تغيير إعداد Firebase المركزي فقط. |
| core/network/server_latency_monitor.dart | مراقبة تأخر الاتصال بالخادم وإعلان الفقد والاستعادة. **«قيد التحقّق» ليست «غير متصل»**، ولا استعادة بلا فقدان مُعلَن سابق، ولا تكرار لنفس الانقطاع الممتدّ. | عرض أو تشخيص حالة الشبكة. |
| core/network/startup_connection_gate.dart | بوابة فحص الاتصال عند البداية. | تعديل قرار انتظار اتصال أولي. |
| core/network/app_status_client.dart | قراءة حالة الخادم: الصيانة والتحديث الإجباري. | تغيير سلوك التطبيق عند إعلان صيانة. |
| core/network/internal_assets_client.dart | تنزيل أصول داخلية محدّثة من الاستضافة. | تغيير تحديث الأصول بلا إصدار جديد. |
| core/network/internal_asset_store.dart | تخزين الأصول المنزّلة محلياً. | تغيير مكان/ترتيب الأصول المخزّنة. |
| core/notifications/gameplanet_notification_service.dart | إذن FCM وتسجيل رمز الهاتف لدى Worker واستقبال فتح الإشعار. | تعديل إشعارات الهاتف من جانب Flutter. |
| core/permissions/app_permissions_service.dart | طلب وإدارة أذونات Android، ومنها الميكروفون والإشعارات. | تعديل توقيت أو نص تدفق الأذونات. |
| core/presence/application_presence_client.dart | يرسل نبضات وجود المستخدم داخل التطبيق إلى Worker. | تعديل الوجود العام فقط مع Worker المقابل. |
| core/presence/application_presence_controller.dart | حالة الوجود العام في الواجهة. | تغيير عرض «متصل الآن». |
| core/rooms/room_presence_client.dart | نبضات وجود العضو داخل غرفة واستعادته. | تعديل فقد الاتصال/استعادته مع Worker المقابل. |
| core/rooms/room_password_client.dart | طلبات إنشاء/ضبط/انضمام غرفة كلمة المرور إلى Worker. | تعديل واجهة عميل كلمة المرور مع Worker المقابل. |
| core/rooms/room_log_logic.dart | منطق سجل أحداث الغرفة (نقيّ). | تغيير ما يُسجَّل أو كيف يُقرأ. |
| core/rooms/room_recovery_memory.dart | تذكّر الغرفة للعودة بعد انقطاع. | تغيير سلوك العودة لغرفة سابقة. |
| core/session/session_profile_cache.dart | كاش بيانات جلسة المستخدم محلياً. | تعديل تخزين بسيط للجلسة، لا صلاحيات خادمية. |
| core/account/account_deletion_client.dart | طلب حذف الحساب الموثق من Worker. | تعديل تدفق حذف الحساب مع Worker المقابل. |
| core/social/social_moderation_client.dart | عمليات الحظر والكتم من جانب العميل. | تغيير تدفق الحظر مع القواعد والـWorker. |
| core/support/support_ticket_client.dart | طلبات الدعم إلى Worker عند الحاجة. | تعديل تدفق بلاغ/تذكرة من جانب العميل. |
| core/support/report_evidence_logic.dart | منطق البلاغ بالدليل الصوتي (نقيّ). | تغيير شروط قبول البلاغ. |
| core/voice/agora_test_configuration.dart | إعدادات تشخيص Agora. | اختبار صوت/Agora فقط. |
| core/voice/agora_token_client.dart | يحصل على Agora token من Worker بعد تحقق العضوية. | تغيير مسار/طلب Agora من Flutter. |
| core/voice/agora_voice_service.dart | دخول/خروج صوت Agora، الميكروفون وحالة الاتصال. | تعديل منطق الصوت الحي المشترك. |
| core/voice/voice_foreground_service.dart | خدمة Android foreground للصوت عند العمل في الخلفية. | تعديل الاستمرار الخلفي والصوت، مع اختبار هاتف فعلي. |
| core/voice/personal_mute_logic.dart | منطق كتم المستخدم لنفسه. | تغيير معنى «أنا مكتوم» في الواجهة. |
| core/voice/spatial_audio_layout.dart | توزيع الصوت المكاني على الأذنين. | تغيير موقع صوت في الفضاء. |
| core/voice/voice_message_client.dart | إرسال/استقبال الرسائل الصوتية. | تغيير عقد الرسالة الصوتية. |
| core/voice/voice_message_retention.dart | سياسة بقاء الرسائل الصوتية وحذفها. | تغيير مدة الاحتفاظ. |
| core/voice/voice_storage_service.dart | تخزين ملفات الرسائل الصوتية. | تغيير مكان/تنسيق التخزين. |

**رابعاً: المصادقة والملف الشخصي والإعدادات**
------------------------------------------

| المسار | المسؤولية |
|---|---|
| features/auth/application/session_controller.dart | حالة جلسة تسجيل الدخول وتدفقها عبر Riverpod. |
| features/auth/data/firebase_auth_service.dart | تسجيل الدخول والخروج عبر Firebase Auth. |
| features/auth/data/user_profile_repository.dart | قراءة/كتابة الملف الشخصي للمستخدم في Firestore. |
| features/auth/presentation/auth_screen.dart | واجهة تسجيل الدخول. |
| features/auth/presentation/profile_setup_screen.dart | واجهة استكمال الملف الشخصي أول مرة. |
| features/auth/presentation/splash_screen.dart | شاشة البداية وتقرير الوجهة المناسبة حسب الجلسة. |
| features/auth/presentation/system_lock_screen.dart | شاشة القفل عند حظر الجهاز أو الحساب. |
| features/profile/presentation/profile_screen.dart | ملف المستخدم الحالي وإجراءاته. |
| features/profile/presentation/edit_profile_screen.dart | تعديل الملف الشخصي والخصوصية والإعدادات المرتبطة به. |
| features/profile/presentation/public_profile_screen.dart | عرض ملف لاعب آخر. |
| features/profile/presentation/block_duration_dialog.dart | اختيار مدة الحظر عند الحظر. |
| features/settings/application/settings_controller.dart | حفظ وتحديث إعدادات التطبيق، ومنها مفاتيح المستويات الثلاثة (`gameplanet.game_volume` و`voice_volume` و`system_volume`). |
| features/settings/presentation/settings_screen.dart | واجهة الإعدادات، اللغة، الخلفية، الإشعارات و**ثلاثة منازلق صوت**: الألعاب، المحادثات، أصوات النظام والتنبيهات. |
| shared/models/app_session.dart | نموذج حالة الجلسة. |
| shared/models/app_settings.dart | نموذج اللغة والصوت والإعدادات المحلية، ومنها المستويات الثلاثة (`gameVolume` و`voiceVolume` و`systemVolume`). **غياب مفتاح `systemVolume` يُقرأ ٨٠ لا صفراً** — وإلا صمتت أصوات النظام عند كل مستخدم قديم. |
| shared/models/app_user.dart | نموذج ملف المستخدم ووجوده وخصوصيته. |
| shared/models/block_duration.dart | مدد الحظر المتاحة. |
| shared/models/block_expiry_firestore.dart | تمثيل انتهاء الحظر في Firestore. |

**خامساً: الصداقة والمستخدمون والرسائل والدعم والبلاغات**
--------------------------------------------

| المجال | الملفات | المسؤولية |
|---|---|---|
| الأصدقاء | features/friends/application/friends_controller.dart، features/friends/presentation/friends_screen.dart | حالة وقائمة الصداقة وواجهة الأصدقاء. |
| العلاقات الاجتماعية | features/social/data/social_repository.dart، shared/models/friendship.dart | إنشاء/قبول/رفض/حذف علاقات الصداقة وبياناتها. |
| البحث والدليل | features/users/data/user_directory_client.dart، features/users/presentation/find_users_screen.dart، online_users_screen.dart، friend_room_status.dart | البحث عن المستخدمين ودليل المتصلين وحالة غرفة الصديق. Worker يظل السلطة للحضور العام. |
| الرسائل الخاصة | features/messages/presentation/messages_inbox_screen.dart، direct_chat_screen.dart، voice_message_card.dart، shared/models/direct_message.dart | صندوق الرسائل ومحادثة شخص لشخص والرسائل الصوتية. |
| تذاكر الدعم | features/support/data/support_ticket_repository.dart، core/support/support_ticket_client.dart، create_ticket_screen.dart، support_screen.dart، support_ticket_detail_screen.dart، legal_screen.dart، shared/models/support_ticket.dart | إنشاء التذاكر وقراءتها والشروط/الصفحات القانونية. |
| البلاغ بدليل صوتي | features/support/presentation/report_evidence_screen.dart، features/support/data/report_evidence_client.dart، core/support/report_evidence_logic.dart، features/admin/presentation/report_evidence_player.dart | تسجيل بلاغ بمقطع صوتي، ثم استماع المشرف إليه. |
| لوحة الإدارة | features/admin/presentation/ (admin_center · admin_dashboard · admin_users · admin_tickets · admin_ticket_detail · admin_maintenance)، features/admin/data/ (admin_maintenance_client · admin_moderation_client · banned_users_codec · banned_users_store) | المستخدمون، التذاكر، الصيانة، المحظورون، والبلاغات. |

**سادساً: الغرف، وهي قلب التطبيق المشترك**
---------------------------------------

| المسار | المسؤولية الدقيقة | لا تغيّره وحده عندما… |
|---|---|---|
| shared/models/room.dart | نوع الغرفة، الخصوصية، العضوية، المالك، المتفرج، حالات الاتصال والإشراف. **وأنواع الطاولات الحالية: `voiceTable` · `goalball` · `ninetyNine` · `rockPaperScissors` · `darkIsland` · `clashOfGeniuses`.** | تضيف لعبة: استعمل المولّد، ولا تضف نوعاً يدوياً. |
| shared/models/chat_message.dart | نموذج رسالة الدردشة داخل الغرفة. | تغير شكل/بيانات رسالة الغرفة. |
| shared/models/room_invitation.dart | نموذج دعوة الغرفة. | تغير دعوات الغرف. |
| shared/models/room_join_request.dart | نموذج طلب الاستئذان لغرفة خاصة. | تغير نظام دق الباب أو الموافقة. |
| shared/models/banned_room_member.dart | نموذج الحظر داخل الغرفة. | تغير الحظر أو عرضه. |
| shared/models/room_log_event.dart · room_log_event_type.dart | نموذج حدث الغرفة وأنواعه. | تغير ما يُسجَّل في الغرفة. |
| features/rooms/application/rooms_controller.dart | يربط واجهات الغرف بعمليات المستودع. | تغير تدفق إنشاء/انضمام/مغادرة من جهة التطبيق. |
| features/rooms/application/active_room_controller.dart | الغرفة النشطة حالياً والرجوع إليها. | تغير معنى «أنا في غرفة الآن». |
| features/rooms/application/voice_room_controller.dart | حالة الصوت الخاصة بالغرفة وربطها بخدمة Agora. | تغير زر الميكروفون أو الانضمام الصوتي. |
| features/rooms/application/room_chat_controller.dart | منطق الدردشة النصية داخل الغرفة. | تغير إرسال/عرض رسائل الغرفة. |
| features/rooms/application/knock_wait_controller.dart | انتظار موافقة المالك على طلب الانضمام. | تغير دق الباب. |
| features/rooms/data/firestore_rooms_repository.dart | العقد الرئيسي وFirestore الحقيقي لكل عمليات الغرف: بث الغرف والأعضاء، إنشاء، انضمام، طلب انضمام، موافقة، مغادرة، نقل ملكية، طرد، حظر، متفرج، كتم، خصوصية، موضوع ورسائل. | تغير البيانات أو المعاملة أو صلاحية الغرف؛ راجع firestore.rules دائماً. |
| features/rooms/data/room_invitation_repository.dart | حفظ/قراءة دعوات الغرف في Firestore. | تغير دعوات الغرف؛ راجع القواعد والإشعارات. |
| features/rooms/presentation/create_room_screen.dart | شاشة اختيار اللعبة والاسم والموضوع والخصوصية عند إنشاء غرفة. | تغير واجهة الإنشاء أو حقولها. |
| features/rooms/presentation/rooms_screen.dart | قائمة غرف لعبة معينة والانضمام إليها. | تغير بطاقات الغرف أو تدفق الانضمام. |
| features/rooms/presentation/room_detail_screen.dart | **أهم شاشة مشتركة**: إطار الغرفة والإجراءات وربط اللوحات. **وإخفاء الشاشة ليس خروجاً**: يوقف النبضة ويستأنفها عند العودة، ولا يُرسل `disconnected` إلا عند مغادرة حقيقية في `dispose()` — وإلا أُعلن «فقد الاتصال» أمام الغرفة لمجرد قفل الشاشة. | تغير أي سلوك داخل الغرفة المشتركة؛ افحص التأثير على كل الألعاب. |
| features/rooms/presentation/room_detail/room_detail_controls.dart | أزرار الغرفة الأساسية. | تغير أزرار الغرفة. |
| features/rooms/presentation/room_detail/room_detail_dialogs.dart | نوافذ الأعضاء والحالة والخروج. | تغير نوافذ الغرفة. |
| features/rooms/presentation/room_detail/room_detail_presence.dart | عرض الحضور و«من يتكلم». | تغير عرض الحضور. |
| features/rooms/presentation/room_detail/room_detail_voice.dart | طبقة الصوت والميكروفون. | تغير الصوت داخل الغرفة. |
| features/rooms/presentation/room_detail/room_detail_goalball.dart | لوحة كرة الهدف داخل الغرفة. | تغير كرة الهدف من جهة الواجهة. |
| features/rooms/presentation/room_detail/room_detail_ninety_nine.dart | لوحة 99 داخل الغرفة. | تغير 99 من جهة الواجهة. |
| features/rooms/presentation/room_detail/phone_audio_share_dialog.dart | نافذة مشاركة صوت الهاتف. | تغير نافذة الصوت الخارجي. |
| features/rooms/presentation/room_chat_panel.dart | لوحة المحادثة النصية داخل الغرفة. | تغير واجهة الدردشة فقط. |
| features/rooms/presentation/room_log_screen.dart | عرض سجل أحداث الغرفة. | تغير عرض السجل. |
| features/rooms/presentation/knock_wait_dialog.dart | نافذة انتظار الموافقة. | تغير نص/سلوك الانتظار. |
| features/rooms/presentation/room_moderation_screen.dart | إعدادات كتم/حظر أو منع الكتابة في الغرفة. | تغير شاشة الإشراف. |
| shared/widgets/game_room_shell.dart | غلاف مساعد بسيط لواجهة لعبة مستقبلية. | تستخدمه فقط إذا كان مناسباً؛ ليس هو منطق غرفة حية. |
| shared/widgets/gameplanet_scaffold.dart | Scaffold موحد لشاشات التطبيق. | تغير هيكل/رجوع/نمط شاشات كثيرة. |
| shared/widgets/gameplanet_ui.dart | عناصر واجهة موحدة (أزرار · بطاقات · عناوين). | تغير مظهر عنصر مشترك. |
| shared/widgets/gameplanet_speaking_ring.dart | حلقة «من يتكلم» حول الصورة. | تغير مؤشر الكلام. |
| shared/widgets/password_room_join_dialog.dart | نافذة إدخال كلمة مرور الغرفة. | تغير تدفق كلمة المرور. |
| shared/widgets/feature_placeholder_screen.dart | شاشة ميزة غير منفذة. | استبدلها عند تنفيذ الميزة فعلاً. |

**سابعاً: كتالوج الألعاب والألعاب الحالية**
----------------------------------------

`shared/models/game_definition.dart` يحمل `gameCatalog`، ويعرض الألعاب المتاحة، ويضيف تلقائياً المستوردة من السجل عند marker `GAME_IMPORT:CATALOG`. و`features/games/presentation/games_screen.dart` شاشة الاختيار.

**حالة الألعاب في هذا الإصدار — مقيسة من `gameCatalog`**

| اللعبة | المعرّف | الحالة | عدد اللاعبين |
|---|---|---|---|
| غرفة الدردشة | voice-table | متاحة | — |
| كرة الهدف | goalball | متاحة | ٢ |
| 99 | ninety-nine | متاحة | ٢–٨ |
| حجر ورقة مقص | rock-paper-scissors | متاحة | ٢ |
| جزيرة الظلام | dark-island | متاحة | ١–٤ |
| صراع العباقرة | clash-of-geniuses | متاحة | ١–٤ |
| الدومينو | domino | معرّفة، تُضاف بالمولّد | — |
| الشطرنج | chess | معرّفة، تُضاف بالمولّد | — |
| لودو | ludo | معرّفة، تُضاف بالمولّد | — |

**ملفات الألعاب المدمجة (كرة الهدف و99)**

| المسار | المسؤولية |
|---|---|
| features/games/data/goalball_repository.dart | عميل/مستودع حالة Goalball من Flutter. |
| features/games/data/goalball_live_client.dart | اتصال Goalball الحي من التطبيق إلى Worker. |
| features/games/domain/goalball_gesture_logic.dart | منطق الإيماءات النقيّ — مصدر أرقام عتبتي الحسم. |
| features/games/presentation/goalball_gesture_layer.dart | إيماءات Goalball القابلة للوصول. |
| features/games/presentation/goalball_how_to_play_screen.dart | قواعد وكيفية لعب Goalball في التطبيق. |
| shared/models/goalball_match.dart | نموذج حالة Goalball التي يفهمها Flutter. |
| features/games/data/ninety_nine_live_client.dart | اتصال 99 الحي بين Flutter وWorker. |
| features/games/presentation/ninety_nine_gesture_layer.dart | إيماءات 99: الدور والمجموع والنتائج. |
| features/games/presentation/ninety_nine_how_to_play_screen.dart | شاشة كيفية لعب 99. |
| features/games/presentation/rps_gesture_layer.dart | إيماءات حجر ورقة مقص. |
| shared/models/ninety_nine_match.dart | نموذج الجولة والبطاقات والفرق والنتائج في 99. |

**ملفات الألعاب المستوردة — الطبقة المشتركة**

| المسار | المسؤولية |
|---|---|
| features/games/imported/imported_game_worker_endpoint.dart | يبني عنوان WebSocket للألعاب المستوردة اعتماداً على GAME_WORKER_BASE. |
| features/games/imported/imported_games_registry.dart | سجل تلقائي للألعاب المستوردة وGamePanel. لا تعدّله يدوياً؛ المولّد يكتب عند markers فقط. |
| features/games/imported/imported_game_integration.dart | يربط اللعبة المستوردة بالغرفة المشتركة ويستدعي القرارات الخالصة. |
| features/games/imported/imported_game_decisions.dart | **القرارات الخالصة** للألعاب المستوردة (هل المباراة جارية؟ · أيّ زرّ يُعرض؟). **بلا أي استيراد عن قصد** — لأن `dart run` لا يقرأ `dart:ui`، فأي استيراد هنا يُعطّل مرآة `tool/rps_ambient_sync_check.dart` برمز الخروج 254. **لا تُضِف إليه استيراداً أبداً.** و`ImportedGameIntegration` تفوّض إليه. |

**الألعاب المستوردة الثلاث — ملفاتها كاملة**

**١) حجر ورقة مقص (`rock-paper-scissors`)** — ١٦ أصلاً صوتياً

- Flutter: `lib/src/features/games/imported/rock-paper-scissors/` → `game_live_client.dart` · `game_panel.dart` · `match_activity.dart` · `room_actions.dart`
- Worker: `agora_token_worker/src/imported_games/rock-paper-scissors/` → `match.js` (المنطق السلطوي) · `route.js` (فحص العضوية وفتح الاتصال)
- اختبارات: `test/rps_gesture_layer_test.dart` · `test/rps_spectator_phrasing_test.dart` · `agora_token_worker/test/integration/rps_room_flow_test.mjs`
- أدوات: `tool/rps_ambient_sync_check.dart` · `tool/falsify_rps_ambient.py` · `tool/rps_strings_check.dart` · `tool/rps_strings_audit.py`

**٢) جزيرة الظلام (`dark-island`)** — ٧٠ أصلاً صوتياً، وهي أكبر لعبة في المشروع

- Flutter: `lib/src/features/games/imported/dark-island/` → `game_live_client.dart` · `game_panel.dart` · `panel_rules.dart` · `room_actions.dart`
- Worker: `agora_token_worker/src/imported_games/dark-island/` → `match.js` · `route.js`
- اختبارات Flutter (١٥ ملفاً في `test/imported_games/dark-island/`): `game_panel_test` · `connection_test` · `match_lifecycle_contract_test` · `reconnection_contract_test` · `phase1_accessibility_contract_test` · `panel_single_action_contract_test` · `panel_strings_coverage_contract_test` · `how_to_play_contract_test` · `proximity_announcement_contract_test` · `attack_announcement_contract_test` · `attack_cooldown_contract_test` · `effects_panel_contract_test` · `wall_collision_contract_test` · `audio_layer_split_contract_test` · `ambience_loudness_contract_test`
- اختبارات Worker (٧ ملفات في `agora_token_worker/test/imported_games/dark-island/`): `game_rules_test` · `match_lifecycle_test` · `elimination_paths_test` · `effects_expiry_test` · `proximity_ladder_test` · `spawn_and_briefing_test` · `stop_pause_test`
- اختبار تكامل: `agora_token_worker/test/integration/dark_island_room_flow_test.mjs`
- أدوات: `tool/dark_island_gesture_logic_check.dart` · `tool/dark_island_gesture_hint_check.dart` · `tool/dark_island_start_noise_check.dart` · `tool/falsify_wall_collision_audio.mjs`
- أصوات خام: `DarkIsland_Audio_Scripts/` بثمانية مجلدات مرقّمة (مناطق · أرقام ووحدات · عبارات ديناميكية · أحداث اللعبة · بطاقات وعناصر · أخطاء ورفض · تلميحات وأنماط · نهاية اللعبة)
- وثائق: `docs/imported_games/dark-island/` (القواعد · تتبّع القواعد · تقرير الأصوات · جاهزية ما قبل النشر · أسئلة مفتوحة)

**٣) صراع العباقرة (`clash-of-geniuses`)** — ١٠ أصول صوتية

- Flutter: `lib/src/features/games/imported/clash-of-geniuses/` → `categories.dart` · `cog_error_messages.dart` · `game_live_client.dart` · `game_panel.dart` · `room_actions.dart`
- Worker: `agora_token_worker/src/imported_games/clash-of-geniuses/` → `match.js` · `route.js` · `categories_registry.js` · `data/finance.js` · `data/languages.js`
- بنك الأسئلة: `questions/` → `finance/` (٥ ملفات لغات) · `languages/` (٦ ملفات) · `quiz_category_manager.py` لإدارة الفئات
- اختبارات: `test/imported_games/clash-of-geniuses/game_panel_test.dart` · `cog_fixes_test.dart` · `agora_token_worker/test/imported_games/clash-of-geniuses/game_rules_test.mjs`
- وثائق: `docs/imported_games/clash-of-geniuses/` (القواعد · تتبّع القواعد · تقرير البوابة · جاهزية ما قبل النشر · أسئلة مفتوحة)

**ثامناً: Worker وDurable Objects**
------------------------------

مسار Worker هو agora_token_worker/. هو خادم Node/Cloudflare منفصل عن Flutter. بعد أي تعديل حقيقي هنا: نفّذ اختبارات npm أولاً ثم انشر بـ`cd agora_token_worker && npm run deploy` (أي `npx wrangler deploy --config wrangler.toml`) — ولا تنفّذ `npx wrangler deploy` وحدها بلا `--config`، لأن إعداداً آخر في مسار أعلى قد يُقدَّم عليها فيُنشر عامل آخر بلا خطأ ظاهر.

**ملفات التكوين**

| المسار | المسؤولية |
|---|---|
| agora_token_worker/package.json | تعريف حزم Worker و**٢٦ أمر اختبار** و٥ أوامر تدقيق/تكذيب. |
| agora_token_worker/package-lock.json | قفل نسخ Node؛ لا يعدّل يدوياً. |
| agora_token_worker/wrangler.toml | نقطة دخول Worker، المتغيرات غير السرية، Durable Object bindings، migrations وcron. لا تحذف migrations المنشورة. المولّد يضيف عند markers فقط. |
| agora_token_worker/MAINTENANCE.md | توثيق نظام الصيانة من جهة الخادم. |
| agora_token_worker/.dev.vars | **غير موجود ومُتجاهَل.** يحمل الأسرار محلياً ولا يُرفع أبداً. |

**منطق الخادم — `src/`**

| المسار | المسؤولية |
|---|---|
| src/index.js | المدخل المركزي لكل routes: صحة الخادم، Agora token، 99، Goalball، حضور، كلمات المرور، دليل المستخدمين، إشعارات وحزم ألعاب مستوردة. |
| src/firestore_admin.js | اتصال Worker الإداري بـFirestore وعمليات القراءة/الكتابة الموثوقة. |
| src/arabic_text.js | أدوات نصّ عربي مشتركة على الخادم. |
| src/goalball_match.js | Durable Object السلطوي لمباراة Goalball: الدور والرمية والصد والنتيجة والبوت. |
| src/goalball_tempo.js | مدد ومراحل رميات Goalball وتوقيتها. **ومنه النسبة السلطوية لنافذة الصدّ `defenseWindowRatio = 0.50` — أي إن النافذة هي آخر 50% من صوت الكرة، وتفتح عند 50%. واتجاه النسبة يُقرأ مرة واحدة: رفعها يوسّع النافذة ويقدّم فتحها، وخفضها يضيّقها ويؤخّرها. ومرآتها في العميل `goalballExpectedWindowRatio`، وتَساويهما يحرسه `test/goalball_window_contract_test.dart`.** |
| src/goalball_tempo.test.js | اختبار وحدات توقيت Goalball. **ويثبّت المدة المطلقة لنافذة الصدّ في كل مرحلة إيقاع لا النسبة وحدها — بتسامح 1ms، لأن لحظة الفتح تُقرَّب إلى عدد صحيح.** |
| src/ninety_nine_match.js | Durable Object السلطوي لـ99: البطاقات، الدور، الفرق، الجاك، العقوبات، البوت، الإقصاء والفوز. |
| src/game_bots.js | ذكاء/قرارات البوتات المشتركة للألعاب التي تستعمله. |
| src/password_rooms.js | Durable Object لحماية كلمة المرور: إنشاء، ضبط، تحقق وحد محاولات الخطأ. |
| src/room_presence.js | Durable Object لحضور العضو داخل الغرفة، الفقد والعودة والمهلة. **الثوابت المسمّاة: `CLIENT_HEARTBEAT_MS = 20` و`LOST_AFTER_MS = 70` و`RESTORE_GRACE_MS = 50` و`LONG_DISCONNECT_MS = 60`، ونافذة `/status` مشتقّة (`ACTIVE_WINDOW_MS`) لا مكتوبة بجانبها.** و`16000` في ملفات الألعاب رقم آخر بمعنى آخر (تدوير ترتيب اللاعبين) — لا توحّدهما. |
| src/application_presence.js | Durable Object لحضور المستخدم العام في التطبيق ودليل المتصلين. |
| src/user_directory.js | قراءة/بحث الدليل الحي للمستخدمين عبر Worker. |
| src/app_status.js | حالة الخادم: الصيانة والتحديث الإجباري. |
| src/maintenance_control.js | التحكم في وضع الصيانة وتفاصيله. |
| src/fcm_notifications.js | تسجيل رموز أجهزة FCM وإطلاق أحداث الإشعارات. |
| src/notification_delivery.js | Durable Object لتنظيم تسليم الإشعار ومنع التكرار. |
| src/ticket_reply_notification.js · .test.js | إشعار ردّ التذكرة واختباره. |
| src/support_email.js | إرسال بريد الدعم. |
| src/account_deletion.js | حذف الحساب من خلال Worker الموثق. |
| src/block_duration.js | منطق مدة الحظر. |
| src/block_expiry_sweep.js | مسح دوري لانتهاء الحظور. |
| src/moderation_outcome.js | نتيجة إجراء الإشراف. |
| src/social_moderation.js | إجراءات الإشراف الاجتماعي. |
| src/report_evidence_store.js · .test.js | تخزين البلاغات بالدليل الصوتي واختباره. |
| src/voice_messages.js | رفع/تنزيل الرسائل الصوتية وإدارتها. |
| src/conversation_cleanup.js | تنظيف المحادثات وحذفها. |
| src/imported_games/imported_games_registry.js | سجل routes وexports للألعاب المستوردة. لا تعدّله يدوياً؛ المولّد يعدله عند markers. |
| src/imported_games/[id]/match.js وroute.js | تظهر فقط بعد استيراد لعبة. match هو المنطق السلطوي؛ route يتحقق من العضوية ويفتح اتصال اللعبة. |

**اختبارات الخادم — `test/` (٣٩ ملفاً)**

| المجموعة | الملفات |
|---|---|
| كرة الهدف (٧) | goalball_bot_test · goalball_bot_timing_test · goalball_defense_test · goalball_deadline_eviction_test · goalball_lifecycle_test · goalball_orientation_test · goalball_team_mode_test |
| 99 (٢) | ninety_nine_rules_test · ninety_nine_turn_deadline_test |
| الحضور والدليل (٤) | user_directory_presence_test · user_directory_search_test · user_directory_room_summary_test · room_presence_timeline_test |
| الغرف والانضمام (٤) | password_attempt_limit_test · password_room_privacy_event_test · knock_open_door_test · room_invitation_accept_test |
| الحساب والمحادثات (٤) | account_deletion_contract_test · app_status_contract_test · conversation_cleanup_test · conversation_delete_flow_test |
| الإشراف والحظر والدعم (٣) | moderation_outcome_test · block_duration_expiry_test · support_ticket_delivery_test |
| الحضور العام (١) | application_presence_room_test |
| الألعاب المستوردة (٨) | imported_games/clash-of-geniuses/game_rules_test · imported_games/dark-island/ (٧ ملفات: game_rules · match_lifecycle · elimination_paths · effects_expiry · proximity_ladder · spawn_and_briefing · stop_pause) |
| التكامل (٥) | integration/rps_room_flow_test · integration/dark_island_room_flow_test · integration/fake_firebase.mjs · integration/fixtures/service_account.json · integration/fixtures/service_account_key.pem |
| مساعدات (١) | test_service_account_key.mjs |

> **وثلاثة اختبارات أخرى في `src/` لا في `test/`:** `src/goalball_tempo.test.js` · `src/report_evidence_store.test.js` · `src/ticket_reply_notification.test.js`.

> **مفاتيح `fixtures/service_account*` ليست سرّاً حقيقياً**: هي مفاتيح RSA **مولَّدة للاختبار وحده**، وموثَّقة بذلك نصًّا في رأس ملف الاختبار، ومُضافة منذ الالتزام الأول.

**أدوات Worker — `agora_token_worker/tool/` (مجلد مستقل عن `tool/`)**

| المسار | المسؤولية |
|---|---|
| audit_do_entry_points.py | تدقيق — ١٥ مدخلاً في ٣ كائنات DO كلها تصل إلى `ensureState`. |
| falsify_do_entry_points.py | تكذيب — ٨ طفرات تشمل إعادة العطل الأصلي والجسم الفارغ. |
| falsify_moderation_outcome.py | تكذيب — قرار الإشراف. |
| falsify_block_duration.py | تكذيب — مدة الحظر وانتهاؤها. |
| falsify_conversation_cleanup.py | تكذيب — تنظيف المحادثات. |
| measure_bot_defense.mjs | قياس — ٢٠٬٠٠٠ عيّنة لزمن ردّ بوت كرة الهدف مقابل النافذة السلطوية. |
| run_imported_game_tests.mjs | مشغّل — اختبارات كل لعبة مستوردة. |

> **انتبه للمسار:** أوامر `npm run audit:*` و`falsify:*` و`test:imported-games` في `package.json` تُنفَّذ من داخل `agora_token_worker`، فمسار `tool/...` فيها يعني **`agora_token_worker/tool/`** لا `tool/` في الجذر. والملفات موجودة هناك فعلاً.

**تاسعاً: الأصوات والأصول**
------------------------

كل أصول الصوت داخل assets/audio/ في مجلدات مصنّفة. ملف pubspec.yaml يضم هذا المجلد ومجلداته الفرعية. لا تنقل الملفات من دون تحديث الاستدعاء في audio_feedback_service.dart أو كود اللعبة الذي يستخدمها.

**التوزيع المقيس (١٦٨ ملفاً)**

| المجلد | العدد | الاستخدام |
|---|---|---|
| assets/audio/games/dark-island/ | ٧٠ | أصوات جزيرة الظلام (مناطق · أرقام · عبارات · أحداث · بطاقات · أخطاء · تلميحات · نهاية) |
| assets/audio/games/goalball/ | ٢٢ | رميات Goalball حسب الاتجاه والمرحلة + صدّ وهدف وتحضير. التوقيت السلطوي في goalball_tempo.js |
| assets/audio/games/ninety_nine/ | ١٦ | أصوات 99 (بطاقة · جاك · دوري · عقوبات · بلوغ · خلط) |
| assets/audio/games/rock-paper-scissors/ | ١٦ | أصوات حجر ورقة مقص |
| assets/audio/games/clash-of-geniuses/ | ١٠ | أصوات صراع العباقرة |
| assets/audio/rooms/ | ١١ | دق الباب وفتحه · إشراف وعضوية · ملكية · خصوصية ومتفرج |
| assets/audio/social/ | ٨ | أحداث الصديق والدعوات |
| assets/audio/system/ | ٧ | أصوات النظام والتنبيهات على مسار `systemVolume` |
| assets/audio/ambient/ | ٤ | الأصوات المحيطة |
| assets/audio/connection/ | ٢ | `connection_lost.mp3` و`connection_restored.mp3` — **إعلان فقد واستعادة اتصالي أنا** بالغرفة أو بالخادم. لا تُشغَّل لانقطاع عضو آخر — ذاك نطقٌ فقط. ويحرس المعنى `test/connection_sound_debounce_test.dart`. |
| assets/audio/voice/ | ٢ | أصوات الرسائل الصوتية |
| assets/fonts/ | ٦ | IBM Plex Sans عربي ولاتيني بثلاثة أوزان |
| assets/images/ | ٢ | الشعار والشعار الرمزي |

> مجموعة صوتية واحدة كانت تُذكر في الخريطة السابقة بصيغة الجذر (`goalball_throw_up/down/center...`)، وهي الآن **داخل `assets/audio/games/goalball/`** مع نسخ `_stereo.wav`. لا تضع صوت لعبة في الجذر يدوياً.

**عاشراً: Android وWeb وLinux وiOS**
----------------------------------

| المسار | المسؤولية | تحذير |
|---|---|---|
| android/app/build.gradle.kts | applicationId ونسخ Android وbuild types والتوقيع. **ويقرأ `versionName` و`versionCode` من `pubspec.yaml`** | Release يستخدم إعداداً غير جاهز لـPlay حالياً؛ لا تنشر AAB قبل مفتاح Release وkey.properties. |
| android/build.gradle.kts، android/settings.gradle.kts، android/gradle.properties | إعداد Gradle للمشروع. | غيّرها فقط عند مشكلة Gradle أو إضافة native dependency. |
| android/app/src/main/AndroidManifest.xml | أذونات Android، service/activity وFCM. | راجع أثر كل إذن على الخصوصية وPlay. |
| android/app/src/debug/AndroidManifest.xml وsrc/profile/AndroidManifest.xml | إعدادات Debug/Profile فقط. | لا تعتبرها إعدادات Release. |
| android/app/src/main/kotlin/com/example/gameplanet/MainActivity.kt | مدخل Android Kotlin. | نادر التعديل؛ لا تضع منطق Flutter هنا. |
| android/app/src/main/res/values/strings.xml وvalues-ar/es/fr/strings.xml | نصوص Android النظامية وترجماتها. | عند تعديل اسم/نص Android أصلي. |
| android/app/src/main/res/values/styles.xml وvalues-night/styles.xml | مظهر Android الأصلي والليل. | لا يغير ThemeData Flutter. |
| android/app/src/main/res/drawable*/launch_background.xml | خلفية شاشة إقلاع Android. | عند تغيير شاشة الإقلاع فقط. |
| android/app/src/main/res/mipmap-*/ic_launcher.png | أيقونة Android بأحجام متعددة. | استبدل جميع الأحجام بصورة متوافقة. |
| android/app/google-services.json | تعريف Firebase Android. | لا تعدّله يدوياً ولا تنشره علناً خارج الحاجة. |
| android/local.properties | مسارات SDK محلية للجهاز. | لا تشاركه؛ لا يدخل النسخ النهائية عادة. |
| android/gradlew وgradlew.bat وgradle/wrapper/* | Gradle Wrapper. | لا تعدّلها لتغيير ميزة تطبيق. |
| web/index.html وweb/manifest.json وweb/favicon.png وweb/icons/* | نسخة الويب: HTML وPWA والأيقونات. | عند دعم/تغيير الويب فقط. |
| linux/* | ملفات تشغيل Linux desktop. | ليست مطلوبة لبناء Android APK. ملفات generated_plugin_* مولّدة ولا تعدّل يدوياً. |
| ios/ | مشروع Xcode: Runner · Runner.xcodeproj · Runner.xcworkspace · Flutter · RunnerTests. | **غير مطلوب لإصدار Android.** لا تبنِ منه ولا تنشره؛ وجوده من قالب Flutter. |

**الحادي عشر: الاختبارات — ٦٦ ملفاً**
--------------------------------------

**اختبارات العقود (الأهم — تقرأ مصدر الطرفين فلا تحتاج نسخ أرقام)**

| الملف | ماذا يحمي؟ |
|---|---|
| test/connection_timing_contract_test.dart | عقد التوقيت بين الخادم والعميل — يقرأ مصدر الطرفين بلا نسخ أرقام، ويؤكّد هامش التسامح ≥ ٣ نبضات، وتساوي `roomLogConnectionGrace` مع `LOST_AFTER_MS`، ويمنع عودة `disconnected` إلى دورة الحياة. |
| test/connection_sound_debounce_test.dart | نغمة الاتصال: أنها نوعان لا أكثر، وأن «استُعيد» بعد «فُقد» تُسمع ولا تُكتم، وأن `play()` يستشير المطفأة فعلاً لا نصًّا معلّقاً. |
| test/system_sound_wiring_test.dart | مستوى أصوات النظام: **سلوك `fromData` حقيقةً** (غياب المفتاح ٨٠ لا صفراً · الصفر المكتوب يُحترم · القصّ عند ١٠٠)، و**السلك كاملاً** منزلق←تخزين←مستمع←مشغّل، وأن **إعداد الخلفية يُقرأ قبل إيقاف النبضة**، وأن **طبقات الألعاب لا تُشغّل نغمة الاتصال**. يفحص **الشيفرة الحيّة** بعد إسقاط التعليقات، لأن تعليقات هذا المشروع تشرح ما أُزيل فيقرأها البحث النصّي كأنها قائمة. |
| test/goalball_window_contract_test.dart | عقد **نافذة الصدّ** بين الخادم والعميل — يقرأ `defenseWindowRatio` من مصدر JS ويقارن به مرآة العميل، ويحرس **حدّين**: ألا تفتح النافذة قبل منتصف الصوت أبداً، وألا تنزل نافذة أسرع مرحلة عن **أرضية 350ms** التي تحمي زمن رد فعل لاعب كفيف. |
| test/goalball_tempo_contract_test.dart · goalball_audio_contract_test.dart · goalball_free_goals_duration_test.dart | إيقاع كرة الهدف وأصواتها ومدة الرميات الحرة. |
| test/app_version_contract_test.dart | عقد الإصدار الأدنى المدعوم بين العميل والخادم. |
| test/encoding_corruption_guard_test.dart | تشوّه الترميز (cp1256/mojibake) — يقرأ حالات `tool/falsify_cp1256_mojibake.dart` كملف بيانات. |
| test/friend_room_status_contract_test.dart | حالة غرفة الصديق. |
| test/presence_*_test.dart (٣) | `presence_announcement_policy` · `presence_instant_transition_contract` · `presence_room_source_contract`. |
| test/serial_operation_queue_sites_test.dart | مواضع استعمال الطابور المتسلسل. |
| test/room_action_button_swap_contract_test.dart | تبديل زر الإجراء في الغرفة حسب اللعبة. |
| test/imported_games/room_action_button_swap_contract_test.dart | النسخة الخاصة بالألعاب المستوردة. |
| test/localization_layout_contract_test.dart | اتساع الواجهة بعد الترجمة. |
| test/typography_contract_test.dart · high_contrast_appearance_test.dart · visual_accessibility_contract_test.dart | الطباعة والتباين العالي والإتاحة البصرية. |
| test/spatial_audio_contract_test.dart · voice_quality_contract_test.dart | الصوت المكاني وجودة الصوت. |
| test/speaking_announcement_contract_test.dart · speaking_indicator_contract_test.dart | إعلان المتحدث ومؤشره. |
| test/ambient_sound_contract_test.dart · ambient_scope_lifetime_test.dart | الأصوات المحيطة وعمر نطاقها. |
| test/knock_announcement_contract_test.dart · knock_wait_dialog_contract_test.dart | دق الباب وإعلانه. |
| test/report_evidence_accessibility_test.dart | إتاحة البلاغ بالدليل الصوتي. |
| test/maintenance_broadcast_test.dart | بثّ الصيانة. |
| test/password_room_attempt_limit_regression_test.dart | انحدار حدّ محاولات كلمة المرور. |
| test/voice_messages_test.dart · voice_messages_delivery_status_test.dart · voice_channel_queue_contract_test.dart | الرسائل الصوتية وحالة التسليم وطابور القناة. |
| test/server_latency_monitor_test.dart | مراقبة التأخر. |
| test/latch_field_report_test.dart | تقرير حقل المزلاج. |
| test/active_room_controller_test.dart | الغرفة النشطة. |
| test/phone_audio_share_contract_test.dart | مشاركة صوت الهاتف. |
| test/support_and_room_join_regression_test.dart | انحدارات الدعم والانضمام للغرف. |
| test/presence_and_conversation_preview_test.dart | معاينة المحادثة والحضور. |
| test/room_status_and_members_dialog_test.dart | نافذة الحالة والأعضاء. |
| test/widget_test.dart | فحص واجهة أساسي. |

**اختبارات أخرى**

| المسار | ماذا يحمي؟ |
|---|---|
| test/application_controllers_test.dart | Controllers وتدفقات التطبيق. |
| test/goalball_gesture_layer_test.dart · ninety_nine_gesture_layer_test.dart · rps_gesture_layer_test.dart | إيماءات الألعاب وقارئ الشاشة. |
| test/ninety_nine_match_test.dart · rps_spectator_phrasing_test.dart | نماذج الألعاب وصياغة المتفرج. |
| test/imported_game_worker_endpoint_test.dart | عنوان Worker للألعاب المستوردة. |
| test/imported_games/[id]/ | اختبارات اللوحة لكل لعبة مستوردة (١٨ ملفاً: ١٥ لجزيرة الظلام · ٢ لصراع العباقرة · ١ مشترك). |
| agora_token_worker/test/*.mjs | اختبارات الخادم كما فُصلت في قسم Worker. |
| tests/test_profile_setup_accessibility.py | اختبار بايثون لإتاحة شاشة استكمال الملف الشخصي — **مجلد `tests/` غير `test/`**، ولا يشغّله `flutter test`. |

**الثاني عشر: أدوات إضافة الألعاب والوثائق**
----------------------------------------

| المسار | المسؤولية |
|---|---|
| tool/game_generator.mjs | **المولّد الموحّد** — `new` · `validate` · `preview` · `import` · `update` · `remove` · `doctor`. لا ينشر Worker أو Firebase أو Play بنفسه. `validate` و`preview` معاينة آمنة لا تكتب. |
| tool/import_game_package.mjs | المولّد المحلي التفصيلي. يفحص الحزمة وبوابة الجودة والبروتوكول والإتاحة، يمنع تضارب الهوية، يأخذ نسخة احتياطية، ينسخ ويسجل اللعبة ثم ينشئ تقريراً وقائمة تحقق. يدعم `--update` فقط للهوية التقنية المطابقة. |
| tool/create_game_package_template.mjs | ينشئ خارج المصدر قالب حزمة لعبة بأسماء الملفات وJSON والبروتوكول والاختبارات. لا يربط أو ينفذ أو ينشر شيئاً. |
| tool/uninstall_game_package.mjs | يزيل حزمة لعبة استُوردت — **يحذف ملفات**، فاستعمله بوعي. |
| tool/check_game_import_readiness.mjs | ينشئ تقرير جاهزية قبل النشر، ومع `--run` يشغّل تحليلات Flutter واختبارات Worker محلياً. لا ينفذ `wrangler deploy` أبداً. |
| tool/game_import/CONTRACT.md | العقد الرسمي للملفات والحقول وبوابة الجودة وبروتوكول الرسائل وقواعد التحديث الآمن. هو المرجع الأول عند خطأ استيراد. |
| tool/game_import/INTEGRATION_DESIGN.md | شرح بنية الربط بين Flutter وWorker والغرفة المشتركة. |
| tool/game_import/SAFE_PIPELINE_DESIGN_AR.md | تصميم مراحل القالب والفحص والاستيراد والتقرير والتحديث الآمن وحدودها. |
| tool/game_import/GAME_PACKAGE_PROMPT.md | المطالبة المعتمدة الوحيدة التي ترسلها للمبرمج/الذكاء الاصطناعي مع قواعد أي لعبة. وملفات .txt القديمة صارت تنبيهاً يشير إليها. |
| tool/game_import/example-game-package.json · example-game-protocol.json | نموذجا الحزمة والبروتوكول. |
| tool/game_import/*.mjs (٩ وحدات) | وحدات المولّد: `audio_reference` · `audio_weight` · `host_surface` · `package_safety` · `pubspec_assets` · `quality_gate` · `room_integration` · `strings_contract` · `uninstall_game` · `worker_deploy`. |
| tool/game_import/fixtures/quality-fixture/ | حزمة اختبار داخلية للمولّد فقط؛ ليست لعبة تنشر أو تستورد في مصدر العمل الحقيقي. |
| tool/game_import/دليل_أوامر_مولد_الألعاب_الموحد_Windows.txt · دليل_مولد_الألعاب_للمبتدئ.txt | أدلة التشغيل. |
| tool/game_import/مطالبة_إنشاء_دومينو_متوافق_مع_GamePlanet.txt · دليل_الدومينو_بالمولد_خطوة_بخطوة.txt | مثال متخصص للدومينو. |

**الثالث عشر: أدوات التحقق والتشغيل**
----------------------------------

`tool/` فيه ٣٧٦ ملفاً. **معظمها (٣٠٢ ملف `.py`) سكربتات دفع دفعات الترجمة** (`append_batch_*` · `merge_*_batch_*` · `part_*_fin_*` · `verify_*_2000`) — وُلدت لإنجاز دفعات المعاجم ثم بقيت. لا تُشغَّل في فحص دوري، وبعضها **يكتب ملفات**. أما **الحرّاس الحقيقية** فهي المصنَّفة في `tool/python_checks.txt`، والمشغّلات أدناه.

**المشغّلات — كل فحص بأمر واحد**

| المسار | ماذا يشغّل؟ |
|---|---|
| tool/run_dart_checks.sh | **كل** أدوات `tool/*_check.dart` و`check_*.dart` و`falsify_*.dart` (٢٨ ملفاً)، ويفشل عند **كسر جديد وحده** لا عند كسر معروف. |
| tool/run_flutter_checks.sh | الأدوات التي تحتاج `flutter test` لا `dart run` (لأنها تستورد `dart:ui`). |
| tool/run_flutter_script.sh | الأدوات التي تُشغَّل كسكربت Flutter. |
| tool/run_python_checks.sh | أدوات `.py` المصنَّفة في `tool/python_checks.txt`. |
| tool/run_flutter_tests_local.sh | كل اختبارات Flutter على ويندوز. |
| tool/run_worker_tests_with_timeout.sh | اختبارات Worker ملفاً ملفاً بمهلة لكل ملف، ويفشل فوراً إن تباعدت قائمته عن `test:worker` في package.json. |
| tool/run_flutter_test.py | مشغّل بايثون بديل لاختبارات Flutter. |

**ملفات التصنيف وخطوط الأساس — بيانات لا أدوات**

| الملف | ما يحمله |
|---|---|
| tool/dart_checks_baseline.txt | أدوات Dart المعروفة الكسر (٧٦ سطراً مع التوثيق). المشغّل يفشل عند **كسر جديد** وحده. |
| tool/dart_checks_skip.txt | أدوات **سليمة** لكنها لا تصلح لمشغّل مصدري (تحتاج شبكة أو ناتجاً مبنياً أو هي ملف بيانات). |
| tool/flutter_checks.txt | الأدوات التي تحتاج `flutter test`. |
| tool/flutter_checks_baseline.txt | خط أساس أدوات Flutter — **فارغ عن قصد** بعد إصلاح كل ما كان فيه. |
| tool/flutter_script_checks.txt | أدوات تُشغَّل كسكربت Flutter. |
| tool/python_checks.txt | تصنيف كل أداة بايثون: تُشغَّل أم متجاوَزة، وبأي سبب. |
| tool/l10n_collision_baseline.json | خط أساس تعارضات مفاتيح الترجمة. الفحص يفشل عند **تعارض جديد** وحده. أعِد توليده بـ`--write-baseline`. |
| tool/latch_signals_baseline.txt | خط أساس إشارات المزلاج. |
| tool/missing_keys.json | مخرَج آخر تشغيل لفحص المفاتيح الناقصة. |

**الحرّاس — أدوات الفحص والتدقيق (نماذج ممّا يُشغَّل فعلاً)**

| المسار | المسؤولية | نوع |
|---|---|---|
| tool/audit_goalball_gesture_wiring.py | تدقيق هيكلي — يلتقط تباعد العقد بين العميل والخادم في توجيه الإيماءة، بقياس **دلالي** لا حرفي، مع فحصَي تكافؤ يمنعان انتقاض الفرضية. | تدقيق |
| tool/falsify_goalball_mirror_contract.py | تكذيب **بلا `dart run`** — ٧ طفرات على عقد المرآة، كلها تُسقط فحصها بالضبط. يطفّر نسخاً في مجلد مؤقّت ويُثبت عدم لمس الشجرة ببصمة. | تكذيب |
| tool/falsify_goalball_gesture.py | تكذيب — ١٠ طفرات على إيماءة كرة الهدف. **يحتاج `dart run` فيفشل في بيئات تحجب عمليات دارت الفرعية.** | تكذيب |
| tool/falsify_connection_contract.py | تكذيب — **٩ طفرات**: مهلة الخادم · مهلة السجل في العميل · إعادة `disconnected` · المطفأة بلا نوع · افتراضيّ مستوى النظام · سلك المستمع · ترتيب إعداد الخلفية · عودة النغمة لطبقة اللعبة · إبطاء نبضة الغرفة. يتوقّع **رسالة الفشل بعينها**، ويُعيد الملفات في `finally` وعند SIGINT/SIGTERM. | تكذيب |
| tool/falsify_firestore_rules.py | تكذيب — **٢٨ طفرة** تعطّل كل إصلاح قاعدة وحده وتتوقّع الحالات الحمراء بالضبط، بتحقّق حيّ على محرّك القواعد. | تكذيب |
| tool/verify_firestore_rules.py | ١٢٨ حالة على محرّك القواعد المنشورة (بلا نشر) + `--diff` + `--json`. | تدقيق |
| tool/falsify_banned_users_codec.py · banned_users_codec_check.dart | تكذيب ومرآة لترميز سجلّ المحظورين (٧ طفرات · ٢٥ فحصاً). | تكذيب |
| tool/falsify_strings_guards.py | تكذيب — حرّاس الترجمة. | تكذيب |
| tool/falsify_rps_ambient.py | تكذيب — ٣ طفرات على إسكات مؤثرات حجر ورقة مقص. **وكشف أن `isPaused` كانت غير محروسة إطلاقاً.** | تكذيب |
| tool/falsify_report_evidence.py | تكذيب — منطق البلاغ بالدليل. | تكذيب |
| tool/falsify_live_accounts.py · verify_live_accounts.py | تكذيب وفحص على الحسابات الحيّة. | بيانات |
| tool/falsify_ambience_loudness.mjs · falsify_audio_per_sound_players.mjs · falsify_wall_collision_audio.mjs | تكذيب — مستويات الأصوات ومشغّلاتها الفردية واصطدام الجدار. | تكذيب |
| tool/falsify_how_to_play_translation.mjs · falsify_panel_strings_coverage.mjs · falsify_match_result_binding.mjs · falsify_room_integration.mjs · falsify_semantics_single_node.mjs · falsify_template_output_guard.mjs · falsify_reference_fixture_guard.mjs | تكذيب — ترجمة «كيف تلعب» وتغطية نصوص اللوحة وربط نتيجة المباراة وتكامل الغرفة ودلالة العقدة الواحدة وحارس مخرَج القالب. | تكذيب |
| tool/check_network_voice.py | تدقيق — حضور الغرفة ونغمة الاتصال ومستويات الصوت عبر العميل والخادم. **يفشل إن غاب الثابت** بدل أن يمرّ صامتاً. | تدقيق |
| tool/check_all_strings_covered.py · audit_missing_keys.py · audit_language_parity.py · audit_language_catalogs.py | تدقيق الترجمة: تغطية كل نصّ، ومفاتيح ناقصة، وتساوي اللغات. | تدقيق |
| tool/check_l10n_key_collisions.mjs | تدقيق تعارض مفاتيح الترجمة. التكرار بقيمة مختلفة عطل: نصّ كُتب ولم يُقرأ قطّ. | تدقيق |
| tool/check_orphan_audio_assets.mjs · falsify_orphan_audio_assets.mjs | تدقيق وتكذيب — أصول صوتية لا يشير إليها كود. | تدقيق |
| tool/check_audio_references.mjs | تدقيق — مراجع الأصوات. | تدقيق |
| tool/check_room_flows.py · check_social_flows.py · check_invite_notification.py · check_knock_wait_strings.py | تدقيق — تدفقات الغرف والاجتماعي والإشعارات ونصوص الانتظار. | تدقيق |
| tool/inspect_user_directory.mjs · inspect_live_rooms.mjs · inspect_game_sounds.py · inspect_bilingual.py · inspect_french.py · inspect_qs.py · inspect_scratch_sfx.py | تشخيص وقراءة — لا تفشل، تخبرك ما هو موجود. | تشخيص |
| tool/purge_birth_date.py | جرد + حذف — يقرأ `birthDate` من كل وثائق `users` ويحذفه بـ`--apply` مع نسخة احتياطية إلزامية. | بيانات |
| tool/repair_cp1256_mojibake.py · generate_cp1256_table.py | إصلاح وتوليد جدول الترميز. | إصلاح |
| tool/simulate_owner_absence.mjs | محاكاة — ٧ سيناريوهات لغياب المالك والانتقال/الحذف. | محاكاة |
| tool/check_version_consistency.dart · check_release_readiness.dart · check_release_apk.dart · check_worker_health.dart | فحوص الإصدار والجاهزية والناتج المبني وصحة Worker المنشور. **الأخيران يحتاجان شبكة/بناءً فلا يصلحان لفحص مصدري.** | تدقيق |
| tool/quiz_category_manager.py | إدارة فئات أسئلة صراع العباقرة. | بيانات |

**الرابع عشر: مجلدات محتوى ووثائق وبيانات**
----------------------------------------

| المجلد | ما فيه | ملاحظة |
|---|---|---|
| docs/ | ٣١ ملفاً: خرائط وتحليل أخطاء وأدلة (`إصلاح_أخطاء_كرة_الهدف_AR.md` · `إصلاح_خطأ_حجر_ورقة_مقص_AR.md` · `التحليل_وخطة_الترقية_البصرية_AR.md` · `تدقيق مولد الألعاب.md` · `تشغيل_الاختبارات_على_Windows.md` · `تقرير_تقييم_GamePlanet.md` · `ويندوز_أين_يذهب_ملف_APK_AR.md` · `incident_2026-09-18_git_object_loss_AR.md` · `game planet map.txt`) | `docs/game planet map.txt` **نسخة قديمة من هذه الخريطة** — اعتبر هذا الملف (`PROJECT_MAP.md`) هو المرجع. |
| docs/imported_games/ | وثائق كل لعبة مستوردة: القواعد · تتبّع القواعد · تقرير البوابة · جاهزية ما قبل النشر · أسئلة مفتوحة | تُنشئها أدوات الاستيراد. |
| docs/future_games/ | تصاميم ألعاب مستقبلية. | مرجع لا كود. |
| questions/ | بنك أسئلة صراع العباقرة: `finance/` و`languages/` بخمس لغات، و`prompts/`، و`quiz_category_manager.py` | **١٥ ملفاً.** المحتوى يُقرأ من الخادم، فلا تعدّل المفاتيح بلا مزامنة. **و`languages/spanish_legacy_backup.json` فُرِّد ٢٠٢٦-١٠-٠٧**: كان **٣٠٠٠ مدخل وهي ١١٠ أسئلة فقط**، مكرّرة بمعدّل ٢٧٫٣ مرة **بترتيب الخيارات وحده** (بصمة محتوى واحدة لكل سؤال) ⇒ صار ١١٠ مدخلاً، والحجم **١٠٥٨٧٠٣ ← ٣٦٩٩٩ بايت**، وبصمات المحتوى **١١٠ قبل و١١٠ بعد** (لا سؤال ضائع). **ودرس يُقيَّد:** هذا النمط — تضخيم ملف الأسئلة بتبديل ترتيب الخيارات — يُنتجه مولّد الأسئلة، **فحجم الملف ليس دليل وفرة**. افحص العدد الفريد قبل أن تعتدّ به. |
| tools/ | مجلد **مختلف** عن `tool/`: `ambient/` (٣ سكربتات توليد صوت محيط) · `goalball/` (سكربتات توليد الرميات) · `publish_internal_assets.ps1` · `package_name_check.html` | **يُودَع فيه `.py` فقط**؛ ملفات `.wav` المولّدة نواتج وسيطة ومحجوبة في `.gitignore`. |
| DarkIsland_Audio_Scripts/ | ٨ مجلدات مرقّمة: المناطق · الأرقام والوحدات · العبارات الديناميكية · أحداث اللعبة · البطاقات والعناصر · الأخطاء والرفض · التلميحات والأنماط · نهاية اللعبة | مواد صوتية خام لجزيرة الظلام. |
| tests/ | `test_profile_setup_accessibility.py` | **مختلف عن `test/`.** اختبار بايثون لا يشغّله `flutter test`. |
| releases/ | نسخ APK المنشورة (مثل `GamePlanet-1.0.5+7.apk`) | **محجوب في `.gitignore`** — ناتج توزيع لا مصدر. |
| release-signing-secrets/ | `README.txt` · `gameplanet-release.jks` · `key.properties` | **أسرار التوقيع. محجوبة في `.gitignore` بشكل صحيح ومؤكَّد.** عند تسليم المشروع لأي طرف آخر: انقل الملكية رسمياً أو أزل المجلد. |
| .audit/ | أدوات تشخيص (`*.py` · `*.sh` · `*.rules`) وبيانات تشغيل | **يُودَع `.py`/`.sh`/`.rules` فقط.** `users.json` وكل `.json`/`.log`/`.txt` محجوبة لأنها تحمل بيانات مستخدمين حقيقيين. |
| .game-import-backups/ | نسخ احتياطية يأخذها المولّد قبل تعديل أي ملف مشترك | **محجوب** — لا مكان له في المستودع. |

**الخامس عشر: ملفات لا تعدّلها يدوياً**
-----------------------------------

لا تعدّل يدوياً: build/، .dart_tool/، android/.gradle/، android/.kotlin/، agora_token_worker/node_modules/، agora_token_worker/tmp/، .game-import-backups/، .backup-*/، .git.damaged-*/، .flutter-plugins-dependencies، pubspec.lock، package-lock.json، GeneratedPluginRegistrant.java، generated_plugin_registrant.cc/h، generated_plugins.cmake، gradle-wrapper.jar، أي `*.js.map`، أو أي APK داخل build/ أو releases/. هذه نتائج بناء أو ملفات مشتقة؛ التعديل فيها يضيع في البناء التالي.

كذلك لا تعدّل يدوياً markers التالية عند إضافة لعبة بواسطة المولّد:

- GAME_IMPORT:ROOM_TYPES في shared/models/room.dart.
- GAME_IMPORT:CATALOG في shared/models/game_definition.dart.
- GAME_IMPORT:IMPORTS وGAME_IMPORT:REGISTRATIONS في imported_games_registry.dart.
- GAME_IMPORT:IMPORTS وGAME_IMPORT:ROUTES وGAME_IMPORT:EXPORTS في Worker registry.
- GAME_IMPORT:DO_BINDINGS وGAME_IMPORT:MIGRATIONS في wrangler.toml.

**طريقة تعديل آمنة لأي ميزة**
-------------------------

1. اكتب ما تريد تغييره بجملة دقيقة، مثال: "أريد أن يسمع كل اللاعبين صوت بلوغ 66 في 99".
2. ارجع إلى جدول "أريد تغيير ماذا؟" واختر الملفات الأساسية فقط.
3. إذا كان الأمر متعلقاً باللعبة، عدّل Worker واختباره أولاً، ثم Flutter ونصه/صوته.
4. إن عدلت بيانات Firestore أو صلاحية، راجع firestore.rules واختبر حسابين.
5. نفّذ من جذر المشروع: flutter analyze ثم flutter test.
6. إن أضفت أو حدّثت لعبة مستوردة، نفّذ أولاً `node tool/check_game_import_readiness.mjs --id <id> --run` ثم أكمل قائمة التحقق البشرية التي ينشئها التقرير.
7. إن عدلت Worker، انتقل إلى agora_token_worker ونفّذ npm run test:goalball-bots وnpm run test:ninety-nine وnpm run test:imported-games، ثم فقط عند النجاح والتقرير والحسابين وTalkBack نفّذ `npm run deploy` (وليس `npx wrangler deploy` وحدها).
8. ابنِ APK Debug بالملف دليل_أوامر_مولد_الألعاب_الموحد_Windows.txt واختبر السلوك الحقيقي على هاتفين وTalkBack عندما تؤثر الميزة في الصوت أو الإتاحة أو الاتصال.
9. **وقبل الدفع، شغّل الحرّاس:** `bash tool/run_dart_checks.sh` · `bash tool/run_flutter_checks.sh` · `bash tool/run_python_checks.sh` · `bash tool/run_worker_tests_with_timeout.sh` — وكلها تفشل عند **كسر جديد** وحده، فالمعروف الكسر مُصرَّح به في ملفات خط الأساس.

**تذكير نهائي**
------------

واجهة الغرفة المشتركة هي room_detail_screen.dart، والبيانات الدائمة للغرف هي firestore_rooms_repository.dart، والسلطة الفورية للألعاب هي Worker، وسجل الألعاب المستقبلية هو المولّد `tool/game_generator.mjs`. إذا حافظت على هذا الفصل فلن تحتاج إلى نسخ واجهة الغرفة أو إعادة كتابة الخصوصية والميكروفون والدعوات كل مرة تضيف فيها لعبة جديدة.
</USER_REQUEST>
<ADDITIONAL_METADATA>
The current local time is: 2026-10-07T22:00:14+01:00
</ADDITIONAL_METADATA>
