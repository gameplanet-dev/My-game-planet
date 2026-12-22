// سكربت تحقّق يُشغَّل من سطر الأوامر: الطبع على stdout هو مُخرَجه المقصود،
// فقاعدة `avoid_print` موجَّهة لشيفرة الإنتاج لا لأداة مخرجاتها هي الطبع.
// ignore_for_file: avoid_print
// حارس **طبقة مشاركة صوت الهاتف الأصلية** — البيان، والخدمة الأمامية، والخدمة.
//
// ── لماذا وُجد؟ ───────────────────────────────────────────────────────────
// حارس الحوار (`phone_audio_dialog_shape_check.dart`) كان أخضر تماماً — كل العقود
// الستّة سليمة — **والميزة لا تعمل**. والحوار كان يقول «تم تفعيل مشاركة الصوت»
// عن حقّ: هو لا يعرف ما بعد نداء الخدمة. فالعطل كله كان في طبقة لم يقسها حارس:
//
//   ١. **البيان**: `android:foregroundServiceType` كان `microphone|dataSync`
//      بلا `mediaProjection`. وأندرويد ١٤+ يرمي في اللحظة التي يوافق فيها
//      المستخدم `SecurityException: Media projections require a foreground
//      service of type ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION`
//      — في خيط نشاط SDK لا في خيط Dart، أي **سقوط التطبيق بلا رسالة**.
//   ٢. **النشر**: لم يكن `publishScreenCaptureAudio` يُضبط أبداً. وتوثيق SDK
//      صريح: بدونه يُلتقط الصوت على الجهاز **ولا يصل إلى الغرفة**. صمت تام مع
//      أن كل شيء يبدو ناجحاً.
//   ٣. **المستوى**: `updatePhoneAudioVolume` كان جسمها **فارغاً**، فالمنزلق
//      يُعرض ويُنطق ويُحرَّك ولا يغيّر شيئاً.
//   ٤. **الإذن**: `onPermissionError` لم يكن مُعالَجاً، فالرفض يمرّ صامتاً.
//   ٥. **الترتيب**: الخدمة الأمامية يجب أن تقوم **قبل** `startScreenCapture`
//      لا بعده — وإلا وقع السقوط أعلاه.
//
// **والدرس:** «الحارس أخضر» لا تعني «الميزة تعمل». تعني «ما يقيسه الحارس سليم».
// فكل ما لا يقيسه أحد هو حيث يعيش العطل.
//
// ── الإبطال ───────────────────────────────────────────────────────────────
// كل فحص له حالة مصابة **مشتقّة من الضابط السليم بتعديل واحد** — فالإثبات أن
// الحارس يرى العطل، لا أن الكود الحالي يمرّ.
//
// ── تحديث ما قبل الإطلاق: العقد صار «تطابق الأنواع» ─────────────────────
// كان الفحص يشترط `mediaProjection` على خدمتنا. وبقراءة حزمة Agora نفسها
// (`io.agora.rtc:full-screen-sharing` ← `AndroidManifest.xml`) تبيّن أنها تعلن
// خدمتها `MediaProjectionMgr$LocalScreenSharingService` بنوع `mediaProjection`
// وتُشغّلها هي. فإعلانه عندنا **تصريح زائد** يفتح مراجعة «التقاط الشاشة» في
// Play، وتمريره في `serviceTypes` يعرّضنا لـSecurityException على أندرويد ١٤+
// لأن خدمتنا لا تُشغَّل بهذا النوع. فصار الفحص يقيس **تطابق ما يمرّره Dart مع
// ما يعلنه البيان** — وهو الشرط الحقيقي لمنع السقوط — ويرفض أيضاً النوعين
// الزائدين (`mediaProjection` و`dataSync`) لأن كلاً منهما يجرّ تصريحاً ومراجعة
// بلا مقابل وظيفي.
//
// التشغيل: `dart tool/phone_audio_service_shape_check.dart`
// الخروج بغير صفر عند أي انحراف.
import 'dart:io';

import 'phone_audio_dialog_shape_check.dart' show functionBody, stripComments;

