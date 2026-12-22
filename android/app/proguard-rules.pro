# ─────────────────────────────────────────────────────────────────────────────
# ProGuard / R8 rules for GamePlanet (com.oussama.gameplanet)
#
# قواعد حماية الأصناف التي يحتاجها التطبيق في وقت التشغيل، لمنع R8 من
# إزالة أو إعادة تسمية أصناف تُحمَّل انعكاسياً (reflection) أو عبر JNI.
# ─────────────────────────────────────────────────────────────────────────────

# ── Agora RTC SDK ────────────────────────────────────────────────────────────
# Agora يحمّل أصنافاً أصلية عبر JNI ويستخدم reflection داخلياً.
-keep class io.agora.** { *; }
-dontwarn io.agora.**

# ── flutter_foreground_task ──────────────────────────────────────────────────
# TaskHandler يُحمَّل انعكاسياً عبر اسم الصنف في Dart.
-keep class com.pravera.flutter_foreground_task.** { *; }
-dontwarn com.pravera.flutter_foreground_task.**

# ── just_audio ───────────────────────────────────────────────────────────────
-keep class com.ryanheise.just_audio.** { *; }
-dontwarn com.ryanheise.just_audio.**

# ── record (audio recorder) ──────────────────────────────────────────────────
-keep class com.llfbandit.record.** { *; }
-dontwarn com.llfbandit.record.**

# ── flutter_tts ──────────────────────────────────────────────────────────────
# الحزمة الفعلية في flutter_tts 4.2.5 هي com.eyedeadevelopment.fluttertts
# (وليست com.tundem كما في إصدارات قديمة) — والخطأ هنا يترك محرّك النطق بلا
# حماية فيعيد R8 تسميته ويصمت الإعلان الصوتي في نسخة الإصدار.
-keep class com.eyedeadevelopment.fluttertts.** { *; }
-dontwarn com.eyedeadevelopment.fluttertts.**

# ── Firebase / Firestore / Messaging / Crashlytics ───────────────────────────
# Firebase يستخدم reflection و protobuf وJNI extensively.
-keep class com.google.firebase.** { *; }
-keep class com.google.firebase.crashlytics.** { *; }
-keep class com.google.firebase.firestore.** { *; }
-keep class com.google.firebase.messaging.** { *; }
-dontwarn com.google.firebase.**

# Gson / protobuf (تستخدمها بعض مكتبات Firebase)
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes EnclosingMethod
-keepattributes InnerClasses

# ── Annotations ──────────────────────────────────────────────────────────────
-keepattributes RuntimeVisibleAnnotations
-keepattributes RuntimeInvisibleAnnotations
-keepattributes RuntimeVisibleParameterAnnotations
-keepattributes RuntimeInvisibleParameterAnnotations

# ── Native JNI callbacks ─────────────────────────────────────────────────────
-keepclasseswithmembernames class * {
    native <methods>;
}

# ── Enum values (تُستخدم عبر valueOf) ───────────────────────────────────────
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# ── Parcelable (ينتقل بين العمليات عبر reflection) ──────────────────────────
-keep class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator *;
}

# ── WebView (يستخدمه بعض plugins) ───────────────────────────────────────────
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# ── Flutter engine (no removal) ──────────────────────────────────────────────
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# ── Crashlytics: أسماء الملفات وأرقام الأسطر ────────────────────────────────
# بدون هذين السطرين تُرسَل آثار الأعطال بأسماء أصناف مُعاد تسميتها وبلا أرقام
# أسطر، فيصل التقرير إلى Firebase Console غير قابل للقراءة. وملف الـmapping
# يرفعه إضافة Crashlytics تلقائياً عند البناء بـ`--release`.
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
