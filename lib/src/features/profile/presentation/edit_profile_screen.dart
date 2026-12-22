import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../auth/application/session_controller.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late final TextEditingController _countryController;
  bool _isSaving = false;

  /// هل مُلئت الحقول من المستخدم الحالي؟ يمنع الملء المتكرّر فوق كتابة اللاعب.
  bool _hydrated = false;

  @override
  void initState() {
    super.initState();
    // **بلا `!`:** من يفتح هذه الشاشة داخل الجلسة يفترض أن المستخدم موجود،
    // لكن الجلسة قد تنتهي في اللحظة الفاصلة — حظر من الإدارة، أو خروج من
    // جهاز آخر. و`!` على `null` تُسقط الشاشة الحمراء قبل أن تُبنى. والحقول
    // الفارغة تُملأ من `build` حين يصل المستخدم، فلا يفقد أحد كتابته.
    final user = ref.read(authControllerProvider).user;
    _nameController = TextEditingController(text: user?.displayName ?? '');
    _bioController = TextEditingController(text: user?.bio ?? '');
    _countryController = TextEditingController(text: user?.country ?? '');
    _hydrated = user != null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    // **الخروج المبكر بدل السقوط:** لو انتهت الجلسة والشاشة مفتوحة، فالحفظ
    // لا معنى له — والنداء على `notifier` بلا مستخدم يعيد بلا كتابة، فتظنّ
    // الشاشة أنها حفظت وتُغلق على وهم. والصمت هنا أصدق من «تم الحفظ».
    if (ref.read(authControllerProvider).user == null) {
      if (!mounted) return;
      final message = AppStrings.of(context)
          .text('انتهت جلستك. سجّل الدخول ثم حاول مرة أخرى.');
      Accessibility.announce(context, message);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    setState(() => _isSaving = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .updateProfile(
            displayName: _nameController.text,
            bio: _bioController.text,
            country: _countryController.text,
          );
      if (!mounted) {
        return;
      }
      Accessibility.announce(
        context,
        AppStrings.of(context).text('تم حفظ تعديلات الملف الشخصي.'),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.profile);
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      final message = AppStrings.of(context)
          .text('تعذر حفظ تعديلات الملف الشخصي. حاول مرة أخرى.');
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
    final user = ref.watch(authControllerProvider).user;
    // **لا `!` هنا:** الجلسة قد تنتهي والشاشة مفتوحة (حظر إداري، أو خروج من
    // جهاز آخر)، و`user!` كان يُسقط الشاشة الحمراء في وجه اللاعب. والصفحة
    // تُبنى بمؤشّر انتظار حتى تُغلق الشاشة من المسار.
    if (user == null) {
      return GamePlanetScaffold(
        title: AppStrings.of(context).text('تعديل الملف الشخصي'),
        showBackButton: true,
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    // **والملء المؤجّل يحمي ما كتبه اللاعب:** إن وصل المستخدم بعد بناء الشاشة
    // (فتح مباشر لمسار التعديل قبل تحميل الجلسة) كانت الحقول فارغة، وحفظها
    // يمسح الاسم والبلد الحقيقيين. فيُملأ مرة واحدة فقط، وبعد الإطار، حتى
    // لا يُدهَس حرف كتبه اللاعب في الأثناء.
    if (!_hydrated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _hydrated) return;
        _hydrated = true;
        _nameController.text = user.displayName;
        _bioController.text = user.bio;
        _countryController.text = user.country;
      });
    }
    return GamePlanetScaffold(
      title: AppStrings.of(context).text('تعديل الملف الشخصي'),
      showBackButton: true,
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameController,
              maxLength: 15,
              decoration: InputDecoration(
                labelText: AppStrings.of(context).text('الاسم الظاهر'),
              ),
              validator: (value) {
                final length = value?.trim().runes.length ?? 0;
                return length < 2 || length > 15
                    ? AppStrings.of(context)
                          .text('يجب أن يكون الاسم بين حرفين و15 حرفاً.')
                    : null;
              },
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                title: Text(AppStrings.of(context).text('اسم المستخدم')),
                subtitle: Text('@${user.handle}'),
                trailing: Text(AppStrings.of(context).text('غير قابل للتعديل')),
              ),
            ),
            Card(
              child: ListTile(
                title: Text(AppStrings.of(context).text('الجنس')),
                subtitle: Text(
                  AppStrings.of(context)
                      .text('لا يمكن تعديله بعد إنشاء الحساب.'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _bioController,
              maxLength: 160,
              minLines: 3,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: AppStrings.of(context).text('النبذة الشخصية'),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _countryController,
              maxLength: 50,
              decoration: InputDecoration(
                labelText: AppStrings.of(context).text('الدولة'),
                helperText: AppStrings.of(
                  context,
                ).text('تظهر في ملفك العام للاعبين الآخرين.'),
              ),
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? AppStrings.of(context).text('الدولة مطلوبة للمتابعة.')
                  : null,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(
                _isSaving
                    ? AppStrings.of(context).text('جارٍ الحفظ…')
                    : AppStrings.of(context).text('حفظ التعديلات'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
