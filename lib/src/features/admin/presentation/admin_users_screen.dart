import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../users/data/user_directory_client.dart';
import '../data/admin_moderation_client.dart';
import '../data/banned_users_store.dart';

// **حالة الحظر موضع واحد:** كانت هنا قائمة في الذاكرة (`build() => []`) بلا
// تحميل ولا حفظ، فتقول هذه الشاشة **«لا يوجد مستخدمون محظورون حالياً.»** في كل
// تشغيل ولو كان هناك محظورون — وتُفرغ نفسها عند الخروج، وتخالف شاشة مركز الإدارة
// التي كانت تحفظ قائمتها. وهي الآن تقرأ من `banned_users_store.dart`، نفس مصدر
// مركز الإدارة، فلا تختلف الشاشتان.

/// نتيجة إجراء إشرافي: **هل طُبِّق على الجهاز أم على الحساب وحده؟**
///
/// **والردّ `2xx` لا يعني أن الجهاز حُظر.** الخادم يحتاج `deviceFingerprint` على
/// وثيقة اللاعب ليضيفه إلى `bannedDevices`، وغيابه يعني أن الحظر **حسابيّ فقط**
/// ⇒ يُلتفّ عليه بحساب جديد على الجهاز نفسه. وكان العميل يُعلن «تم حظر المستخدم
/// بنجاح» في الحالتين، فلا يعرف المسؤول أن نصف الإجراء لم يُنفَّذ. فتُعاد النتيجة
/// صريحة بدل إعلان نجاح أعمى.
class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  bool _isLoading = false;

  Future<void> _banUser(DirectoryUser user) async {
    final s = AppStrings.of(context);
    setState(() => _isLoading = true);
    try {
      final outcome = await ref.read(adminModerationClientProvider).moderateUser(user.id, 'ban');
      await ref
          .read(bannedUsersProvider.notifier)
          .ban(user.id, user.displayName);
      if (mounted) {
        final warning = ref.read(adminModerationClientProvider).deviceWarning(
          s,
          outcome,
          banned: true,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(warning ?? s.text('تم حظر المستخدم بنجاح')),
            // تحذير لا نجاح: الحساب حُظر والجهاز لا.
            backgroundColor: warning == null ? null : Theme.of(context).colorScheme.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _makeAdminUser(DirectoryUser user) async {
    final s = AppStrings.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(
          s.text(
            'هل تريد تعيين {name} كمدير للمنصة؟',
            {'name': user.displayName},
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.text('إلغاء')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: context.gp.warning,
            ),
            child: Text(s.text('نعم')),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(adminModerationClientProvider).moderateUser(user.id, 'makeAdmin');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.text('تم تعيين المستخدم كمدير بنجاح')),
            backgroundColor: context.gp.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final errText = e is StateError ? s.errorText(e.message) : s.errorText('تعذر إكمال العملية. حاول مرة أخرى.');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errText)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final usersAsync = ref.watch(onlineDirectoryProvider);

    return GamePlanetScaffold(
      title: s.text('مركز المستخدمين'),
      showBackButton: true,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AdminBannedUsersScreen()),
                );
              },
              icon: const Icon(Icons.block),
              label: Text(s.text('قائمة المستخدمين المحظورين')),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: Theme.of(context).colorScheme.errorContainer,
                foregroundColor: Theme.of(context).colorScheme.onErrorContainer,
              ),
            ),
          ),
          if (_isLoading) const LinearProgressIndicator(),
          const Divider(),
          Expanded(
            child: usersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text(s.text('حدث خطأ في تحميل المستخدمين.'))),
              data: (users) {
                if (users.isEmpty) {
                  return Center(child: Text(s.text('لا يوجد مستخدمون حالياً.')));
                }
                return ListView.builder(
                  itemCount: users.length,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return Card(
                      child: ListTile(
                        title: Text(user.displayName),
                        subtitle: Text('ID: ${user.id}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ElevatedButton.icon(
                              onPressed: _isLoading ? null : () => _makeAdminUser(user),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: context.gp.warning,
                                foregroundColor: context.gp.onWarning,
                              ),
                              icon: const Icon(Icons.add_moderator, size: 16),
                              label: Text(s.text('تعيين كمدير')),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _isLoading ? null : () => _banUser(user),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).colorScheme.error,
                                foregroundColor: Theme.of(context).colorScheme.onError,
                              ),
                              child: Text(s.text('حظر الحساب')),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class AdminBannedUsersScreen extends ConsumerStatefulWidget {
  const AdminBannedUsersScreen({super.key});

  @override
  ConsumerState<AdminBannedUsersScreen> createState() => _AdminBannedUsersScreenState();
}

class _AdminBannedUsersScreenState extends ConsumerState<AdminBannedUsersScreen> {
  bool _isLoading = false;

  /// المحظور يأتي كسجلّ مخزَّن لا كـ`DirectoryUser`: حسابه معطَّل في Auth فلا
  /// يظهر في دليل المتصلين، والاسم محفوظ مع المعرّف لهذا السبب.
  Future<void> _unbanUser(BannedUserRecord record) async {
    final s = AppStrings.of(context);
    setState(() => _isLoading = true);
    try {
      final outcome = await ref.read(adminModerationClientProvider).moderateUser(record.id, 'unban');
      await ref.read(bannedUsersProvider.notifier).unban(record.id);
      if (mounted) {
        final warning = ref.read(adminModerationClientProvider).deviceWarning(
          s,
          outcome,
          banned: false,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(warning ?? s.text('تم فك الحظر بنجاح')),
            backgroundColor: warning == null ? null : Theme.of(context).colorScheme.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final bannedUsers = ref.watch(bannedUsersProvider);

    return GamePlanetScaffold(
      title: s.text('قائمة المستخدمين المحظورين'),
      showBackButton: true,
      body: Column(
        children: [
          if (_isLoading) const LinearProgressIndicator(),
          Expanded(
            child: bannedUsers.isEmpty
                ? Center(child: Text(s.text('لا يوجد مستخدمون محظورون حالياً.')))
                : ListView.builder(
                    itemCount: bannedUsers.length,
                    padding: const EdgeInsets.all(16),
                    itemBuilder: (context, index) {
                      final record = bannedUsers[index];
                      return Card(
                        child: ListTile(
                          title: Text(record.displayName),
                          subtitle: Text('ID: ${record.id}'),
                          trailing: ElevatedButton(
                            onPressed:
                                _isLoading ? null : () => _unbanUser(record),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: context.gp.success,
                              foregroundColor: context.gp.onSuccess,
                            ),
                            child: Text(s.text('إلغاء حظر المستخدم')),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