/// مخالفة واحدة في طبقة الخدمة.
class PhoneAudioServiceViolation {
  const PhoneAudioServiceViolation(this.code, this.message);

  /// مُعرّف ثابت يُستعمل في الاختبار والطباعة.
  final String code;

  /// وصف عربي يشرح **لماذا** هذا عطل لا «سطر ناقص».
  final String message;

  @override
  String toString() => '[$code] $message';
}

/// المصادر الثلاثة التي تُقاس عليها الطبقة الأصلية.
class PhoneAudioSources {
  const PhoneAudioSources({
    required this.service,
    required this.foregroundService,
    required this.manifest,
  });

  /// `lib/src/core/voice/agora_voice_service.dart`
  final String service;

  /// `lib/src/core/voice/voice_foreground_service.dart`
  final String foregroundService;

  /// `android/app/src/main/AndroidManifest.xml`
  final String manifest;

  /// يقرأ الثلاثة من القرص — نقطة واحدة يشاركها الحارس والاختبار.
  factory PhoneAudioSources.fromRepo() => PhoneAudioSources(
    service: File(
      'lib/src/core/voice/agora_voice_service.dart',
    ).readAsStringSync(),
    foregroundService: File(
      'lib/src/core/voice/voice_foreground_service.dart',
    ).readAsStringSync(),
    manifest: File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
  );
}

/// كتلة `<service …>` الخاصة بالخدمة الأمامية في البيان، أو `null`.
String? foregroundServiceElement(String manifest) {
  final stripped = stripComments(manifest);
  var searchFrom = 0;
  while (true) {
    final start = stripped.indexOf('<service', searchFrom);
    if (start < 0) return null;
    final end = stripped.indexOf('>', start);
    if (end < 0) return null;
    final element = stripped.substring(start, end + 1);
    if (element.contains('flutter_foreground_task')) return element;
    searchFrom = end + 1;
  }
}

/// الأنواع المعلنة في `android:foregroundServiceType` لكتلة خدمة بعينها.
///
/// تفصل بـ`|` كما يفعل أندرويد، وتُهمل الفراغات — فالمقارنة مع ما يمرّره Dart
/// تصير مقارنة مجموعات لا نصوص.
Set<String> declaredServiceTypes(String element) {
  final match = RegExp(
    r'android:foregroundServiceType\s*=\s*"([^"]*)"',
  ).firstMatch(element);
  if (match == null) return <String>{};
  return match
      .group(1)!
      .split('|')
      .map((type) => type.trim())
      .where((type) => type.isNotEmpty)
      .toSet();
}

/// الأنواع التي تمرّرها الخدمة الأمامية في `ForegroundServiceTypes.X`.
Set<String> usedServiceTypes(String foreground) => RegExp(
  r'ForegroundServiceTypes\.(\w+)',
).allMatches(foreground).map((match) => match.group(1)!).toSet();

