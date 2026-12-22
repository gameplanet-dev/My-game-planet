import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/models/app_user.dart';
import '../application/session_controller.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final _handleController = TextEditingController();
  final _bioController = TextEditingController();
  final _countryController = TextEditingController();
  final _nameFocusNode = FocusNode(debugLabel: 'profile-name');
  final _handleFocusNode = FocusNode(debugLabel: 'profile-handle');
  final _genderFocusNode = FocusNode(debugLabel: 'profile-gender');
  final _bioFocusNode = FocusNode(debugLabel: 'profile-bio');
  final _countryFocusNode = FocusNode(debugLabel: 'profile-country');
  Gender? _gender;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).user;
    _nameController = TextEditingController(text: user?.displayName ?? '');
    _handleController.text = user?.handle ?? '';
    _bioController.text = user?.bio ?? '';
    _countryController.text = user?.country ?? '';
    if (user?.handle.isNotEmpty ?? false) {
      _gender = user!.gender;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _handleController.dispose();
    _bioController.dispose();
    _countryController.dispose();
    _nameFocusNode.dispose();
    _handleFocusNode.dispose();
    _genderFocusNode.dispose();
    _bioFocusNode.dispose();
    _countryFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || _gender == null) {
      if (_nameController.text.trim().length < 2) {
        _nameFocusNode.requestFocus();
      } else if (!RegExp(r'^[A-Za-z0-9_]{3,15}$')
          .hasMatch(_handleController.text.trim())) {
        _handleFocusNode.requestFocus();
      } else if (_gender == null) {
        _genderFocusNode.requestFocus();
      } else {
        _countryFocusNode.requestFocus();
      }
      Accessibility.announce(
        context,
        AppStrings.of(context).text('يرجى إكمال جميع الحقول المطلوبة.'),
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .completeProfile(
            displayName: _nameController.text,
            handle: _handleController.text,
            gender: _gender!,
            bio: _bioController.text,
            country: _countryController.text,
          );
      if (!mounted) {
        return;
      }
      Accessibility.announce(
        context,
        AppStrings.of(context).text('اكتمل ملفك الشخصي بنجاح.'),
      );
      context.go(AppRoutes.splash);
    } on StateError catch (error) {
      // **رسالة الخادم تُعرض لا تُبتلع:** رفض المعرّف المكرَّر يأتي
      // `StateError` من `_ensureHandleAvailable`، ونصّه يقول أي معرّف اصطدم
      // وبمن. واستبداله بـ«تحقق من اتصالك» يجعل المستخدم يظنّ العطل في
      // الشبكة فيعيد المحاولة بالمعرّف نفسه إلى ما لا نهاية.
      if (!mounted) {
        return;
      }
      final raw = error.message.trim();
      final message = raw.isEmpty
          ? AppStrings.of(context)
                .text('تعذر حفظ الملف الشخصي. تحقق من اتصالك ثم حاول مرة أخرى.')
          : raw;
      Accessibility.announce(context, message);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (!mounted) {
        return;
      }
      final message = AppStrings.of(context)
          .text('تعذر حفظ الملف الشخصي. تحقق من اتصالك ثم حاول مرة أخرى.');
      Accessibility.announce(context, message);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.text('أكمل ملفك الشخصي'))),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                s.text(
                  'هذه المعلومات تساعد اللاعبين على التعرف إليك داخل الغرف.',
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                focusNode: _nameFocusNode,
                maxLength: 15,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: s.text('الاسم الظاهر في الغرف'),
                  helperText: s.text('بين حرفين و15 حرفاً.'),
                ),
                validator: _validateDisplayName,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _handleController,
                focusNode: _handleFocusNode,
                maxLength: 15,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: s.text('اسم المستخدم أو المعرّف'),
                  prefixText: '@',
                  helperText: s.text(
                    'أحرف إنجليزية أو أرقام أو شرطة سفلية فقط.',
                  ),
                ),
                validator: _validateHandle,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Gender>(
                initialValue: _gender,
                focusNode: _genderFocusNode,
                decoration: InputDecoration(labelText: s.text('الجنس')),
                items: [
                  DropdownMenuItem(
                    value: Gender.male,
                    child: Text(s.text('ذكر')),
                  ),
                  DropdownMenuItem(
                    value: Gender.female,
                    child: Text(s.text('أنثى')),
                  ),
                  DropdownMenuItem(
                    value: Gender.preferNotToSay,
                    child: Text(s.text('أفضل عدم الإجابة')),
                  ),
                ],
                onChanged: (value) => setState(() => _gender = value),
                validator: (value) =>
                    value == null ? s.text('اختر الجنس للمتابعة.') : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bioController,
                focusNode: _bioFocusNode,
                minLines: 3,
                maxLines: 5,
                maxLength: 160,
                decoration: InputDecoration(
                  labelText: s.text('النبذة الشخصية (اختياري)'),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _countryController,
                focusNode: _countryFocusNode,
                maxLength: 50,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: s.text('الدولة'),
                  helperText: s.text('تظهر في ملفك العام للاعبين الآخرين.'),
                ),
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? s.text('الدولة مطلوبة للمتابعة.')
                    : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _submit,
                icon: const Icon(Icons.rocket_launch_outlined),
                label: Text(
                  _isSaving
                      ? s.text('جارٍ الحفظ…')
                      : s.text('هيا إلى GamePlanet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _validateDisplayName(String? value) {
    final name = value?.trim() ?? '';
    if (name.runes.length < 2 || name.runes.length > 15) {
      return AppStrings.of(context)
          .text('يجب أن يكون الاسم بين حرفين و15 حرفاً.');
    }
    return null;
  }

  String? _validateHandle(String? value) {
    final handle = value?.trim() ?? '';
    if (!RegExp(r'^[a-zA-Z0-9_]{3,15}$').hasMatch(handle)) {
      return AppStrings.of(context)
          .text('استخدم من 3 إلى 15 حرفاً إنجليزياً أو رقماً أو شرطة سفلية.');
    }
    return null;
  }
}
