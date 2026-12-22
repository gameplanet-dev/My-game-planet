import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/firebase/firebase_runtime.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/legal/external_legal_links.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/theme/gameplanet_theme.dart';
import '../../../core/theme/gameplanet_tokens.dart';
import '../../../shared/models/app_session.dart';
import '../../../shared/widgets/gameplanet_ui.dart';
import '../application/session_controller.dart';
import '../data/firebase_auth_service.dart';
import '../../../core/accessibility/modal_accessibility.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool _isRegistering = false;
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode(debugLabel: 'auth-email');
  final _passwordFocusNode = FocusNode(debugLabel: 'auth-password');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _continueWithEmail() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      final emailIsValid = RegExp(r'^\S+@\S+\.\S+$')
          .hasMatch(_emailController.text.trim());
      FocusScope.of(context)
          .requestFocus(emailIsValid ? _passwordFocusNode : _emailFocusNode);
      return;
    }
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final isRegistering = _isRegistering;
    try {
      final needsVerification = await ref
          .read(authControllerProvider.notifier)
          .signInWithEmail(
            email: email,
            password: password,
            createAccount: isRegistering,
          );
      if (!mounted) return;
      if (needsVerification) {
        await _showEmailVerificationDialog(email);
        return;
      }
      _navigatePostAuthentication();
    } on AuthenticationFailure catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError(
        AppStrings.of(context).text('تعذر إكمال تسجيل الدخول. حاول مرة أخرى.'),
      );
    }
  }

  Future<void> _continueWithGoogle() async {
    try {
      await ref.read(authControllerProvider.notifier).signInWithGoogle();
      if (!mounted) return;
      _navigatePostAuthentication();
    } on AuthenticationFailure catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError(
        AppStrings.of(context).text('تعذر إكمال تسجيل الدخول. حاول مرة أخرى.'),
      );
    }
  }

  void _navigatePostAuthentication() {
    if (!mounted) return;
    final session = ref.read(authControllerProvider);
    if (session.status == SessionStatus.profileIncomplete) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('تابع إلى إكمال الملف الشخصي.'),
      );
      context.go(AppRoutes.profileSetup);
    } else if (session.status == SessionStatus.authenticated) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('تم تسجيل الدخول بنجاح.'),
      );
      context.go(AppRoutes.splash);
    }
  }

  Future<void> _showEmailVerificationDialog(String email) async {
    await showGamePlanetDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _EmailVerificationDialog(
        email: email,
        onVerified: () {
          _navigatePostAuthentication();
        },
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }
    final localizedMessage = AppStrings.of(context).errorText(message);
    Accessibility.announce(context, localizedMessage);
    FocusScope.of(context).requestFocus(_passwordFocusNode);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(localizedMessage)));
  }

  Future<void> _showPasswordResetDialog() async {
    final emailController = TextEditingController(text: _emailController.text);
    final emailFocusNode = FocusNode(debugLabel: 'password-reset-email');
    var isSending = false;
    String? dialogError;
    try {
      await showGamePlanetDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            title: Text(AppStrings.of(context).text('استعادة كلمة المرور')),
            content: TextField(
              controller: emailController,
              focusNode: emailFocusNode,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              onChanged: (_) {
                if (dialogError != null) {
                  setDialogState(() => dialogError = null);
                }
              },
              decoration: InputDecoration(
                labelText: AppStrings.of(context).text('البريد الإلكتروني'),
                hintText: AppStrings.of(context)
                    .text('اكتب البريد المسجل في GamePlanet'),
                errorText: dialogError,
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSending
                    ? null
                    : () => Navigator.of(dialogContext).pop(),
                child: Text(AppStrings.of(context).text('إلغاء')),
              ),
              FilledButton(
                onPressed: isSending
                    ? null
                    : () async {
                        final email = emailController.text.trim();
                        if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) {
                          final invalidMsg = AppStrings.of(context)
                              .text('أدخل بريداً إلكترونياً صالحاً.');
                          setDialogState(() => dialogError = invalidMsg);
                          Accessibility.announce(context, invalidMsg);
                          FocusScope.of(dialogContext)
                              .requestFocus(emailFocusNode);
                          return;
                        }
                        setDialogState(() {
                          isSending = true;
                          dialogError = null;
                        });
                        try {
                          await ref
                              .read(authControllerProvider.notifier)
                              .sendPasswordResetEmail(email: email);
                          if (!mounted || !dialogContext.mounted) {
                            return;
                          }
                          Navigator.of(dialogContext).pop();
                          final message = AppStrings.of(context).text(
                            'أرسلنا رابط استعادة كلمة المرور إلى بريدك الإلكتروني. افحص البريد الوارد والبريد غير الهام.',
                          );
                          Accessibility.announce(context, message);
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(message)));
                        } on AuthenticationFailure catch (error) {
                          if (!mounted || !dialogContext.mounted) {
                            return;
                          }
                          final errorMsg =
                              AppStrings.of(context).errorText(error.message);
                          setDialogState(() {
                            isSending = false;
                            dialogError = errorMsg;
                          });
                          Accessibility.announce(context, errorMsg);
                          FocusScope.of(dialogContext)
                              .requestFocus(emailFocusNode);
                        } catch (_) {
                          if (!mounted || !dialogContext.mounted) {
                            return;
                          }
                          final errorMsg = AppStrings.of(context).text(
                            'تعذر إرسال رابط الاستعادة. تحقق من الإنترنت ثم حاول مجدداً.',
                          );
                          setDialogState(() {
                            isSending = false;
                            dialogError = errorMsg;
                          });
                          Accessibility.announce(context, errorMsg);
                          FocusScope.of(dialogContext)
                              .requestFocus(emailFocusNode);
                        }
                      },
                child: Text(
                  isSending
                      ? AppStrings.of(context).text('جارٍ الإرسال…')
                      : AppStrings.of(context).text('إرسال الرابط'),
                ),
              ),
            ],
          ),
        ),
      );
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _emailFocusNode.requestFocus();
        });
      }
    } finally {
      emailController.dispose();
      emailFocusNode.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authControllerProvider);
    final runtime = ref.watch(firebaseRuntimeProvider);
    final s = AppStrings.of(context);
    final isLoading = session.status == SessionStatus.checking;
    final canAuthenticate = runtime.isReady && !isLoading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ExcludeSemantics(
                    child: Center(
                      child: Container(
                        width: 120,
                        height: 120,
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: GamePlanetColors.aurora.withValues(alpha: 0.28),
                              blurRadius: 28,
                              spreadRadius: 2,
                            ),
                            BoxShadow(
                              color: GamePlanetColors.gold.withValues(alpha: 0.16),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/gameplanet_emblem.jpg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Semantics(
                    header: true,
                    child: Text(
                      'GamePlanet',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (!runtime.isReady) ...[
                    const SizedBox(height: 18),
                    Semantics(
                      liveRegion: true,
                      label: runtime.status == FirebaseRuntimeStatus.unsupported
                          ? s.text(
                              'تسجيل Firebase يعمل على Android بعد تثبيت التطبيق، وليس في نسخة سطح المكتب التجريبية.',
                            )
                          : s.text(
                              'إعداد Firebase غير متاح حالياً. {message}',
                              {'message': runtime.message ?? ''},
                            ),
                      child: ExcludeSemantics(
                        child: GpSurface(
                          borderColor: context.gp.warning.withValues(
                            alpha: 0.5,
                          ),
                          gradient: LinearGradient(
                            colors: [
                              context.gp.warningSurface,
                              context.gp.warningSurface.withValues(alpha: 0.6),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: context.gp.warning,
                                size: 20,
                              ),
                              const SizedBox(width: GpSpace.xs),
                              Expanded(
                                child: Text(
                                  runtime.status ==
                                          FirebaseRuntimeStatus.unsupported
                                      ? s.text(
                                          'تسجيل Firebase يعمل على Android بعد تثبيت التطبيق، وليس في نسخة سطح المكتب التجريبية.',
                                        )
                                      : s.text(
                                          'إعداد Firebase غير متاح حالياً. {message}',
                                          {'message': runtime.message ?? ''},
                                        ),
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: context.gp.warning),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                  GpCard(
                    padding: const EdgeInsets.all(GpSpace.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _emailController,
                                focusNode: _emailFocusNode,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                decoration: InputDecoration(
                                  labelText: s.text('البريد الإلكتروني'),
                                  prefixIcon: const Icon(
                                    Icons.alternate_email_outlined,
                                  ),
                                ),
                                validator: (value) {
                                  if (!RegExp(r'^\S+@\S+\.\S+$')
                                      .hasMatch(value ?? '')) {
                                    return s.text('أدخل بريداً إلكترونياً صالحاً.');
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _passwordController,
                                focusNode: _passwordFocusNode,
                                obscureText: true,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                decoration: InputDecoration(
                                  labelText: s.text('كلمة المرور'),
                                  prefixIcon: const Icon(Icons.lock_outline),
                                ),
                                validator: (value) {
                                  if ((value ?? '').length < 8) {
                                    return s.text('استخدم 8 أحرف على الأقل.');
                                  }
                                  return null;
                                },
                                onFieldSubmitted: (_) => _continueWithEmail(),
                              ),
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: TextButton(
                                  onPressed: canAuthenticate
                                      ? _showPasswordResetDialog
                                      : null,
                                  child: Text(s.text('هل نسيت كلمة المرور؟')),
                                ),
                              ),
                              const SizedBox(height: 8),
                              FilledButton.icon(
                                onPressed: canAuthenticate
                                    ? _continueWithEmail
                                    : null,
                                icon: const Icon(Icons.login_outlined),
                                label: Text(
                                  isLoading
                                      ? s.text('جارٍ المتابعة…')
                                      : _isRegistering
                                      ? s.text('إنشاء الحساب')
                                      : s.text('تسجيل الدخول'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: GpSpace.sm),
                        OutlinedButton.icon(
                          onPressed: canAuthenticate ? _continueWithGoogle : null,
                          icon: const Icon(Icons.g_mobiledata_outlined),
                          label: Text(s.text('تسجيل الدخول عبر Google')),
                        ),
                        const SizedBox(height: GpSpace.sm),
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () => setState(
                                  () => _isRegistering = !_isRegistering,
                                ),
                          child: Text(
                            _isRegistering
                                ? s.text('لديك حساب؟ سجّل الدخول')
                                : s.text('إنشاء حساب جديد'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: GpSpace.sm),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: GpSpace.sm,
                    children: [
                      TextButton(
                        onPressed: () => openPrivacyPolicyInBrowser(context),
                        child: Text(s.text('سياسة الخصوصية')),
                      ),
                      TextButton(
                        onPressed: () => openTermsInBrowser(context),
                        child: Text(s.text('الشروط')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmailVerificationDialog extends ConsumerStatefulWidget {
  const _EmailVerificationDialog({
    required this.email,
    required this.onVerified,
  });

  final String email;
  final VoidCallback onVerified;

  @override
  ConsumerState<_EmailVerificationDialog> createState() =>
      _EmailVerificationDialogState();
}

class _EmailVerificationDialogState
    extends ConsumerState<_EmailVerificationDialog>
    with WidgetsBindingObserver {
  static const int _initialCooldown = 300; // 5 minutes in seconds
  int _secondsRemaining = _initialCooldown;
  Timer? _timer;
  bool _isChecking = false;
  bool _isResending = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsRemaining = _initialCooldown;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkVerification(auto: true);
    }
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _checkVerification({bool auto = false}) async {
    if (_isChecking) return;
    setState(() {
      _isChecking = true;
      _errorMessage = null;
    });
    try {
      final verified = await ref
          .read(authControllerProvider.notifier)
          .reloadAndCheckEmailVerified();
      if (!mounted) return;
      if (verified) {
        await ref
            .read(authControllerProvider.notifier)
            .completeVerificationAndHydrate();
        if (!mounted) return;
        Navigator.of(context).pop();
        widget.onVerified();
      } else if (!auto) {
        final err = AppStrings.of(context).text(
          'لم يتم تأكيد البريد الإلكتروني بعد. يرجى الضغط على الرابط في رسالتك أولاً.',
        );
        setState(() {
          _errorMessage = err;
        });
        Accessibility.announce(context, err);
      }
    } catch (_) {
      if (!mounted) return;
      if (!auto) {
        final err = AppStrings.of(context).text(
          'تعذر التحقق من حالة البريد. تحقق من الإنترنت وحاول مجدداً.',
        );
        setState(() {
          _errorMessage = err;
        });
        Accessibility.announce(context, err);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  Future<void> _resendVerification() async {
    if (_isResending || _secondsRemaining > 0) return;
    setState(() {
      _isResending = true;
      _errorMessage = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .sendEmailVerification();
      if (!mounted) return;
      _startTimer();
      final msg = AppStrings.of(context)
          .text('تمت إعادة إرسال رابط التحقق بنجاح.');
      Accessibility.announce(context, msg);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    } catch (_) {
      if (!mounted) return;
      final err = AppStrings.of(context).text(
        'تعذر إرسال رابط التحقق. تحقق من الإنترنت وحاول مجدداً.',
      );
      setState(() {
        _errorMessage = err;
      });
      Accessibility.announce(context, err);
    } finally {
      if (mounted) {
        setState(() {
          _isResending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return AlertDialog(
      title: Row(
        children: [
          ClipOval(
            child: Image.asset(
              'assets/images/gameplanet_emblem.jpg',
              width: 32,
              height: 32,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              s.text('تأكيد البريد الإلكتروني'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.text(
                'أرسلنا رابط التحقق إلى {email}. يرجى فتح البريد والضغط على الرابط لتأكيد حسابك والانتقال للخطوة التالية.',
                {'email': widget.email},
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.timer_outlined, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    _secondsRemaining > 0
                        ? s.text(
                            'يمكنك إعادة الإرسال بعد {time}',
                            {'time': _formatTime(_secondsRemaining)},
                          )
                        : s.text('يمكنك إعادة الإرسال الآن'),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _secondsRemaining > 0
                          ? Theme.of(context).colorScheme.onSurfaceVariant
                          : Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await ref
                .read(authControllerProvider.notifier)
                .cancelUnverifiedRegistration();
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: Text(s.text('تغيير البريد أو إلغاء')),
        ),
        TextButton(
          onPressed: (_secondsRemaining == 0 && !_isResending)
              ? _resendVerification
              : null,
          child: Text(
            _isResending
                ? s.text('جارٍ الإرسال…')
                : s.text('إعادة إرسال الرابط'),
          ),
        ),
        FilledButton(
          onPressed: _isChecking ? null : () => _checkVerification(auto: false),
          child: Text(
            _isChecking
                ? s.text('جارٍ التحقق…')
                : s.text('تم التأكيد ومتابعة'),
          ),
        ),
      ],
    );
  }
}
