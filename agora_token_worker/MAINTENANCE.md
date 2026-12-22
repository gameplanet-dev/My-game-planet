# نظام صيانة وتحديث GamePlanet

## الإعداد الأول

أضف سر التحكم الإداري مرة واحدة إلى Cloudflare، ولا تضعه في `wrangler.toml` أو داخل تطبيق Flutter:

```bash
npx wrangler secret put MAINTENANCE_ADMIN_TOKEN
```

القيمة يجب أن تكون طويلة وعشوائية، ويحفظها المطور في مدير أسرار آمن.

## بدء الصيانة وإرسال الإعلان

بعد نشر نسخة التطبيق الجديدة إلى المتجر أو قبل إعادة تشغيل الخادم، أرسل الطلب التالي إلى Worker بعد استبدال `ADMIN_TOKEN`:

```bash
curl -X POST "https://gameplanet-agora-token.oussamma6767.workers.dev/v1/admin/maintenance" \
  -H "Authorization: Bearer ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "maintenance": true,
    "minimumSupportedVersion": "1.0.0",
    "latestVersion": "1.0.0",
    "updateUrl": "https://play.google.com/store/apps/details?id=com.oussama.gameplanet",
    "maintenanceMessage": "سيتم إعادة تشغيل خادم GamePlanet. يرجى الخروج من التطبيق الآن.",
    "updateMessage": "يوجد تحديث جديد. حدّث التطبيق إلى آخر إصدار لاستخدام GamePlanet."
  }'
```

يكتب Worker حالة الصيانة في Durable Object ويرسل إعلانًا إلى موضوع FCM باسم `gameplanet_maintenance`. الأجهزة التي فعّلت الإشعارات تستقبل التنبيه، وتطبيق مفتوح يعرض الإعلان الصوتي البرمجي `maintenance_started.mp3` إذا أضيف الملف إلى `assets/audio` وإلى موارد Android المناسبة.

## بعد انتهاء التحديث

بعد التأكد من أن النسخة الجديدة منشورة ومتاحة، أوقف الصيانة وارفع الحد الأدنى للإصدار عند الحاجة:

```bash
curl -X POST "https://gameplanet-agora-token.oussamma6767.workers.dev/v1/admin/maintenance" \
  -H "Authorization: Bearer ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "maintenance": false,
    "minimumSupportedVersion": "1.0.0",
    "latestVersion": "1.0.0",
    "updateUrl": "https://play.google.com/store/apps/details?id=com.oussama.gameplanet"
  }'
```

عند إصدار نسخة لاحقة مثل `1.0.1`، ابنِ التطبيق مع `version: 1.0.1+2`، ثم اجعل `latestVersion` و`minimumSupportedVersion` مساويين لـ `1.0.1` بعد نشرها إذا أردت منع `1.0.0` نهائيًا.

## ملاحظات مهمة

وضع الصيانة لا يغلق عملية Android بالقوة؛ النظام يمنع التطبيقات عادةً من قتل نفسها في الخلفية. لكنه يوقف جلسة GamePlanet على مستوى التطبيق، يفصل الصوت، يسجل الخروج عند اكتشاف الحالة، ويعرض شاشة الصيانة عند العودة أو إعادة الفتح. أما التطبيق الموجود في الخلفية فيستقبل إشعار FCM بنغمة النظام أو بنغمة `maintenance_started` بعد إضافة الملف.

لا يحتاج مسار حالة الصيانة إلى تعديل Firestore Rules أو بنية قاعدة البيانات. المطلوب نشر Worker مع ربط Durable Object الجديد، وضبط `MAINTENANCE_ADMIN_TOKEN`، ثم ضبط رابط المتجر الحقيقي في `updateUrl` بعد توفر صفحة التطبيق.
