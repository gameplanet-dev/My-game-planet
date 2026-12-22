import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/core/network/server_latency_monitor.dart';
import 'package:http/http.dart' as http;

class TestAudioFeedbackService extends Fake implements AudioFeedbackService {
  final List<AppSound> playedSounds = [];

  @override
  Future<void> play(AppSound sound, {double speed = 1.0}) async {
    playedSounds.add(sound);
  }
}

class FakeHttpClient extends http.BaseClient {
  FakeHttpClient(this.handler);

  Future<http.StreamedResponse> Function(http.BaseRequest request) handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      handler(request);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ServerLatencyMonitor', () {
    late TestAudioFeedbackService audioService;
    late FakeHttpClient fakeClient;
    late ProviderContainer container;

    setUp(() {
      audioService = TestAudioFeedbackService();
      fakeClient = FakeHttpClient((request) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"ok":true}')),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      container = ProviderContainer(
        overrides: [
          audioFeedbackProvider.overrideWithValue(audioService),
          serverLatencyProvider.overrideWith(
            () => ServerLatencyMonitor(client: fakeClient),
          ),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('يبدأ بالحالة الأولية checking', () {
      final state = container.read(serverLatencyProvider);
      expect(state.isChecking, isTrue);
      expect(state.isOnline, isFalse);
      expect(state.latencyMs, isNull);
    });

    test('يعتبر الاتصال سليماً ومتصلاً عندما يكون البينغ سريعاً (أقل من 200 مللي ثانية)', () async {
      fakeClient.handler = (request) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"ok":true}')),
          200,
        );
      };

      final monitor = container.read(serverLatencyProvider.notifier);
      await monitor.measure();

      final state = container.read(serverLatencyProvider);
      expect(state.isOnline, isTrue);
      expect(state.isChecking, isFalse);
      expect(state.isWeak, isFalse);
      expect(state.latencyMs, isNotNull);
      expect(state.latencyMs! <= ServerLatencyMonitor.healthyPingThresholdMs, isTrue);
    });