/// يفحص الطبقة الأصلية ويُعيد المخالفات (فارغة = سليم).
List<PhoneAudioServiceViolation> auditPhoneAudioService(
  PhoneAudioSources sources,
) {
  final violations = <PhoneAudioServiceViolation>[];
  void add(String id, String message) =>
      violations.add(PhoneAudioServiceViolation(id, message));

  final service = stripComments(sources.service);
  final foreground = stripComments(sources.foregroundService);

  // ── (١) البيان يعلن الميكروفون ولا يدّعي التقاط الشاشة ─────────────────
  //
  // **تعديل مقصود بعد قراءة حزمة Agora نفسها:** `io.agora.rtc:full-screen-sharing`
  // تعلن في `AndroidManifest.xml` الخاص بها:
  //     <service android:name=".MediaProjectionMgr$LocalScreenSharingService"
  //              android:foregroundServiceType="mediaProjection" />
  // فالنوع الذي يحتاجه الالتقاط موجود في خدمة Agora لا في خدمتنا. وإعلانه عندنا
  // صار **تصريحاً زائداً**: يفتح على التطبيق مراجعة «التقاط الشاشة» في Play،
  // ويُبقي تمرير النوع في `serviceTypes` عرضةً لـSecurityException على ١٤+.
  // فالفحص الآن يقيس ما يمنع السقوط فعلاً: **تطابق الأنواع بين البيان وDart**.
  final element = foregroundServiceElement(sources.manifest);
  if (element == null) {
    add(
      'manifest_service_type_missing',
      'لا كتلة `<service>` للخدمة الأمامية في البيان: لا يمكن التأكّد من نوعها '
      'إطلاقاً، وأندرويد ١٤+ يحتاج النوع معلناً على الخدمة نفسها.',
    );
  } else {
    final declared = declaredServiceTypes(element);
    final used = usedServiceTypes(foreground);

    if (!declared.contains('microphone')) {
      add(
        'manifest_service_type_missing',
        '`android:foregroundServiceType` لا يعلن `microphone`، والخدمة تُشغَّل '
        'بالنوع نفسه من Dart: أندرويد ١٤+ يرمي SecurityException عند '
        '`startForeground` — في خيط الخدمة، أي سقوط بلا رسالة مفهومة.',
      );
    }
    if (declared.contains('mediaProjection')) {
      add(
        'manifest_declares_projection',
        'خدمتنا تعلن `mediaProjection`، والالتقاط تديره خدمة Agora المستقلة '
        '(`LocalScreenSharingService`) المعلَنة في حزمة full-screen-sharing. '
        'فالتصريح هنا زائد: يفتح مراجعة التقاط الشاشة في Play بلا حاجة، ويجعل '
        'كل تشغيل للخدمة يطالب بنوع لا تستعمله.',
      );
    }
    if (declared.contains('dataSync')) {
      add(
        'manifest_declares_unused_data_sync',
        'خدمتنا تعلن `dataSync` ولا تزامن بيانات: مهمتها إبقاء المحادثة حيّة '
        'وبثّ نبضة كل ١٥ ثانية. وكل نوع معلن يجرّ تصريح `FOREGROUND_SERVICE_*` '
        'مقابلاً في Play Console بلا مقابل وظيفي.',
      );
    }

    // ── (٢) كل نوع يمرّره Dart معلن في البيان ────────────────────────────
    final undeclared = used.difference(declared);
    if (undeclared.isNotEmpty) {
      add(
        'undeclared_service_type',
        'الخدمة تمرّر ${undeclared.map((t) => '`$t`').join(' و')} في '
        '`serviceTypes` والبيان لا يعلنه. وأندرويد ١٤+ يرفض `startForeground` '
        'بهذا النوع: SecurityException في خيط الخدمة، وسقوط التطبيق بلا رسالة.',
      );
    }
  }

  // ── (٣) نجاح تشغيل الخدمة يُقاس لا يُفترض ─────────────────────────────
  if (!RegExp(r'Future<bool>\s+start\s*\(').hasMatch(foreground)) {
    add(
      'foreground_start_result_ignored',
      '`start` لا تُرجع نتيجة. ومشاركة الصوت تحتاج الخدمة قائمة **قبل** '
      'الالتقاط، فلا يصحّ أن يمضي المنادي على أمل أن الخدمة قامت.',
    );
  } else if (!foreground.contains('is ServiceRequestSuccess')) {
    add(
      'foreground_start_result_ignored',
      'نتيجة `startService` لا تُفحص: `start` قد تُرجع نجاحاً و`startForeground` '
      'لم يقع بعد، فيمضي الالتقاط بلا خدمة ويسقط التطبيق.',
    );
  }

  // ── (٤) صوت الالتقاط يُنشر في القناة ──────────────────────────────────
  if (!service.contains('publishScreenCaptureAudio: true')) {
    add(
      'capture_not_published',
      'لا `publishScreenCaptureAudio: true`: الصوت يُلتقط على الجهاز **ولا '
      'يصل إلى الغرفة أبداً**. وتوثيق SDK صريح أن الالتقاط وحده لا يكفي.',
    );
  }
  if (!service.contains('publishScreenCaptureAudio: false')) {
    add(
      'capture_not_unpublished',
      'لا `publishScreenCaptureAudio: false` عند الإيقاف: قد يصل صوت الهاتف '
      'إلى الغرفة بعد أن يظنّ المستخدم أنه أوقف المشاركة.',
    );
  }

  // ── (٥) مستوى الالتقاط يُمرَّر ─────────────────────────────────────────
  if (!service.contains('captureSignalVolume')) {
    add(
      'capture_volume_ignored',
      'لا `captureSignalVolume`: مستوى الالتقاط لا يُضبط، فمنزلق المستوى في '
      'الحوار يعرض ويُنطق **ولا يغيّر شيئاً**.',
    );
  }

  // ── (٦) رفض الإذن مُعالَج ─────────────────────────────────────────────
  if (!service.contains('onPermissionError') ||
      !service.contains('PermissionType.screenCapture')) {
    add(
      'permission_denial_unhandled',
      '`onPermissionError` غير مُعالَج لـ`PermissionType.screenCapture`. '
      'وتوثيق SDK: على أندرويد يُبلَّغ الرفض من هنا وحده — وبلا معالجته يبقى '
      '«تم تفعيل مشاركة الصوت» قائماً على رفض.',
    );
  }

  // ── (٧) الخدمة تُشغَّل **قبل** الالتقاط ───────────────────────────────
  final toggle = functionBody(service, 'togglePhoneAudioSharing');
  if (toggle == null) {
    add(
      'toggle_not_found',
      'لم يُعثر على جسم `togglePhoneAudioSharing`: لا يمكن قياس الترتيب ولا '
      'الفحوص التالية — ولا يُترك ذلك صامتاً.',
    );
  } else {
    final serviceIndex = toggle.indexOf('startPhoneAudioSharing');
    final captureIndex = toggle.indexOf('startScreenCapture');
    if (serviceIndex < 0) {
      add(
        'foreground_service_not_started',
        'لا نداء ل`startPhoneAudioSharing` داخل `togglePhoneAudioSharing`: '
        'الالتقاط يقع بلا خدمة أمامية من نوع `mediaProjection`.',
      );
    } else if (captureIndex >= 0 && serviceIndex > captureIndex) {
      add(
        'foreground_service_started_after_capture',
        'الخدمة الأمامية تُشغَّل **بعد** `startScreenCapture`. وأندرويد ١٤+ '
        'يشترطها قائمة **قبل** اللحظة التي يوافق فيها المستخدم — وإلا '
        '`SecurityException` في خيط SDK وسقوط التطبيق.',
      );
    }

    // ── (٨) المحرّك غير القائم = فشل صريح ───────────────────────────────
    if (!RegExp(r'if\s*\(\s*\w*engine\w*\s*==\s*null\s*\)')
        .hasMatch(toggle)) {
      add(
        'engine_null_check_missing',
        'لا فحص `if (engine == null)` في `togglePhoneAudioSharing`: نداء على '
        'محرّك غير قائم يُفترض نجاحاً بلا التقاط.',
      );
    } else if (!toggle.contains('return false;')) {
      add(
        'engine_null_check_missing',
        'فحص المحرّك موجود لكن لا `return false;` بعده: الفشل يُبتلع.',
      );
    }
  }

  // ── (٩) تغيير المستوى ينفّذ شيئاً ─────────────────────────────────────
  final volume = functionBody(service, 'updatePhoneAudioVolume');
  if (volume == null) {
    add(
      'volume_update_missing',
      'لا دالة `updatePhoneAudioVolume` — والحوار يناديها عند كل حركة شريط.',
    );
  } else if (!volume.contains('updateScreenCapture')) {
    add(
      'volume_update_empty',
      'جسم `updatePhoneAudioVolume` لا ينادي `updateScreenCapture`: شريط '
      'المستوى **يُعرض ويُنطق ويُحرَّك ولا يغيّر شيئاً**.',
    );
  }

  return violations;
}

