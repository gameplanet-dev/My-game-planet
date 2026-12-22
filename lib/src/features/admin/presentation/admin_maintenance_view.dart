import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/theme/gameplanet_theme.dart';
import '../data/admin_maintenance_client.dart';
import '../../../core/accessibility/modal_accessibility.dart';

/// تبويب مركز الصيانة — **محتوى فقط، بلا `Scaffold`**.
///
/// **ولماذا أُزيلت `AdminMaintenanceScreen` من هنا:** كانت غلافاً يضع هذا
/// المحتوى داخل `Scaffold` و`AppBar` خاصين به، ولا يستدعيه أحد. والمركز يعرض
/// هذا المحتوى داخل `TabBarView` له هويته وإطاره، فلو استُدعي الغلاف لظهر
/// شريط عنوان ثانٍ داخل الشاشة. فبقي المحتوى وحده، وهو ما يُستعمل فعلاً.
class AdminMaintenanceView extends ConsumerStatefulWidget {
  const AdminMaintenanceView({super.key});

  @override
  ConsumerState<AdminMaintenanceView> createState() =>
      _AdminMaintenanceViewState();
}

class _AdminMaintenanceViewState extends ConsumerState<AdminMaintenanceView> {
  bool _isLoading = true;
  bool _isSaving = false;

  bool _isBroadcasting = false;

