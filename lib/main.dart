import 'dart:ui' as ui;

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/app/gameplanet_app.dart';
import 'src/core/calls/call_notifications_service.dart';
import 'src/core/firebase/firebase_runtime.dart';
import 'src/core/voice/voice_foreground_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  // يضمن تسجيل الـ plugins في عزلة الخلفية على Android.
  try {
    ui.DartPluginRegistrant.ensureInitialized();
  } catch (_) {
    // بيئة اختبار قد لا تحتوي DartPluginRegistrant؛ نتابع بدون كسر.
  }
  await initializeFirebase();
  final data = message.data;
  final type = data['type'] as String?;
  if (type == 'incoming_call') {
    final callId = (data['callId'] as String?) ?? '';
    final callerId = (data['callerId'] as String?) ?? '';
    final callerDisplayName = (data['callerDisplayName'] as String?) ?? 'مستخدم';
    final recipientLang = data['recipientLanguage'] as String?;
    await CallNotificationsService.showIncomingCallNotification(
      callId: callId,
      callerId: callerId,
      callerDisplayName: callerDisplayName,
      recipientLanguageHint: recipientLang,
    );
  } else if (type == 'call_canceled') {
    final callId = (data['callId'] as String?) ?? '';
    await CallNotificationsService.cancelIncomingCallNotification(callId);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  // ترتيب صحيح: تهيئة Firebase أولاً ثم منفذ الخلفية ثم خدمة الصوت.
  final firebaseRuntime = await initializeFirebase();

  // ── Firebase Crashlytics ────────────────────────────────────────────────
  // يُفعَّل تجميع التقارير في وضع الإنتاج فقط (غير Debug). في الاختبارات
  // وبيئة التطوير لا يُرسل شيء، ولا يفشل التطبيق إن لم يكن Firebase جاهزاً.
  // **ولا تُسجَّل أي بيانات حساسة:** لا رموز مصادقة ولا معرّفات جلسة Agora ولا
  // نصّ رسائل — التقرير يقتصر على الأثر التقني (نوع الخطأ ومكدّس الاستدعاء).
  if (firebaseRuntime.isReady && !kDebugMode) {
    try {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
        !kDebugMode,
      );
      // ربط أخطاء Flutter الإطار (Framework errors) بـ Crashlytics.
      FlutterError.onError =
          FirebaseCrashlytics.instance.recordFlutterFatalError;
      // ربط الأخطاء غير المتزامنة (Zone errors) بـ Crashlytics.
      ui.PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    } catch (_) {
      // لا نفشل التطبيق إذا تعذّر إعداد Crashlytics.
    }
  } else if (kDebugMode) {
    // في وضع Debug نُبقي على عرض الأخطاء الافتراضي.
    FlutterError.onError = FlutterError.presentError;
  }

  FlutterForegroundTask.initCommunicationPort();
  await VoiceForegroundService.initialize();
  await CallNotificationsService.initialize();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  runApp(
    ProviderScope(
      overrides: [firebaseRuntimeProvider.overrideWithValue(firebaseRuntime)],
      child: const GamePlanetApp(),
    ),
  );
}