// ── الإبطال ──────────────────────────────────────────────────────────────

const _baselineService = r'''
Future<bool> togglePhoneAudioSharing(bool enable, {int volume = 100}) async {
  final engine = _engine;
  if (engine == null) return false;
  if (!enable) {
    await engine.updateChannelMediaOptions(
      const ChannelMediaOptions(
        publishMicrophoneTrack: true,
        publishScreenCaptureAudio: false,
        autoSubscribeAudio: true,
      ),
    );
    await engine.stopScreenCapture();
    return true;
  }
  final serviceReady = await VoiceForegroundService.startPhoneAudioSharing(
    language: _foregroundLanguage,
  );
  if (!serviceReady) return false;
  try {
    await engine.startScreenCapture(
      ScreenCaptureParameters2(
        captureAudio: true,
        captureVideo: false,
        audioParams: ScreenAudioParameters(captureSignalVolume: _phoneAudioVolume),
      ),
    );
    await engine.updateChannelMediaOptions(
      const ChannelMediaOptions(
        publishMicrophoneTrack: true,
        publishScreenCaptureAudio: true,
        autoSubscribeAudio: true,
      ),
    );
    return true;
  } catch (_) {
    return false;
  }
}

Future<bool> updatePhoneAudioVolume(int volume) async {
  await _engine!.updateScreenCapture(
    ScreenCaptureParameters2(
      captureAudio: true,
      captureVideo: false,
      audioParams: ScreenAudioParameters(captureSignalVolume: volume),
    ),
  );
  return true;
}

void _register(RtcEngine engine) {
  final handler = RtcEngineEventHandler(
    onPermissionError: (permissionType) {
      if (permissionType == PermissionType.screenCapture) return;
    },
  );
}
''';