  bool _maintenance = false;
  final _minVersionController = TextEditingController();
  final _latestVersionController = TextEditingController();
  final _updateUrlController = TextEditingController();
  final _maintenanceMessageController = TextEditingController();
  final _updateMessageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchConfig();
  }

  @override
  void dispose() {
    _minVersionController.dispose();
    _latestVersionController.dispose();
    _updateUrlController.dispose();
    _maintenanceMessageController.dispose();
    _updateMessageController.dispose();
    super.dispose();
  }

  Future<void> _fetchConfig() async {
    setState(() => _isLoading = true);
    try {
      final config =
          await ref.read(adminMaintenanceClientProvider).getConfig();
      if (!mounted) return;
      setState(() {
        _maintenance = config['maintenance'] == true;
        _minVersionController.text =
            (config['minimumSupportedVersion'] as String?) ?? '';
        _latestVersionController.text =
            (config['latestVersion'] as String?) ?? '';
        _updateUrlController.text = (config['updateUrl'] as String?) ?? '';
        _maintenanceMessageController.text =
            (config['maintenanceMessage'] as String?) ?? '';
        _updateMessageController.text =
            (config['updateMessage'] as String?) ?? '';
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading config: $e')),
      );
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendBroadcastNotice() async {
    final message = _maintenanceMessageController.text.trim();
    final s = AppStrings.of(context);
    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.text('يرجى كتابة رسالة الصيانة أولاً لإرسالها للاعبين.')),
          backgroundColor: context.gp.warning,
        ),
      );
      return;
    }

    final confirmed = await showGamePlanetDialog<bool>(
      context: context, barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(s.text('إرسال تنبيه الصيانة لجميع اللاعبين')),
        content: Text(
          s.text(
            'هل تريد إرسال هذا التنبيه الآن لجميع المستخدمين (إشعار خارجي بالهاتف، وتنبيه فوري داخل التطبيق، ورسالة في الغرف) دون تفعيل وضع الصيانة؟\n\nنص التنبيه:\n"{message}"',
            {'message': message},
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.text('إلغاء')),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(ctx).pop(true),
            icon: const Icon(Icons.send_rounded),
            label: Text(s.text('إرسال التنبيه الآن')),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isBroadcasting = true);
    try {
      await ref.read(adminMaintenanceClientProvider).broadcastNotice(
            message: message,
            title: 'تنبيه صيانة — GamePlanet',
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.text('تم إرسال تنبيه الصيانة لجميع اللاعبين بنجاح 📢')),
          backgroundColor: context.gp.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error broadcasting notice: $e'),
          backgroundColor: GamePlanetColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isBroadcasting = false);
    }
  }

  Future<void> _saveConfig() async {
    final s = AppStrings.of(context);
    if (_maintenance) {
      final confirmed = await showGamePlanetDialog<bool>(
        context: context, barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text(s.text('تأكيد تفعيل وضع الصيانة')),
          content: Text(
            s.text(
              'تحذير: تفعيل وضع الصيانة سيقوم فوراً بطرد جميع اللاعبين من التطبيق والغرف والمحادثات الصوتية ونقلهم لشاشة الصيانة، ولن يستطيع الدخول سوى المشرف. هل تريد الاستمرار؟',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(s.text('إلغاء')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: GamePlanetColors.danger),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(s.text('نعم، طرد الجميع وتفعيل الصيانة')),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }

    setState(() => _isSaving = true);
    try {
      await ref.read(adminMaintenanceClientProvider).updateConfig(
            maintenance: _maintenance,
            minimumSupportedVersion: _minVersionController.text,
            latestVersion: _latestVersionController.text,
            updateUrl: _updateUrlController.text,
            maintenanceMessage: _maintenanceMessageController.text,
            updateMessage: _updateMessageController.text,
            broadcastNotice: !_maintenance && _maintenanceMessageController.text.trim().isNotEmpty,
          );
      if (!mounted) return;
      final isCleared = _maintenanceMessageController.text.trim().isEmpty;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isCleared
              ? s.text('تم حفظ الإعدادات وحذف تنبيه الصيانة بنجاح')
              : s.text('تم حفظ إعدادات الصيانة والتحديثات بنجاح')),
          backgroundColor: context.gp.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving config: $e'),
          backgroundColor: GamePlanetColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 0,
            color: _maintenance
                ? GamePlanetColors.danger.withValues(alpha: 0.12)
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: _maintenance
                    ? GamePlanetColors.danger
                    : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              title: Text(
                s.text('وضع الصيانة (طرد الجميع ومنع الدخول)'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                s.text('تفعيل هذا الخيار سيمنع جميع اللاعبين من دخول التطبيق فوراً'),
              ),
              activeThumbColor: GamePlanetColors.danger,
              value: _maintenance,
              onChanged: (val) => setState(() => _maintenance = val),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _maintenanceMessageController,
            decoration: InputDecoration(
              labelText: s.text('رسالة الصيانة التي ستظهر للاعبين'),
              hintText: s.text('النظام يخضع للصيانة الدورية، سنعود قريباً...'),
              border: const OutlineInputBorder(),
              filled: true,
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: (_isSaving || _isBroadcasting) ? null : _sendBroadcastNotice,
            icon: _isBroadcasting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(Icons.campaign_rounded, color: context.gp.warning),
            label: Text(
              _isBroadcasting
                  ? s.text('جارِ إرسال التنبيه...')
                  : s.text('إرسال تنبيه الصيانة لجميع اللاعبين الآن (بدون إغلاق التطبيق)'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              side: BorderSide(color: context.gp.warning, width: 1.5),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            s.text('تلميح: أرسل التنبيه لتحذير اللاعبين قبل تفعيل الصيانة بدقائق حتى ينهوا ألعابهم.'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.gp.offline),
          ),
          const SizedBox(height: 28),
          const Divider(),
          const SizedBox(height: 16),
          Text(
            s.text('إعدادات التحديث الإجباري والتوافق'),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _minVersionController,
            decoration: InputDecoration(
              labelText: s.text('أقل إصدار مسموح به (مثال: 1.10.17)'),
              border: const OutlineInputBorder(),
              helperText: s.text('أي إصدار أقل من هذا سيُجبر على التحديث ولن يدخل التطبيق.'),
              filled: true,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _latestVersionController,
            decoration: InputDecoration(
              labelText: s.text('أحدث إصدار (مثال: 1.10.18)'),
              border: const OutlineInputBorder(),
              filled: true,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _updateUrlController,
            decoration: InputDecoration(
              labelText: s.text('رابط التحديث (المتجر أو الموقع الرسمي)'),
              border: const OutlineInputBorder(),
              filled: true,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _updateMessageController,
            decoration: InputDecoration(
              labelText: s.text('رسالة التحديث التي تظهر للمستخدمين'),
              border: const OutlineInputBorder(),
              filled: true,
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 36),
          FilledButton.icon(
            onPressed: _isSaving ? null : _saveConfig,
            icon: _isSaving
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Theme.of(context).colorScheme.onPrimary,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.save_rounded),
            label: Text(
              _isSaving
                  ? s.text('جار الحفظ والتطبيق...')
                  : s.text('حفظ وتطبيق التغييرات فوراً'),
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