    test('لا يقطع الاتصال عند حدوث فشل عابر لمرة واحدة بعد الاتصال (يتحمل الـ Jitter)', () async {
      // 1. اتصل بنجاح أولاً
      fakeClient.handler = (request) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"ok":true}')),
          200,
        );
      };
      final monitor = container.read(serverLatencyProvider.notifier);
      await monitor.measure();
      expect(container.read(serverLatencyProvider).isOnline, isTrue);

      // 2. يحدث خطأ مهلة أو شبكة لمرة واحدة فقط
      fakeClient.handler = (request) async {
        throw TimeoutException('Request timed out');
      };
      await monitor.measure();

      // التحقق: الاتصال ما زال متصلاً ولم ينقطع ولم يُشغل صوت فقدان الاتصال!
      final stateAfterGlitch = container.read(serverLatencyProvider);
      expect(stateAfterGlitch.isOnline, isTrue);
      expect(stateAfterGlitch.isWeak, isTrue);
      expect(audioService.playedSounds.contains(AppSound.connectionLost), isFalse);

      // 3. عاد الفحص بنجاح
      fakeClient.handler = (request) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"ok":true}')),
          200,
        );
      };
      await monitor.measure();

      final stateRestored = container.read(serverLatencyProvider);
      expect(stateRestored.isOnline, isTrue);
      expect(stateRestored.isWeak, isFalse);
      // لم يحدث تذبذب أصوات
      expect(audioService.playedSounds.contains(AppSound.connectionLost), isFalse);
    });

    test('لا يقطع الاتصال عند ارتفاع البينغ مؤقتاً لأكثر من 200 مللي ثانية لمرة واحدة', () async {
      // 1. اتصال مبدئي سليم
      fakeClient.handler = (request) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"ok":true}')),
          200,
        );
      };
      final monitor = container.read(serverLatencyProvider.notifier);
      await monitor.measure();
      expect(container.read(serverLatencyProvider).isOnline, isTrue);

      // 2. قفزة خفيفة في البينغ (215ms مثلاً بمحاكاة تأخير)
      fakeClient.handler = (request) async {
        await Future<void>.delayed(const Duration(milliseconds: 215));
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"ok":true}')),
          200,
        );
      };
      await monitor.measure();

      // ما زال متصلاً ولم ينقطع!
      final state = container.read(serverLatencyProvider);
      expect(state.isOnline, isTrue);
      expect(state.isWeak, isTrue);
      expect(state.latencyMs! > ServerLatencyMonitor.healthyPingThresholdMs, isTrue);
      expect(audioService.playedSounds.contains(AppSound.connectionLost), isFalse);
    });

    test('يعلن فقدان الاتصال فقط بعد 3 إخفاقات متتالية ويشغل صوت connectionLost', () async {
      // 1. اتصال مبدئي سليم
      fakeClient.handler = (request) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"ok":true}')),
          200,
        );
      };
      final monitor = container.read(serverLatencyProvider.notifier);
      await monitor.measure();
      expect(container.read(serverLatencyProvider).isOnline, isTrue);

      // إخفاق 1
      fakeClient.handler = (request) async => throw TimeoutException('timeout 1');
      await monitor.measure();
      expect(container.read(serverLatencyProvider).isOnline, isTrue);
      expect(audioService.playedSounds.contains(AppSound.connectionLost), isFalse);

      // إخفاق 2
      fakeClient.handler = (request) async => throw TimeoutException('timeout 2');
      await monitor.measure();
      expect(container.read(serverLatencyProvider).isOnline, isTrue);
      expect(audioService.playedSounds.contains(AppSound.connectionLost), isFalse);

      // إخفاق 3: الآن بعد 3 إخفاقات متتالية يُعلن الانقطاع
      fakeClient.handler = (request) async => throw TimeoutException('timeout 3');
      await monitor.measure();
      expect(container.read(serverLatencyProvider).isOnline, isFalse);
      expect(audioService.playedSounds.contains(AppSound.connectionLost), isTrue);
    });

    test('يستعيد الاتصال بعد نجاحين متتاليين مستقرين ويشغل صوت connectionRestored', () async {
      // **ولا بدّ من اتصال سليم أولاً.**
      //
      // كان الاختبار يبدأ بثلاثة إخفاقات من حالة الإقلاع، ويسمّي ذلك «وضع
      // الجهاز في حالة فقدان اتصال» — وهو **ليس** فقداناً: التطبيق لم يكن
      // متصلاً قط. وبعد الإصلاح لم يُعدّ ذلك انقطاعاً (ولا يُعلن)، فلا تُعلن
      // استعادة بعده. وهذا هو منع «نغمة استعادة بلا فقدان» بعينه.
      //
      // فالسيناريو الحقيقي لِما يفحصه العنوان: **متصل ← انقطع ← عاد.**
      fakeClient.handler = (request) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"ok":true}')),
          200,
        );
      };
      final monitor = container.read(serverLatencyProvider.notifier);
      await monitor.measure();
      expect(container.read(serverLatencyProvider).isOnline, isTrue);

      // الانقطاع: 3 إخفاقات متتالية.
      fakeClient.handler = (request) async => throw TimeoutException('down');
      await monitor.measure();
      await monitor.measure();
      await monitor.measure();
      expect(container.read(serverLatencyProvider).isOnline, isFalse);
      expect(
        audioService.playedSounds,
        contains(AppSound.connectionLost),
        reason: 'الانقطاع عن اتصال سليم يُعلن',
      );

      audioService.playedSounds.clear();

      // نجاح 1 بعد انقطاع: لا يستعجل الإعلان بل يتحقق من الاستقرار
      fakeClient.handler = (request) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"ok":true}')),
          200,
        );
      };
      await monitor.measure();
      expect(container.read(serverLatencyProvider).isOnline, isFalse);
      expect(audioService.playedSounds.contains(AppSound.connectionRestored), isFalse);

      // نجاح 2: الآن تأكد الاستقرار واستعاد الاتصال
      await monitor.measure();
      expect(container.read(serverLatencyProvider).isOnline, isTrue);
      expect(audioService.playedSounds.contains(AppSound.connectionRestored), isTrue);
    });

    // ────────────────────────────────────────────────────────────────────
    // **حالات «النغمة بلا حدث».** وهي التي شكا منها المالك: نغمة تُسمع ولا
    // يقابلها ما يبرّرها. والثلاث كلها كانت مكسورة قبل الإصلاح.
    // ────────────────────────────────────────────────────────────────────

    test('لا يُشغّل نغمة فقدان لتطبيق أُقلع بلا شبكة (لم يكن متصلاً قط)', () async {
      // إقلاع بلا شبكة: كل القياسات تفشل من اللحظة الأولى.
      fakeClient.handler = (request) async => throw TimeoutException('no network');
      final monitor = container.read(serverLatencyProvider.notifier);
      for (var i = 0; i < 5; i++) {
        await monitor.measure();
      }

      expect(container.read(serverLatencyProvider).isOnline, isFalse);
      expect(
        audioService.playedSounds.contains(AppSound.connectionLost),
        isFalse,
        reason: 'تطبيق لم يكن متصلاً قط لا «يفقد» اتصالاً، ونغمته تُوهم بانقطاع لم يقع',
      );
    });

    test('لا يُشغّل نغمة استعادة إن لم تُسمع نغمة فقدان', () async {
      // إقلاع بلا شبكة، ثم تعود الشبكة.
      fakeClient.handler = (request) async => throw TimeoutException('no network');
      final monitor = container.read(serverLatencyProvider.notifier);
      await monitor.measure();
      await monitor.measure();
      await monitor.measure();
      expect(container.read(serverLatencyProvider).isOnline, isFalse);

      fakeClient.handler = (request) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"ok":true}')),
          200,
        );
      };
      // النجاح الأول ينشر «قيد التحقّق» (`isOnline = false`)، والثاني يُعلن الاتصال.
      await monitor.measure();
      await monitor.measure();

      expect(container.read(serverLatencyProvider).isOnline, isTrue);
      expect(
        audioService.playedSounds.contains(AppSound.connectionRestored),
        isFalse,
        reason: 'نغمة الاستعادة بلا فقدان مُعلَن تُوهم اللاعب بانقطاع لم يقع',
      );
      expect(audioService.playedSounds.contains(AppSound.connectionLost), isFalse);
    });

    test('لا يُكرّر نغمة الفقدان لانقطاع واحد ممتد', () async {
      fakeClient.handler = (request) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"ok":true}')),
          200,
        );
      };
      final monitor = container.read(serverLatencyProvider.notifier);
      await monitor.measure();
      expect(container.read(serverLatencyProvider).isOnline, isTrue);

      fakeClient.handler = (request) async => throw TimeoutException('down');
      for (var i = 0; i < 6; i++) {
        await monitor.measure();
      }

      expect(container.read(serverLatencyProvider).isOnline, isFalse);
      expect(
        audioService.playedSounds
            .where((sound) => sound == AppSound.connectionLost)
            .length,
        1,
        reason: 'نغمة واحدة لكل انقطاع، لا نغمة لكل قياس فاشل',
      );
    });

    test('يُشغّل الفقدان ثم الاستعادة مرة واحدة لكل انتقال عند التذبذب', () async {
      fakeClient.handler = (request) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"ok":true}')),
          200,
        );
      };
      final monitor = container.read(serverLatencyProvider.notifier);
      await monitor.measure();
      expect(container.read(serverLatencyProvider).isOnline, isTrue);

      // انقطاع كامل
      fakeClient.handler = (request) async => throw TimeoutException('down');
      for (var i = 0; i < 3; i++) {
        await monitor.measure();
      }
      expect(audioService.playedSounds, contains(AppSound.connectionLost));

      // عودة مستقرة
      fakeClient.handler = (request) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"ok":true}')),
          200,
        );
      };
      await monitor.measure();
      await monitor.measure();
      expect(container.read(serverLatencyProvider).isOnline, isTrue);
      expect(audioService.playedSounds, contains(AppSound.connectionRestored));

      expect(
        audioService.playedSounds.where((s) => s == AppSound.connectionLost).length,
        1,
      );
      expect(
        audioService.playedSounds
            .where((s) => s == AppSound.connectionRestored)
            .length,
        1,
      );
    });
  });

  // ── تخفيف حجم الطلبات إلى الـWorker (فحص /health كل 60 ثانية وتراجع بعد تكرار الانقطاع) ──
  group('ServerLatencyMonitor request volume & offline backoff', () {
    ProviderContainer makeContainer(FakeHttpClient client) => ProviderContainer(
      overrides: [
        audioFeedbackProvider.overrideWithValue(TestAudioFeedbackService()),
        serverLatencyProvider.overrideWith(
          () => ServerLatencyMonitor(client: client),
        ),
      ],
    );

    test('الفاصل الهادئ 60 ثانية والسريع 4 ثوانٍ والتراجع 30 ثانية', () {
      expect(
        ServerLatencyMonitor.healthyRefreshInterval,
        const Duration(seconds: 60),
      );
      expect(
        ServerLatencyMonitor.recoveryRefreshInterval,
        const Duration(seconds: 4),
      );
      expect(
        ServerLatencyMonitor.offlineBackoffInterval,
        const Duration(seconds: 30),
      );
      expect(ServerLatencyMonitor.fastRecoveryAttemptsBeforeBackoff, 6);
    });

    testWidgets('اتصال سليم: 6 طلبات أو أقل في 5 دقائق', (tester) async {
      var requests = 0;
      final client = FakeHttpClient((request) async {
        requests++;
        return http.StreamedResponse(Stream.value(utf8.encode('{}')), 200);
      });
      final container = makeContainer(client);
      addTearDown(container.dispose);
      container.read(serverLatencyProvider);
      for (var i = 0; i < 61; i++) {
        await tester.pump(const Duration(seconds: 5));
      }
      expect(container.read(serverLatencyProvider).isOnline, isTrue);
      expect(requests, inInclusiveRange(5, 6),
          reason: 'فحص كل 60 ثانية ⇒ حوالى 5-6 طلبات في 5 دقائق');
      container.dispose();
    });

    testWidgets('عند الفشل يتسارع الفحص إلى 4 ثوانٍ فيُعلَن الفقدان ثم يتراجع إلى 30 ثانية', (tester) async {
      var failing = false;
      var requests = 0;
      final client = FakeHttpClient((request) async {
        requests++;
        if (failing) throw http.ClientException('down');
        return http.StreamedResponse(Stream.value(utf8.encode('{}')), 200);
      });
      final container = makeContainer(client);
      addTearDown(container.dispose);
      final monitor = container.read(serverLatencyProvider.notifier);
      container.read(serverLatencyProvider);
      await tester.pump(const Duration(seconds: 1));
      expect(container.read(serverLatencyProvider).isOnline, isTrue);

      failing = true;
      // القياس الهادئ التالي بعد ≤ 60 ثانية، ثم 5 إخفاقات بفاصل 4 ثوانٍ (~80 ثانية) -> 6 إخفاقات.
      for (var i = 0; i < 85; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(container.read(serverLatencyProvider).isOnline, isFalse,
          reason: '3 إخفاقات متتالية (واحد هادئ + اثنان سريعان) تُعلن الفقدان');
      expect(
        monitor.nextRefreshDelay(),
        const Duration(seconds: 30),
        reason: 'بعد 6+ إخفاقات يتراجع الفحص السريع إلى 30 ثانية',
      );

      final beforeBackoffWindow = requests;
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(
        requests - beforeBackoffWindow,
        inInclusiveRange(1, 3),
        reason: 'أثناء الانقطاع الطويل لا تُرسل طلبات كل 4 ثوانٍ (كان ~15 في الدقيقة)',
      );

      // وبعد عودة الشبكة تُقاس الاستعادة بنجاحين متتاليين.
      failing = false;
      for (var i = 0; i < 36; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(container.read(serverLatencyProvider).isOnline, isTrue,
          reason: 'نجاحان متتاليان يعيدان الاتصال عند عودة الشبكة');
      expect(monitor.nextRefreshDelay(), const Duration(seconds: 60));
      container.dispose();
    });

    testWidgets('pause يوقف الفحص كلياً وresumeAndRecheck يقيس فوراً', (tester) async {
      var requests = 0;
      final client = FakeHttpClient((request) async {
        requests++;
        return http.StreamedResponse(Stream.value(utf8.encode('{}')), 200);
      });
      final container = makeContainer(client);
      addTearDown(container.dispose);
      final monitor = container.read(serverLatencyProvider.notifier);
      await tester.pump(const Duration(seconds: 1));
      monitor.pause();
      final before = requests;
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(seconds: 5));
      }
      expect(requests, before, reason: 'الإيقاف لا يترك مؤقّتاً يعمل');
      monitor.resumeAndRecheck();
      await tester.pump(const Duration(milliseconds: 50));
      expect(requests, before + 1, reason: 'العودة من الخلفية تقيس فوراً لا بعد 60 ثانية');
      container.dispose();
    });
  });
}
