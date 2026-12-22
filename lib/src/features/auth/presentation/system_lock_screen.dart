import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/device/admin_device_service.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/network/app_status_client.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/gameplanet_theme.dart';
import '../../admin/data/admin_maintenance_client.dart';
import '../data/firebase_auth_service.dart';

class SystemLockScreen extends ConsumerStatefulWidget {
  const SystemLockScreen({required this.initialAvailability, super.key});

  final AppAvailability initialAvailability;

  static const String playStoreUpdateUrl =
      'https://play.google.com/store/apps/details?id=com.oussama.gameplanet';

  @visibleForTesting
  static Uri resolveUpdateUri(String? configured) {
    final raw = configured?.trim();
    if (raw != null && raw.isNotEmpty) {
      final uri = Uri.tryParse(raw);
      if (uri != null && uri.hasScheme) return uri;
    }
    return Uri.parse(playStoreUpdateUrl);
  }

  @override
  ConsumerState<SystemLockScreen> createState() => _SystemLockScreenState();
}

class _SystemLockScreenState extends ConsumerState<SystemLockScreen> {
  late AppAvailability _availability = widget.initialAvailability;
  bool _isChecking = false;

  bool get _isMaintenance =>
      _availability.status == AppAvailabilityStatus.maintenance;

  bool get _isUnavailable =>
      _availability.status == AppAvailabilityStatus.unavailable;

  Future<void> _retry() async {
    if (_isChecking) return;
    setState(() => _isChecking = true);
    final client = AppStatusClient();
    try {
      final availability = await client.fetch(
        currentVersion: gamePlanetAppVersion(),
      );
      if (!mounted) return;
      if (availability.isUsable) {
        final isSignedIn =
            ref.read(firebaseAuthServiceProvider).currentIdentity() != null;
        context.go(isSignedIn ? AppRoutes.home : AppRoutes.auth);
        return;
      }
      setState(() => _availability = availability);
    } finally {
      client.dispose();
      if (mounted) setState(() => _isChecking = false);
    }
  }

  /// v9: رابط التحديث المُعدّ في الخادم (`GAMEPLAN_UPDATE_URL`) إن كان صالحاً،
  /// وإلا صفحة التطبيق في Google Play، حتى لا تكون شاشة التحديث الإجباري
  /// طريقاً مسدوداً حين يبقى المتغيّر فارغاً.
  Future<void> _openUpdate() async {
    await launchUrl(
      SystemLockScreen.resolveUpdateUri(_availability.updateUrl),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _openAdminLogin() async {
    final s = AppStrings.of(context);
    final authService = ref.read(firebaseAuthServiceProvider);
    final adminService = ref.read(adminDeviceServiceProvider);
    var identity = authService.currentIdentity();

    if (identity == null) {
      try {
        await authService.signInWithGoogle();
        identity = authService.currentIdentity();
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(s.text('أُلغي تسجيل الدخول عبر Google.'))),
          );
        }
        return;
      }
    }

    // ── مصدر الحقيقة الوحيد للصلاحية: الخادم لا البريد ────────────────────
    //
    // **العطل الذي يُغلق:** كان الشرط هنا `AppUser.isSystemAdmin(email:)`
    // وحده — أي «هل بريدك من الثلاثة المكتوبة في الشيفرة؟». فمشرف عُيِّن من
    // مركز الإدارة (`role: 'admin'` في وثيقة المستخدم) يُرفض برسالة «هذا
    // الحساب غير مصرح له بالدخول إلى مركز الإدارة»، **وهو مشرف فعلاً**،
    // ودخل الجهاز نفسه من `SplashScreen` قبل قليل بلا مشكلة.
    //
    // **والفرق بين الشاشتين كان هو العطل:** `SplashScreen._openAdminLogin`
    // تسأل `isCurrentDeviceAuthorized` (التي تقرأ وثيقة الجهاز و`role`
    // والإيميلات التمهيدية)، وهذه الشاشة تسأل البريد وحده. فمسار واحد
    // يعمل ومسار لا يعمل، بحسب الشاشة التي صادف أن المستخدم رآها.
    //
    // **ولا نُعيد فحص البريد هنا احتياطاً:** `isCurrentDeviceAuthorized`
    // تفحصه أصلاً (`_queryServerAuthorization` ← `isSystemAdmin(email, role)`)،
    // فإضافته ثانيةً تعني أن مساراً يعمل ولو فشل الخادم — أي أننا نُبقي
    // الباب الذي جئنا نُغلقه.
    final isAuthorized = identity != null &&
        await adminService.isCurrentDeviceAuthorized();

    if (!mounted) return;
    if (isAuthorized) {
      Accessibility.announce(
        context,
        s.text('تم التحقق من حساب المشرف بنجاح. جاري الدخول لمركز الإدارة.'),
      );
      unawaited(context.push(AppRoutes.adminUsers));
      return;
    }
    Accessibility.announce(
      context,
      s.text('هذا الحساب غير مصرح له بالدخول إلى مركز الإدارة.'),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          s.text('هذا الحساب غير مصرح له بالدخول إلى مركز الإدارة.'),
        ),
        backgroundColor: GamePlanetColors.danger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    // نراقب انتهاء الصيانة من الطبقة الوسطى: بمجرد أن يعلن الخادم
    // `maintenance: false` نعيد التحقق تلقائياً فيدخل المستخدم بلا انتظار.
    ref.listen<AsyncValue<bool>>(maintenanceActiveProvider, (previous, next) {
      final active = next.value;
      if (active == false && previous?.value != false) {
        unawaited(_retry());
      }
    });
    final message = _isMaintenance
        ? s.text(
            'الخادم تحت الصيانة. يرجى الخروج من التطبيق والمحاولة بعد اكتمال التحديث.',
          )
        : _isUnavailable
        ? s.text('تعذر الاتصال بالخادم حاليًا. يرجى المحاولة مرة أخرى.')
        : s.text(
            'يوجد تحديث جديد. حدّث التطبيق إلى آخر إصدار لاستخدام GamePlanet.',
          );
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isMaintenance
                    ? Icons.construction_outlined
                    : Icons.system_update_outlined,
                size: 64,
              ),
              const SizedBox(height: 20),
              Semantics(
                header: true,
                child: Text(
                  s.text(
                    _isMaintenance
                        ? 'GamePlanet تحت الصيانة'
                        : 'تحديث التطبيق مطلوب',
                  ),
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(message, textAlign: TextAlign.center),
              ),
              const SizedBox(height: 20),
              if (_isChecking)
                Semantics(
                  liveRegion: true,
                  label: s.text('جارٍ التحقق من حالة الخادم.'),
                  child: const CircularProgressIndicator(),
                )
              else ...[
                FilledButton(
                  onPressed: _retry,
                  child: Text(s.text('إعادة المحاولة')),
                ),
                if (!_isMaintenance && !_isUnavailable)
                  OutlinedButton(
                    onPressed: _openUpdate,
                    child: Text(s.text('فتح صفحة التحديث')),
                  ),
                if (_isMaintenance) ...[
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: _openAdminLogin,
                    icon: const Icon(Icons.admin_panel_settings_rounded),
                    label: Text(s.text('دخول المشرف إلى مركز الإدارة')),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