const _baselineForeground = r'''
static const List<ForegroundServiceTypes> _voiceServiceTypes =
    <ForegroundServiceTypes>[ForegroundServiceTypes.microphone];

static Future<bool> start({required AppLanguage language}) async {
  final result = await FlutterForegroundTask.startService(
    serviceId: 441,
    serviceTypes: _voiceServiceTypes,
  );
  return result is ServiceRequestSuccess;
}

static Future<bool> startPhoneAudioSharing({
  required AppLanguage language,
}) {
  return start(language: language);
}
''';

const _baselineManifest = r'''
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MICROPHONE" />
    <application>
        <service
            android:name="com.pravera.flutter_foreground_task.service.ForegroundService"
            android:foregroundServiceType="microphone"
            android:exported="false"
            android:stopWithTask="false" />
    </application>
</manifest>
''';

/// حالة إبطال: المصادر الثلاثة، وهل يجب أن تُلتقط المخالفة.
class PhoneAudioServiceCase {
  const PhoneAudioServiceCase(
    this.name,
    this.sources, {
    required this.mustBeCaught,
  });

  final String name;
  final PhoneAudioSources sources;

  /// `true` = عطل يجب التقاطه. `false` = ضابط سليم يجب ألّا يُلتقط.
  final bool mustBeCaught;
}

/// الضابط السليم: كل الفحوص التسعة تمرّ.
PhoneAudioSources cleanSources() => const PhoneAudioSources(
  service: _baselineService,
  foregroundService: _baselineForeground,
  manifest: _baselineManifest,
);

