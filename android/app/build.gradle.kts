import java.io.FileInputStream
import java.util.Properties

val keystorePropertiesFile = rootProject.file("../release-signing-secrets/key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
}

android {
    namespace = "com.oussama.gameplanet"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.oussama.gameplanet"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // ملاحظة: قصر البناء على ARM64 **لا** يتم هنا بـ`ndk.abiFilters` —
        // جرّبناها ولم تُرشّح ملفات `.so` القادمة من AAR (Agora). الآلية
        // الفعّالة هي `packaging.jniLibs.excludes` أدناه، مع
        // `--target-platform android-arm64` لبناء محرّك Flutter.
    }

    signingConfigs {
        // مفتاح debug ثابت داخل المستودع الخاص: بصمة SHA ثابتة لكل بناءات
        // CI التجريبية حتى يبقى تسجيل دخول Google عاملًا بعد تسجيل البصمة
        // في Firebase. لا يوقّع أي إصدار إنتاجي، وكلمة سره القياسية android.
        getByName("debug") {
            storeFile = file("debug.keystore")
            storePassword = "android"
            keyAlias = "androiddebugkey"
            keyPassword = "android"
        }
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = rootProject.file("../release-signing-secrets/gameplanet-release.jks")
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            if (keystorePropertiesFile.exists() && rootProject.file("../release-signing-secrets/gameplanet-release.jks").exists()) {
                signingConfig = signingConfigs.getByName("release")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        debug {
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }

    packaging {
        jniLibs {
            excludes += listOf(
                "**/libagora_clear_vision_extension.so",
                "**/libagora_content_inspect_extension.so",
                "**/libagora_face_capture_extension.so",
                "**/libagora_face_detection_extension.so",
                "**/libagora_lip_sync_extension.so",
                "**/libagora_segmentation_extension.so",
                "**/libagora_video_av1_encoder_extension.so",
                "**/libagora_video_encoder_extension.so",
                "**/libagora_video_quality_analyzer_extension.so",

                // ARM64 فقط — نسخة صريحة.
                //
                // **لماذا هنا لا `ndk.abiFilters`؟** سياسة `ndk.abiFilters` لا
                // تمسّ ملفات `.so` الجاهزة القادمة من AAR (وهي كلها من Agora
                // هنا: `libagora-*` · `libAosl` · `libvideo_dec` · `libiris_*`
                // · `libdartjni`). المتغيّر `--target-platform android-arm64`
                // يحكم محرّك Flutter وحده (`libflutter.so`/`libapp.so` وهما
                // فعلاً arm64 وحدها). النتيجة قبل هذا الإصلاح: APK بحجم
                // ‎177MB‎ يحمل ثلاث معماريات، اثنتان منها لا تعمل على أي جهاز
                // مستهدف. `jniLibs.excludes` هي الآلية التي ترشّح الـAAR فعلاً.
                //
                // الفحص: `unzip -l app-release.apk | grep 'lib/'` يجب أن يُظهر
                // `arm64-v8a` وحدها. لا تحذف هذا بلا قياس — يعود الحجم للتضخّم
                // صامتاً.
                "**/armeabi-v7a/**",
                "**/x86/**",
                "**/x86_64/**"
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
