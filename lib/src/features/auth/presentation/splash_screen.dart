import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/audio/startup_audio_controller.dart';
import '../../../core/device/admin_device_service.dart';
import '../../../core/device/device_ban_check_service.dart';
import '../../../core/firebase/firebase_runtime.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/network/app_status_client.dart';
import '../../../core/network/startup_connection_gate.dart';
import '../../../core/rooms/room_recovery_memory.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/theme/gameplanet_theme.dart';
import '../../../shared/models/app_session.dart';
import '../../../shared/models/app_user.dart';
import '../data/firebase_auth_service.dart';
import '../../auth/application/session_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _hasRouted = false;
  bool _isCheckingConnection = true;
  bool _isDeviceBanned = false;
  bool _isAdminDevice = false;
  StartupConnectionResult? _connectionFailure;
  AppAvailability? _availability;
  late final StartupConnectionGate _connectionGate;
  late final AudioFeedbackService _audio;
  ProviderSubscription<AppSession>? _sessionSubscription;
  static const _introDuration = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    _connectionGate = StartupConnectionGate();
    _audio = ref.read(audioFeedbackProvider);
    unawaited(_beginStartup());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(precacheImage(const AssetImage('assets/images/gameplanet_emblem.jpg'), context));
    unawaited(precacheImage(const AssetImage('assets/images/gameplanet_logo.jpg'), context));
  }

  @override
  void dispose() {
    _sessionSubscription?.close();
    _connectionGate.dispose();
    unawaited(_audio.stopIntroLoop());
    super.dispose();
  }

  Future<void> _beginStartup() async {
    final firebaseRuntime = ref.read(firebaseRuntimeProvider);
    if (!firebaseRuntime.isReady) {
      if (!mounted) return;
      setState(() {
        _isCheckingConnection = false;
        _connectionFailure = StartupConnectionResult.firebaseUnavailable;
      });
      return;
    }

    // Check for device ban
    final isBanned = await ref.read(deviceBanCheckProvider).isDeviceBanned();
    if (!mounted) return;
    if (isBanned) {
      setState(() {
        _isCheckingConnection = false;
        _isDeviceBanned = true;
      });
      return;
    }

    final check = await _connectionGate.verify(
      currentVersion: gamePlanetAppVersion(),
    );
    if (!mounted) {
      return;
    }

    final adminService = ref.read(adminDeviceServiceProvider);
    // **الفحص الرئيسي هو هذا:** يقرأ وثيقة الجهاز على الخادم، ثم `role` في
    // وثيقة المستخدم، ثم الإيميلات التمهيدية — فمشرف عُيِّن من مركز الإدارة
    // يُعرف من هنا لا من بريده.
    final isDeviceAuthorized = await adminService.isCurrentDeviceAuthorized();

    final identity = ref.read(firebaseAuthServiceProvider).currentIdentity();
    // **احتياطي البريد يبقى لسبب واحد:** إظهار الزرّ لمالك نظامي على جهاز
    // جديد **بلا شبكة** — حين لا يستطيع `isCurrentDeviceAuthorized` أن
    // يسأل أحداً ولا يجد راية محلية. وهو لا يمنح دخولاً بنفسه: الزرّ يفتح
    // `_openAdminLogin` التي تُعيد الفحص الشبكي قبل أي تنقّل.
    final isUserAdmin =
        identity != null && AppUser.isSystemAdmin(email: identity.email);
    final isAdmin = isDeviceAuthorized || isUserAdmin;
    if (check.result != StartupConnectionResult.online) {
      setState(() {
        _isCheckingConnection = false;
        _isAdminDevice = isAdmin;
        _connectionFailure = check.result;
        _availability = check.availability;
      });
      return;
    }

    setState(() {
      _isCheckingConnection = false;
      _connectionFailure = null;
      _availability = check.availability;
    });

    _sessionSubscription = ref.listenManual<AppSession>(
      authControllerProvider,
      (_, session) => _continueFlow(session),
      fireImmediately: true,
    );
  }

  Future<void> _retryConnection() async {
    if (_isCheckingConnection) {
      return;
    }
    setState(() {
      _isCheckingConnection = true;
      _connectionFailure = null;
      _availability = null;
    });
    await _beginStartup();
  }

  Future<void> _continueFlow(AppSession session) async {
    if (!mounted || _hasRouted || session.status == SessionStatus.checking) {
      return;
    }
    _hasRouted = true;
    if (session.status == SessionStatus.authenticated) {
      final audio = _audio;
      var introStarted = false;
      try {
        await audio.startIntroLoop();
        introStarted = true;
      } catch (_) {
        // فشل الصوت لا يمنع انتقال شاشة البداية.
      }
      await Future<void>.delayed(_introDuration);
      if (introStarted) {
        try {
          await audio.stopIntroLoop();
        } catch (_) {
          // التنظيف الصوتي دفاعي ولا يمنع الانتقال.
        }
      }
      if (!mounted) return;
      ref.read(startupWelcomeAudioProvider.notifier).queueForRestoredSession();
      final recovery = await RoomRecoveryMemory().loadFresh();
      if (!mounted) {
        return;
      }
      _sessionSubscription?.close();
      _sessionSubscription = null;
      context.go(
        recovery == null
            ? AppRoutes.home
            : AppRoutes.roomDetail(recovery.roomId),
      );

      return;
    }
    if (!mounted) {
      return;
    }
    _sessionSubscription?.close();
    _sessionSubscription = null;
    context.go(
      session.status == SessionStatus.profileIncomplete
          ? AppRoutes.profileSetup
          : AppRoutes.auth,
    );
  }

  Future<void> _openUpdateUrl() async {
    final rawUrl = _availability?.updateUrl?.trim();
    if (rawUrl == null || rawUrl.isEmpty) return;
    final uri = Uri.tryParse(rawUrl);
    if (uri == null || !uri.hasScheme) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openAdminLogin() async {
    final s = AppStrings.of(context);
    final authService = ref.read(firebaseAuthServiceProvider);
    final adminService = ref.read(adminDeviceServiceProvider);

    // 1. التحقق من بصمة هذا الجهاز أولاً
    var isAuthorized = await adminService.isCurrentDeviceAuthorized();

    var identity = authService.currentIdentity();
    if (identity != null && AppUser.isSystemAdmin(email: identity.email)) {
      isAuthorized = true;
      await adminService.markCurrentDeviceAsAuthorized(
        userId: identity.id,
        email: identity.email,
        label: 'جهاز المالك الأساسي',
      );
    }

    // 2. إذا لم يكن مسجلاً، نسجل الدخول فوراً عبر Google (حساب المالك على جهازه)
    if (identity == null) {
      try {
        await authService.signInWithGoogle();
        identity = authService.currentIdentity();
        if (identity != null && AppUser.isSystemAdmin(email: identity.email)) {
          isAuthorized = true;
          await adminService.markCurrentDeviceAsAuthorized(
            userId: identity.id,
            email: identity.email,
            label: 'جهاز المالك الأساسي',
          );
        }
      } catch (_) {
        if (!isAuthorized) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(s.text('أُلغي تسجيل الدخول عبر Google.'))),
            );
          }
          return;
        }
      }
    }

    // إعادة التأكد بعد تسجيل Google
    identity = authService.currentIdentity();
    if (identity != null && AppUser.isSystemAdmin(email: identity.email)) {
      isAuthorized = true;
    }

    // 3. إذا لم تكن البصمة مصرحة وليس حساب مدير
    if (!isAuthorized) {
      if (mounted) {
        Accessibility.announce(
          context,
          s.text('هذا الجهاز غير مصرح له بالدخول إلى مركز الإدارة.'),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              s.text('هذا الجهاز غير مصرح له بالدخول إلى مركز الإدارة.'),
            ),
            backgroundColor: GamePlanetColors.danger,
          ),
        );
      }
      return;
    }

    // 4. مصرح له فوراً! يدخل دون طلب أي كلمة مرور
    if (mounted) {
      Accessibility.announce(
        context,
        s.text('تم التحقق من بصمة جهاز المدير بنجاح. جاري الدخول لمركز الإدارة.'),
      );
      unawaited(context.push(AppRoutes.adminUsers));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOffline = _connectionFailure == StartupConnectionResult.noNetwork;
    final isMaintenance =
        _connectionFailure == StartupConnectionResult.maintenance;
    final isUpdateRequired =
        _connectionFailure == StartupConnectionResult.updateRequired;
    final hasFailed = _connectionFailure != null;
    final s = AppStrings.of(context);
    final failureMessage = switch (_connectionFailure) {
      StartupConnectionResult.noNetwork => s.text(
        'لا يوجد اتصال بالإنترنت. شغّل الإنترنت ثم أعد المحاولة.',
      ),
      StartupConnectionResult.maintenance => s.text(
        'الخادم تحت الصيانة. يرجى الخروج من التطبيق والمحاولة بعد اكتمال التحديث.',
      ),
      StartupConnectionResult.updateRequired => s.text(
        'يوجد تحديث جديد. حدّث التطبيق إلى آخر إصدار لاستخدام GamePlanet.',
      ),
      StartupConnectionResult.unavailable => s.text(
        'تعذر الاتصال بالخادم حاليًا. يرجى المحاولة مرة أخرى.',
      ),
      StartupConnectionResult.firebaseUnavailable => s.text(
        'تعذر الاتصال بقاعدة البيانات. تحقق من إعداد Firebase ثم أعد المحاولة.',
      ),
      null => '',
      StartupConnectionResult.online => '',
    };
    
    if (_isDeviceBanned) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.block, size: 80, color: GamePlanetColors.danger),
                const SizedBox(height: 24),
                Text(
                  s.text('جهازك محظور'),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: GamePlanetColors.danger,
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  s.text('تم حظر هذا الجهاز من استخدام التطبيق لانتهاك الشروط. لا يمكنك الدخول للتطبيق.'),
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: () => exit(0),
                  icon: const Icon(Icons.exit_to_app),
                  label: Text(s.text('خروج من التطبيق')),
                ),
              ],
            ),
          ),
        ),
      );
    }
    
    return Scaffold(
      body: DecoratedBox(
        // خلفية «المسرح»: تدرّج رأسي فقط، بلا أي عنصر دلالي.
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: context.gp.heroGradient,
          ),
        ),
        child: Stack(
          children: [
            // وهج شعاعي زخرفي خلف الشعار — مستثنى من قارئ الشاشة.
            Positioned.fill(
              child: ExcludeSemantics(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.35),
                        radius: 0.9,
                        colors: [
                          context.gp.glowSecondary.withValues(
                            alpha: context.gpIsDark ? 0.16 : 0.10,
                          ),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Center(
        child: Semantics(
          liveRegion: true,
          label: hasFailed
              ? failureMessage
              : s.text(
                  'مرحباً بكم في GamePlanet. جاري الدخول إلى اللعبة، يرجى الانتظار.',
                ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: GamePlanetColors.aurora.withValues(alpha: 0.25),
                        blurRadius: 36,
                        spreadRadius: 2,
                      ),
                      BoxShadow(
                        color: GamePlanetColors.gold.withValues(alpha: 0.16),
                        blurRadius: 22,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: Image.asset(
                      'assets/images/gameplanet_logo.jpg',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (hasFailed) ...[
                ScreenHeading(
                  text: s.text(
                    isMaintenance
                        ? 'GamePlanet تحت الصيانة'
                        : isUpdateRequired
                            ? 'تحديث التطبيق مطلوب'
                            : _connectionFailure ==
                                    StartupConnectionResult.firebaseUnavailable
                                ? 'قاعدة البيانات غير متاحة'
                                : 'مرحباً بكم في GamePlanet',
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  failureMessage,
                  textAlign: TextAlign.center,
                ),
              ] else ...[
                Text(
                  s.text('جاري الدخول إلى اللعبة، يرجى الانتظار.'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: context.gp.muted,
                      ),
                ),
              ],
              const SizedBox(height: 18),
              if (_isCheckingConnection)
                Semantics(
                  liveRegion: true,
                  label: s.text('جارٍ التحقق من الاتصال.'),
                  child: const CircularProgressIndicator(),
                )
              else if (hasFailed) ...[
                FilledButton(
                  onPressed: _retryConnection,
                  child: Text(s.text('إعادة المحاولة')),
                ),
                if (isUpdateRequired &&
                    (_availability?.updateUrl?.trim().isNotEmpty ?? false))
                  OutlinedButton(
                    onPressed: _openUpdateUrl,
                    child: Text(s.text('فتح صفحة التحديث')),
                  ),
                if (isMaintenance) ...[
                  const SizedBox(height: 12),
                  Text(
                    s.text('سيعود GamePlanet بعد اكتمال الصيانة.'),
                    textAlign: TextAlign.center,
                  ),
                  if (_isAdminDevice) ...[
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _openAdminLogin,
                      icon: const Icon(Icons.fingerprint_rounded),
                      label: Text(s.text('دخول مركز الإدارة ببصمة الجهاز')),
                    ),
                  ],
                ],
                if (!isOffline && !isMaintenance && !isUpdateRequired)
                  const SizedBox.shrink(),
              ],
            ],
          ),
        ),
            ),
          ],
        ),
      ),
    );
  }
}