/// الحالات — مُصدَّرة ليستعملها اختبار العقد في `test/` بلا تكرار.
///
/// كل حالة مصابة = الضابط السليم **بتعديل واحد**، فيكون الفرق بين «يُلتقط»
/// و«يمرّ» سطراً واحداً لا ملفّين مختلفين.
List<PhoneAudioServiceCase> phoneAudioServiceFalsificationCases() {
  PhoneAudioSources mutate({
    String? service,
    String? foreground,
    String? manifest,
  }) => PhoneAudioSources(
    service: service ?? _baselineService,
    foregroundService: foreground ?? _baselineForeground,
    manifest: manifest ?? _baselineManifest,
  );

  return [
    PhoneAudioServiceCase(
      'البيان يعلن `mediaProjection` — تصريح زائد يفتح مراجعة التقاط الشاشة',
      mutate(
        manifest: _baselineManifest.replaceFirst(
          'android:foregroundServiceType="microphone"',
          'android:foregroundServiceType="microphone|mediaProjection"',
        ),
      ),
      mustBeCaught: true,
    ),
    PhoneAudioServiceCase(
      'البيان يعلن `dataSync` بلا استعمال — تصريح يثقل مراجعة Play',
      mutate(
        manifest: _baselineManifest.replaceFirst(
          'android:foregroundServiceType="microphone"',
          'android:foregroundServiceType="microphone|dataSync"',
        ),
      ),
      mustBeCaught: true,
    ),
    PhoneAudioServiceCase(
      'البيان لا يعلن `microphone` — سقوط عند `startForeground`',
      mutate(
        manifest: _baselineManifest.replaceFirst(
          'android:foregroundServiceType="microphone"',
          'android:foregroundServiceType="specialUse"',
        ),
      ),
      mustBeCaught: true,
    ),
    PhoneAudioServiceCase(
      'لا كتلة `<service>` للخدمة الأمامية إطلاقاً',
      mutate(
        manifest: _baselineManifest.replaceFirst(
          RegExp(r'<service[\s\S]*?/>'),
          '',
        ),
      ),
      mustBeCaught: true,
    ),
    PhoneAudioServiceCase(
      'Dart يمرّر نوعاً لا يعلنه البيان — SecurityException على ١٤+',
      mutate(
        foreground: _baselineForeground.replaceFirst(
          'ForegroundServiceTypes.microphone',
          'ForegroundServiceTypes.mediaProjection',
        ),
      ),
      mustBeCaught: true,
    ),
    PhoneAudioServiceCase(
      '`start` لا تُرجع نتيجة — النجاح يُفترض',
      mutate(
        foreground: _baselineForeground.replaceFirst(
          'static Future<bool> start({required AppLanguage language}) async {',
          'static Future<void> start({required AppLanguage language}) async {',
        ),
      ),
      mustBeCaught: true,
    ),
    PhoneAudioServiceCase(
      'نتيجة `startService` لا تُفحص',
      mutate(
        foreground: _baselineForeground.replaceFirst(
          'return result is ServiceRequestSuccess;',
          'return true;',
        ),
      ),
      mustBeCaught: true,
    ),
    PhoneAudioServiceCase(
      'صوت الالتقاط لا يُنشر — صمت تام مع نجاح ظاهر',
      mutate(
        service: _baselineService.replaceFirst(
          'publishScreenCaptureAudio: true',
          'publishMicrophoneTrack: true',
        ),
      ),
      mustBeCaught: true,
    ),
    PhoneAudioServiceCase(
      'النشر لا يُلغى عند الإيقاف',
      mutate(
        service: _baselineService.replaceFirst(
          'publishScreenCaptureAudio: false',
          'publishMicrophoneTrack: true',
        ),
      ),
      mustBeCaught: true,
    ),
    PhoneAudioServiceCase(
      'مستوى الالتقاط لا يُمرَّر — منزلق أصمّ',
      mutate(
        service: _baselineService.replaceAll(
          'captureSignalVolume: _phoneAudioVolume',
          'sampleRate: 16000',
        ).replaceAll('captureSignalVolume: volume', 'sampleRate: 16000'),
      ),
      mustBeCaught: true,
    ),
    PhoneAudioServiceCase(
      'رفض الإذن غير مُعالَج',
      mutate(
        service: _baselineService.replaceFirst(
          'onPermissionError: (permissionType) {',
          'onError: (permissionType) {',
        ),
      ),
      mustBeCaught: true,
    ),
    PhoneAudioServiceCase(
      'الخدمة الأمامية تُشغَّل **بعد** الالتقاط — الترتيب معكوس',
      mutate(
        service: _baselineService.replaceFirst(
          '  final serviceReady = await VoiceForegroundService.startPhoneAudioSharing(\n'
              '    language: _foregroundLanguage,\n'
              '  );\n'
              '  if (!serviceReady) return false;\n',
          '',
        ).replaceFirst(
          '    return true;\n  } catch (_) {\n    return false;\n  }',
          '    await VoiceForegroundService.startPhoneAudioSharing(\n'
              '      language: _foregroundLanguage,\n'
              '    );\n'
              '    return true;\n  } catch (_) {\n    return false;\n  }',
        ),
      ),
      mustBeCaught: true,
    ),
    PhoneAudioServiceCase(
      'الخدمة الأمامية لا تُشغَّل إطلاقاً',
      mutate(
        service: _baselineService.replaceFirst(
          '  final serviceReady = await VoiceForegroundService.startPhoneAudioSharing(\n'
              '    language: _foregroundLanguage,\n'
              '  );\n'
              '  if (!serviceReady) return false;\n',
          '',
        ),
      ),
      mustBeCaught: true,
    ),
    PhoneAudioServiceCase(
      'لا فحص للمحرّك غير القائم',
      mutate(
        service: _baselineService.replaceFirst(
          '  if (engine == null) return false;\n',
          '',
        ),
      ),
      mustBeCaught: true,
    ),
    PhoneAudioServiceCase(
      '`updatePhoneAudioVolume` جسمها فارغ — المنزلق لا يغيّر شيئاً',
      mutate(
        service: _baselineService.replaceFirst(
          RegExp(
            r'Future<bool> updatePhoneAudioVolume[\s\S]*?\n\}\n',
          ),
          'Future<bool> updatePhoneAudioVolume(int volume) async {\n'
              '  if (_engine == null) return false;\n'
              '  return true;\n'
              '}\n',
        ),
      ),
      mustBeCaught: true,
    ),

    // ── الضوابط السليمة ───────────────────────────────────────────────────
    PhoneAudioServiceCase(
      '**الطبقة السليمة نفسها** — الضابط الإيجابي الأهم',
      cleanSources(),
      mustBeCaught: false,
    ),
    PhoneAudioServiceCase(
      'كتلة خدمة أخرى في البيان لا تُشوّش الفحص',
      mutate(
        manifest: _baselineManifest.replaceFirst(
          '<application>',
          '<application>\n        <service android:name="com.other.Thing" '
              'android:foregroundServiceType="dataSync" />',
        ),
      ),
      mustBeCaught: false,
    ),
  ];
}

