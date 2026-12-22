# دليل التحديث الداخلي عبر Cloudflare Pages

هذا هو الدليل المعتمد للتحديث الداخلي في GamePlanet بعد اختيار Cloudflare Pages بدل Cloudflare R2. لا تحتاج هذه الطريقة إلى بطاقة R2، ولا تحتاج إلى حساب SHA-256 يدويًا.

## الفكرة

تستبدل الملف الصوتي داخل المشروع، ثم تشغّل سكربتًا واحدًا. السكربت ينسخ الأصول إلى مجلد مؤقت، يحسب الحجم والبصمة تلقائيًا، ينشرها إلى Cloudflare Pages، ثم يرسل manifest إلى Worker. التطبيق يقرأ manifest وينزّل النسخة الجديدة عند ظهورها.

النسخة المحلية تبقى fallback داخل APK، أما النسخة الداخلية فتُحفظ داخل تخزين التطبيق بعد تنزيلها والتحقق منها.

## المفتاح الصحيح

استخدم نفس المفتاح السابق تمامًا:

```text
MAINTENANCE_ADMIN_TOKEN
```

هذا المفتاح يستخدمه Worker لكل من:

| الاستخدام | المسار |
|---|---|
| الصيانة والتحديث الإجباري | `POST /v1/admin/maintenance` |
| تحديث الأصول الداخلي | `POST /v1/admin/assets` |

لا تستخدم مفتاح Firebase أو مفتاحًا خاصًا بـR2، ولا تضع القيمة داخل أي ملف.

## الإعداد الأول مرة واحدة

من مجلد Worker نفّذ إنشاء مشروع Pages مباشر الرفع:

```powershell
cd C:\Users\Oussa\StudioProjects\GamePlanet-1.10.17+33-source\agora_token_worker
npx wrangler pages project create gameplanet-internal-assets
```

عند السؤال عن اسم المشروع استخدم:

```text
gameplanet-internal-assets
```

وعند السؤال عن الفرع الإنتاجي استخدم:

```text
production
```

إذا كان المشروع موجودًا مسبقًا، لا تنشئه مرة أخرى.

بعد ذلك انشر Worker الجديد من مجلد `agora_token_worker`:

```powershell
npx wrangler deploy
```

هذا النشر مطلوب لأن Worker أصبح يحفظ manifest، بينما ملفات الأصول نفسها ستُنشر على Pages. لا يحتاج Worker إلى إعادة نشر عند كل تغيير صوت.

## تحديث صوت واحد

استبدل الملف في مساره المعتاد، مثل:

```text
assets/audio/voice/microphone_opened.mp3
```

ثم من جذر المشروع شغّل:

```powershell
powershell -ExecutionPolicy Bypass -File `
  .\tools\publish_internal_assets.ps1 `
  -Path "assets/audio/voice/microphone_opened.mp3"
```

سيطلب السكربت `MAINTENANCE_ADMIN_TOKEN` بطريقة مخفية. بعد إدخاله، يتولى تلقائيًا:

1. تجهيز نسخة Pages من مجلد الأصول.
2. حساب حجم كل ملف وبصمته SHA-256.
3. نشر الأصول إلى مشروع Pages.
4. قراءة manifest الحالي من Worker.
5. إنشاء إصدار جديد مثل `assets-2` أو `assets-3`.
6. إرسال manifest الجديد إلى Worker.

لا تكتب الرابط ولا البصمة ولا الحجم بنفسك.

## تحديث عدة أصوات

يمكن تمرير عدة مسارات، وسيُنشر مجلد الأصول كاملًا مع manifest متسق:

```powershell
powershell -ExecutionPolicy Bypass -File `
  .\tools\publish_internal_assets.ps1 `
  -Path `
    "assets/audio/voice/microphone_opened.mp3", `
    "assets/audio/rooms/door_open.mp3"
```

يمكن أيضًا تشغيل السكربت بلا `-Path` لنشر كل الأصول المدعومة:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\publish_internal_assets.ps1
```

## تغيير اسم مشروع Pages أو رابطه

القيم الافتراضية هي:

```text
Pages project: gameplanet-internal-assets
Pages URL: https://gameplanet-internal-assets.pages.dev
```

إذا كان اسم المشروع مختلفًا، مرّره إلى السكربت:

```powershell
powershell -ExecutionPolicy Bypass -File `
  .\tools\publish_internal_assets.ps1 `
  -PagesProjectName "اسم-مشروع-Pages" `
  -PagesBaseUrl "https://اسم-مشروع-Pages.pages.dev" `
  -Path "assets/audio/voice/microphone_opened.mp3"
```

## ماذا يرى المستخدم؟

بعد إرسال manifest، يفحص التطبيق الإصدار الجديد عند تسجيل الدخول وكل 15 دقيقة تقريبًا. تظهر له نافذة قابلة للوصول تقول إن هناك تحديثًا داخليًا للأصوات والملفات. عند الضغط على «تحديث الآن» يُنزّل التطبيق الملفات، ويتحقق من سلامتها، ثم يطلب إغلاق التطبيق وإعادة فتحه.

إذا كان المستخدم داخل غرفة، يحفظ التطبيق الغرفة وحالة الصوت. عند إعادة الفتح خلال نافذة الخادم يحاول العودة إلى الغرفة نفسها. إذا انتهت المهلة أو لم تعد العضوية موجودة، يعود إلى الصفحة الرئيسية.

## إذا لم يعمل الأمر

| الرسالة | المعنى |
|---|---|
| `404 not_found` عند manifest | Worker الجديد لم يُنشر بعد. |
| خطأ Pages project not found | نفّذ إنشاء مشروع Pages مرة واحدة أو صحح `-PagesProjectName`. |
| `401 unauthorized` | المفتاح ليس قيمة `MAINTENANCE_ADMIN_TOKEN` السابقة. |
| لا تظهر نافذة التحديث | المستخدم لم يثبت بعد Release التي تحتوي محرك التحديث الداخلي، أو لم يحن الفحص الدوري. |
| فشل تنزيل ملف | تحقق من أن نشر Pages اكتمل وأن الرابط العام يفتح الملف. |

## ما الذي لا يحتاجه هذا المسار؟

لا تحتاج إلى تفعيل R2، ولا إلى إضافة بطاقة، ولا إلى إنشاء `ASSET_BUCKET`، ولا إلى نسخ الأصوات إلى موقع خارجي يدويًا. السكربت يرفعها إلى Pages باستخدام Wrangler.

لا تُشغّل `npx wrangler r2 bucket create` لهذا التصميم؛ ذلك يخص المسار القديم الذي تم التخلي عنه.

## ملاحظات مهمة

هذا النظام مخصص للأصوات والصور والملفات التي يعرفها التطبيق مسبقًا. تغيير كود Dart أو منطق الغرف أو Firebase أو Agora يحتاج APK جديدًا. كما أن صوت إشعار Android في الخلفية يظل الأفضل أن يكون داخل APK في `android/app/src/main/res/raw`، حتى لو أمكن تحديث صوت التشغيل داخل التطبيق عبر Pages.

### مراجع

[1]: https://developers.cloudflare.com/pages/get-started/direct-upload/ "Cloudflare Pages Direct Upload"
[2]: https://developers.cloudflare.com/pages/platform/limits/ "Cloudflare Pages limits"