void main() {
  final cases = phoneAudioServiceFalsificationCases();
  final failures = <String>[];
  var caught = 0;
  var clean = 0;

  for (final c in cases) {
    final found = auditPhoneAudioService(c.sources);
    final ok = found.isNotEmpty == c.mustBeCaught;
    if (ok) {
      c.mustBeCaught ? caught++ : clean++;
    } else {
      failures.add(
        '${c.mustBeCaught ? 'أعمى' : 'كاذب'} — ${c.name}\n'
        '      ${c.mustBeCaught ? 'لم يُلتقط أي عطل' : 'التقط: ${found.map((v) => v.code).toList()}'}',
      );
    }
    print(
      '${ok ? '✓' : '✗'} ${c.mustBeCaught ? '[يجب أن يُلتقط]' : '[يجب أن يمرّ ]'} ${c.name}',
    );
  }

  // ── الفحص الحيّ على المستودع ───────────────────────────────────────────
  print('');
  final live = auditPhoneAudioService(PhoneAudioSources.fromRepo());
  if (live.isEmpty) {
    print('الطبقة الحقيقية: لا مخالفة. ✓');
  } else {
    failures.add(
      'الطبقة الحقيقية فيها ${live.length} مخالفة:\n'
      '      ${live.join('\n      ')}',
    );
  }

  print('');
  print('النتيجة: التُقط $caught عطلاً، ومرّ $clean ضابطاً سليماً.');
  if (failures.isEmpty) {
    print('الحارس يرى العطل ولا يكذب على السليم. ✓');
    exit(0);
  }
  stderr.writeln('');
  stderr.writeln('الحارس مشوّه في ${failures.length} حالة:');
  for (final f in failures) {
    stderr.writeln('  ✗ $f');
  }
  exit(1);
}
