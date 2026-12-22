import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/device/admin_device_service.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/theme/gameplanet_theme.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/models/support_ticket.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../auth/data/firebase_auth_service.dart';
import '../../auth/data/user_profile_repository.dart';
import '../../support/data/support_ticket_repository.dart';
import '../data/admin_moderation_client.dart';
import '../data/banned_users_store.dart';
import 'admin_maintenance_view.dart';
import 'admin_ticket_detail_screen.dart';
import '../../../core/accessibility/modal_accessibility.dart';

// حالة الحظر تُقرأ من موضع واحد مشترك مع شاشة «قائمة المستخدمين المحظورين»
// (`data/banned_users_store.dart`) بدل مصدرين منفصلين: كان هنا معرّفات محفوظة
// محلياً، وكان هناك قائمة في الذاكرة لا تُحمَّل ولا تُحفظ فتظهر فارغة دائماً.

class AdminCenterScreen extends StatefulWidget {
  const AdminCenterScreen({super.key});

  @override
  State<AdminCenterScreen> createState() => _AdminCenterScreenState();
}

class _AdminCenterScreenState extends State<AdminCenterScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);

    return GamePlanetScaffold(
      title: s.text('مركز الإدارة'),
      showBackButton: true,
      body: Column(
        children: [
          Container(
            color: theme.colorScheme.surface,
            child: TabBar(
              controller: _tabController,
              isScrollable: false,
              labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              indicatorColor: theme.colorScheme.primary,
              indicatorWeight: 3,
              labelColor: theme.colorScheme.primary,
              unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
              tabs: [
                Tab(
                  icon: const Icon(Icons.people_alt_rounded, size: 22),
                  text: s.text('مركز المستخدمين'),
                ),
                Tab(
                  icon: const Icon(Icons.confirmation_number_rounded, size: 22),
                  text: s.text('مركز التذاكر'),
                ),
                Tab(
                  icon: const Icon(Icons.build_rounded, size: 22),
                  text: s.text('مركز الصيانة'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                _AdminUsersTab(),
                _AdminTicketsTab(),
                AdminMaintenanceView(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 👥 تبويب مركز المستخدمين: يعرض جميع المسجلين من Firestore
class _AdminUsersTab extends ConsumerStatefulWidget {
  const _AdminUsersTab();

  @override
  ConsumerState<_AdminUsersTab> createState() => _AdminUsersTabState();
}

class _AdminUsersTabState extends ConsumerState<_AdminUsersTab> {
  String _searchQuery = '';
  bool _actionLoading = false;

  Future<void> _toggleBan(AppUser user, bool currentlyBanned) async {
    final s = AppStrings.of(context);

    // ── حارس أمامي قبل أي طلب ────────────────────────────────────────────
    //
    // **الخادم يرفض هاتين الحالتين أيضاً** (`cannot_ban_self` و
    // `cannot_ban_admin` في `handleModerateUser`)، وهذا تكرار مقصود: الخادم
    // يحمي من عميل مُعدَّل، والواجهة تحمي من طلب يعرف مقدماً أنه مرفوض. لكن
    // الفائدة الأهم أن الرسالة تصير مفهومة — «لا يمكنك حظر نفسك» بدل خطأ
    // شبكي عام بعد ثانيتين انتظار.
    //
    // **وحظر مشرف آخر خطر مركّب:** قد يكون هو المسؤول الوحيد القادر على فكّ
    // الحظر، فيُقفل المركز على الجميع. ولهذا يُمنع من الجهتين.
    if (user.id == ref.read(currentUserIdProvider)) {
      Accessibility.announce(context, s.text('لا يمكنك حظر حسابك.'));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.text('لا يمكنك حظر حسابك.'))),
      );
      return;
    }
    if (user.isAdmin) {
      final message = s.text(
        'لا يمكن حظر حساب مشرف. أزل صفة الإدارة عنه أولاً إن لزم.',
      );
      Accessibility.announce(context, message);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }

    final action = currentlyBanned ? 'unban' : 'ban';
    final confirm = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(
          currentlyBanned
              ? s.text('هل تريد فك الحظر عن {name}؟', {
                  'name': user.displayName,
                })
              : s.text('هل تريد حظر {name} ومنعه من تسجيل الدخول؟', {
                  'name': user.displayName,
                }),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.text('إلغاء')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: currentlyBanned
                  ? context.gp.success
                  : Theme.of(context).colorScheme.error,
            ),
            child: Text(s.text('نعم')),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _actionLoading = true);
    try {
      final outcome = await ref.read(adminModerationClientProvider).moderateUser(user.id, action);
      if (currentlyBanned) {
        await ref.read(bannedUsersProvider.notifier).unban(user.id);
      } else {
        // الاسم يُخزَّن مع المعرّف لأن المحظور غير متصل في الغالب، فلا يظهر في
        // دليل المتصلين ويصعب عرض اسمه لاحقاً.
        await ref
            .read(bannedUsersProvider.notifier)
            .ban(user.id, user.displayName);
      }

      if (mounted) {
        // إن لم يُطبَّق الأثر على الجهاز (لا بصمة على الوثيقة) نعرض التحذير
        // بدل رسالة النجاح: «حُظر الحساب» وحدها لا تكفي — الجهاز هو ما يصمد
        // لإعادة التثبيت، وهو ما لا يعرفه المسؤول لولا هذا النصّ.
        final warning = ref.read(adminModerationClientProvider).deviceWarning(
          s,
          outcome,
          banned: !currentlyBanned,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              warning ??
                  (currentlyBanned
                      ? s.text('تم فك الحظر بنجاح')
                      : s.text('تم حظر المستخدم بنجاح')),
            ),
            backgroundColor: warning != null
                ? Theme.of(context).colorScheme.error
                : (currentlyBanned ? context.gp.success : context.gp.warning),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${s.text('فشلت العملية')}: $e'),
            backgroundColor: GamePlanetColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  Future<void> _toggleAdmin(AppUser user) async {
    final s = AppStrings.of(context);
    final currentlyAdmin = user.isAdmin;
    final confirm = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(
          currentlyAdmin
              ? s.text('هل تريد بالتأكيد إلغاء صلاحيات الإدارة عن {name}؟', {
                  'name': user.displayName,
                })
              : s.text(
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
              backgroundColor: currentlyAdmin
                  ? Theme.of(context).colorScheme.error
                  : context.gp.warning,
            ),
            child: Text(s.text('نعم')),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _actionLoading = true);
    try {
      final action = currentlyAdmin ? 'removeAdmin' : 'makeAdmin';
      await ref.read(adminModerationClientProvider).moderateUser(user.id, action);

      // ── دورة حياة جهاز الإدارة ───────────────────────────────────────────
      //
      // **العطل:** الخادم يكتب وثيقة `adminDevices/{بصمة}` عند الترقية ويحذفها
      // عند السحب، والعميل لا يلمسها. و`authorizeUserDevice` و`revokeUserDevice`
      // مكتوبتان في خدمة الأجهزة **ولا يستدعيهما أحد** — فكانت دورة الحياة
      // كلها معتمدة على الخادم وحده. فإن كان الخادم غير منشور، أو تعذّر
      // الوصول إليه بعد نجاح تعديل الدور، بقيت الوثيقة على حالها.
      //
      // **والحذف هو الأخطر:** لو نُزع الدور وبقيت وثيقة الجهاز، دخل صاحبها
      // مركز الإدارة من واجهة التطبيق (فحص الواجهة يقرأ الوثيقة) بينما ترفضه
      // واجهات الخادم — فيرى شاشات إدارة لا تعمل. فالسحب يُنظّف الاثنين:
      // الدور هنا، والوثيقة هنا وهناك.
      //
      // **ولا نُفشل العملية إن فشل تعديل الوثيقة:** الدور هو الصلاحية الحقيقية،
      // والوثيقة شرط إضافي. وإفشال الترقية بسبب تعذّر كتابة وثيقة جهاز يترك
      // الحالة أسوأ: دور مكتوب ورسالة خطأ.
      final deviceService = ref.read(adminDeviceServiceProvider);
      if (currentlyAdmin) {
        await deviceService.revokeUserDevice(user);
      } else {
        await deviceService.authorizeUserDevice(user);
      }

      try {
        // موازنة محلية لقائمة العرض بعد نجاح الخادم — لا مصدر الصلاحية.
        await ref
            .read(userProfileRepositoryProvider)
            .setRole(user.id, admin: !currentlyAdmin);
      } catch (_) {}


      ref.invalidate(allUsersProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              currentlyAdmin
                  ? s.text('تم إلغاء صلاحيات الإدارة بنجاح')
                  : s.text('تم تعيين المستخدم كمدير بنجاح'),
            ),
            backgroundColor: currentlyAdmin ? context.gp.warning : context.gp.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${s.text('فشلت العملية')}: $e'),
            backgroundColor: GamePlanetColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  void _showUserDetails(AppUser user) {
    final s = AppStrings.of(context);
    // يُقرأ مرة واحدة عند فتح الورقة: لا يُعرض زر إدارة على حساب المشرف نفسه.
    final currentUserId = ref.read(currentUserIdProvider);
    showGamePlanetModalBottomSheet(
      context: context, isDismissible: false,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                  child: Text(
                    user.displayName.isNotEmpty
                        ? user.displayName.characters.first
                        : '?',
                    style: TextStyle(
                      fontSize: 24,
                      color:
                          Theme.of(context).colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        '@${user.handle}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),
            _DetailRow(
              icon: Icons.email_outlined,
              label: s.text('البريد الإلكتروني'),
              value: user.email.isNotEmpty ? user.email : s.text('غير متوفر'),
            ),
            _DetailRow(
              icon: Icons.fingerprint,
              label: 'User ID',
              value: user.id,
            ),
            _DetailRow(
              icon: Icons.public,
              label: s.text('الدولة'),
              value: user.country.isNotEmpty ? user.country : s.text('غير محددة'),
            ),
            _DetailRow(
              icon: Icons.info_outline,
              label: s.text('النبذة التعريفية'),
              value: user.bio.isNotEmpty ? user.bio : s.text('لا توجد نبذة'),
            ),
            if (user.joinedAt != null)
              _DetailRow(
                icon: Icons.calendar_today_outlined,
                label: s.text('تاريخ التسجيل'),
                value: user.joinedAt!.toLocal().toString().split('.').first,
              ),
            _DetailRow(
              icon: Icons.security,
              label: s.text('الرتبة'),
              value: user.isAdmin ? s.text('مشرف نظام') : s.text('مستخدم عادي'),
            ),
            if (user.id != currentUserId) ...[
              const Divider(),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _actionLoading
                          ? null
                          : () {
                              Navigator.of(ctx).pop();
                              _toggleAdmin(user);
                            },
                      icon: Icon(
                        user.isAdmin
                            ? Icons.remove_moderator_outlined
                            : Icons.add_moderator_outlined,
                        color: user.isAdmin ? Theme.of(context).colorScheme.error : context.gp.warning,
                      ),
                      label: Text(
                        user.isAdmin
                            ? s.text('إلغاء صفة المدير')
                            : s.text('تعيين كمدير'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (!user.isAdmin)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _actionLoading
                            ? null
                            : () {
                                Navigator.of(ctx).pop();
                                final isBanned = ref
                                    .read(bannedUserIdsProvider)
                                    .contains(user.id);
                                _toggleBan(user, isBanned);
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ref
                                  .read(bannedUserIdsProvider)
                                  .contains(user.id)
                              ? context.gp.success
                              : Theme.of(context).colorScheme.error,
                          foregroundColor: Theme.of(context).colorScheme.onPrimary,
                        ),
                        icon: Icon(
                          ref
                                  .read(bannedUserIdsProvider)
                                  .contains(user.id)
                              ? Icons.lock_open_rounded
                              : Icons.block_rounded,
                        ),
                        label: Text(
                          ref
                                  .read(bannedUserIdsProvider)
                                  .contains(user.id)
                              ? s.text('إلغاء حظر المستخدم')
                              : s.text('حظر الحساب'),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final usersAsync = ref.watch(allUsersProvider);
    final bannedIds = ref.watch(bannedUserIdsProvider);
    final currentUserId = ref
        .watch(currentUserIdProvider);

    return Column(
      children: [
        if (_actionLoading) const LinearProgressIndicator(),
        // Search & Count Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            onChanged: (q) => setState(() => _searchQuery = q.trim()),
            decoration: InputDecoration(
              hintText: s.text('ابحث بالاسم، المعرّف (@handle)، أو البريد...'),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: s.text('مسح البحث'),
                      onPressed: () => setState(() => _searchQuery = ''),
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
            ),
          ),
        ),
        Expanded(
          child: usersAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
                    const SizedBox(height: 12),
                    Text(
                      '${s.text('تعذر تحميل المستخدمين')}: $e',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(allUsersProvider),
                      child: Text(s.text('إعادة المحاولة')),
                    ),
                  ],
                ),
              ),
            ),
            data: (allUsers) {
              final query = _searchQuery.toLowerCase();
              final filtered = allUsers.where((u) {
                if (query.isEmpty) return true;
                return u.displayName.toLowerCase().contains(query) ||
                    u.handle.toLowerCase().contains(query) ||
                    u.email.toLowerCase().contains(query);
              }).toList();

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          // **لا نقول «إجمالي» عن قائمة مقتطعة.** الاشتراك
                          // يجلب أحدث ٥٠٠ مستخدم فقط (انظر
                          // `watchAllUsersLimit`). وقول «إجمالي المستخدمين:
                          // ٥٠٠» عند وجود ألفين رقم كاذب يبني عليه المسؤول
                          // قراراً. فنُعلن الحدّ حين نبلغه.
                          allUsers.length >=
                                  UserProfileRepository.watchAllUsersLimit
                              ? s.text('أحدث {count} مستخدم (القائمة مقتطعة)', {
                                  'count': '${allUsers.length}',
                                })
                              : '${s.text('إجمالي المستخدمين')}: ${allUsers.length}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        if (filtered.length != allUsers.length)
                          Text(
                            '${s.text('نتائج البحث')}: ${filtered.length}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  const Divider(height: 10),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Text(
                              _searchQuery.isEmpty
                                  ? s.text('لا يوجد مستخدمون مسجلون حالياً.')
                                  : s.text('لا توجد نتائج مطابقة لبحثك.'),
                            ),
                          )
                        : ListView.builder(
                            itemCount: filtered.length,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            itemBuilder: (context, index) {
                              final user = filtered[index];
                              final isSelf = user.id == currentUserId;
                              final isBanned = bannedIds.contains(user.id);
                              final isOnline =
                                  user.presence == Presence.online;

                              return Card(
                                margin: const EdgeInsets.symmetric(
                                  vertical: 5,
                                  horizontal: 4,
                                ),
                                elevation: 0.5,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: isBanned
                                        ? Theme.of(context).colorScheme.error.withValues(alpha: 0.5)
                                        : Theme.of(context)
                                            .colorScheme
                                            .outlineVariant,
                                  ),
                                ),
                                child: InkWell(
                                  onTap: () => _showUserDetails(user),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        Stack(
                                          children: [
                                            CircleAvatar(
                                              backgroundColor: user.isAdmin
                                                  ? context.gp.warning
                                                  : Theme.of(context)
                                                      .colorScheme
                                                      .primaryContainer,
                                              child: Text(
                                                user.displayName.isNotEmpty
                                                    ? user.displayName.characters
                                                        .first
                                                    : '?',
                                                style: TextStyle(
                                                  color: user.isAdmin
                                                      ? context.gp.onWarning
                                                      : Theme.of(context)
                                                          .colorScheme
                                                          .onPrimaryContainer,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              right: 0,
                                              bottom: 0,
                                              child: Container(
                                                width: 12,
                                                height: 12,
                                                decoration: BoxDecoration(
                                                  color: isOnline
                                                      ? context.gp.success
                                                      : context.gp.offline,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .surface,
                                                    width: 2,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      user.displayName,
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 15,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  if (user.isAdmin) ...[
                                                    const SizedBox(width: 6),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 6,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: context.gp.warning
                                                            .withValues(
                                                                alpha: 0.2),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                                6),
                                                        border: Border.all(
                                                          color: context.gp.warning,
                                                        ),
                                                      ),
                                                      child: Text(
                                                        s.text('مشرف'),
                                                        style: const TextStyle(
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors
                                                              .amberAccent,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                  if (isBanned) ...[
                                                    const SizedBox(width: 6),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 6,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: Theme.of(context).colorScheme.error
                                                            .withValues(
                                                                alpha: 0.2),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                                6),
                                                        border: Border.all(
                                                          color: Theme.of(context).colorScheme.error,
                                                        ),
                                                      ),
                                                      child: Text(
                                                        s.text('محظور'),
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Theme.of(context).colorScheme.error,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '@${user.handle} • ${user.email.isNotEmpty ? user.email : user.country}',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (!isSelf) ...[
                                          ElevatedButton.icon(
                                            onPressed: _actionLoading
                                                ? null
                                                : () => _toggleAdmin(user),
                                            style: ElevatedButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 6,
                                              ),
                                              backgroundColor: user.isAdmin
                                                  ? context.gp.warning
                                                  : context.gp.info,
                                              foregroundColor: Theme.of(context).colorScheme.onPrimary,
                                            ),
                                            icon: Icon(
                                              user.isAdmin
                                                  ? Icons.remove_moderator
                                                  : Icons.add_moderator,
                                              size: 16,
                                            ),
                                            label: Text(
                                              user.isAdmin
                                                  ? s.text('إلغاء الإدارة')
                                                  : s.text('تعيين كمدير'),
                                              style: const TextStyle(fontSize: 11),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          if (!user.isAdmin)
                                            IconButton(
                                              onPressed: _actionLoading
                                                  ? null
                                                  : () => _toggleBan(
                                                      user, isBanned),
                                              icon: Icon(
                                                isBanned
                                                    ? Icons.lock_open_rounded
                                                    : Icons.block_rounded,
                                                color: isBanned
                                                    ? context.gp.success
                                                    : Theme.of(context)
                                                        .colorScheme
                                                        .error,
                                                size: 20,
                                              ),
                                              tooltip: isBanned
                                                  ? s.text('إلغاء حظر المستخدم')
                                                  : s.text('حظر الحساب'),
                                            ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: SelectableText(value),
          ),
        ],
      ),
    );
  }
}

/// 🎫 تبويب مركز الدعم والتذاكر: يعرض كافة التذاكر مع فلترة والرد عليها
class _AdminTicketsTab extends ConsumerStatefulWidget {
  const _AdminTicketsTab();

  @override
  ConsumerState<_AdminTicketsTab> createState() => _AdminTicketsTabState();
}

class _AdminTicketsTabState extends ConsumerState<_AdminTicketsTab> {
  SupportTicketStatus? _statusFilter;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final ticketsAsync = ref.watch(allSupportTicketsProvider);

    return Column(
      children: [
        // Filter Chips
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(
            children: [
              FilterChip(
                label: Text(s.text('الكل')),
                selected: _statusFilter == null,
                onSelected: (_) => setState(() => _statusFilter = null),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text(s.text('قيد المراجعة')),
                selected:
                    _statusFilter == SupportTicketStatus.underReview,
                selectedColor: context.gp.warning.withValues(alpha: 0.25),
                onSelected: (_) => setState(() =>
                    _statusFilter = SupportTicketStatus.underReview),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text(s.text('تمت المعالجة')),
                selected: _statusFilter == SupportTicketStatus.resolved,
                selectedColor: context.gp.success.withValues(alpha: 0.25),
                onSelected: (_) => setState(() =>
                    _statusFilter = SupportTicketStatus.resolved),
              ),
            ],
          ),
        ),
        // Search Input
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: TextField(
            onChanged: (q) => setState(() => _searchQuery = q.trim()),
            decoration: InputDecoration(
              hintText: s.text('ابحث في عنوان التذكرة أو بريد المستخدم...'),
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      tooltip: s.text('مسح البحث'),
                      onPressed: () => setState(() => _searchQuery = ''),
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              filled: true,
            ),
          ),
        ),
        const Divider(height: 12),
        Expanded(
          child: ticketsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
                    const SizedBox(height: 12),
                    Text(
                      '${s.text('تعذر تحميل التذاكر')}: $e',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(allSupportTicketsProvider),
                      child: Text(s.text('إعادة المحاولة')),
                    ),
                  ],
                ),
              ),
            ),
            data: (tickets) {
              final query = _searchQuery.toLowerCase();
              final filtered = tickets.where((t) {
                if (_statusFilter != null && t.status != _statusFilter) {
                  return false;
                }
                if (query.isNotEmpty) {
                  return t.subject.toLowerCase().contains(query) ||
                      t.email.toLowerCase().contains(query) ||
                      t.description.toLowerCase().contains(query);
                }
                return true;
              }).toList();

              if (filtered.isEmpty) {
                return Center(
                  child: Text(
                    _searchQuery.isNotEmpty || _statusFilter != null
                        ? s.text('لا توجد تذاكر تطابق الفلتر المحدد.')
                        : s.text('لا توجد أي تذاكر دعم حتى الآن.'),
                  ),
                );
              }

              return ListView.builder(
                itemCount: filtered.length,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                itemBuilder: (context, index) {
                  final ticket = filtered[index];
                  final isResolved =
                      ticket.status == SupportTicketStatus.resolved;
                  final hasAdminReply = ticket.adminReply != null &&
                      ticket.adminReply!.trim().isNotEmpty;

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: isResolved
                            ? context.gp.success.withValues(alpha: 0.3)
                            : context.gp.warning.withValues(alpha: 0.3),
                      ),
                    ),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                AdminTicketDetailScreen(ticket: ticket),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isResolved
                                        ? context.gp.success.withValues(alpha: 0.15)
                                        : context.gp.warning.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: isResolved
                                          ? context.gp.success
                                          : context.gp.warning,
                                    ),
                                  ),
                                  child: Text(
                                    isResolved
                                        ? s.text('تمت المعالجة')
                                        : s.text('قيد المراجعة'),
                                    style: TextStyle(
                                      color: isResolved
                                          ? context.gp.success
                                          : context.gp.warning,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                if (hasAdminReply)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primaryContainer,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.check_rounded,
                                          size: 14,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          s.text('تم الرد'),
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                // ── شارة الدليل الصوتي ──────────────────
                                //
                                // **بلا هذه الشارة يعمل المشرف على بلاغ ناقص
                                // وهو يظنّه تاماً.** مقطع الدليل يُرفع إلى
                                // مخزن مستقل ويُشار إليه بمعرّف في التذكرة،
                                // ولا شيء في القائمة كان يقول إن هناك ما
                                // يُسمَع. فكان المشرف يقرأ الوصف ويحكم، ثم
                                // يكتشف الدليل بعد فتح التذكرة — أو لا يكتشفه
                                // أصلاً إن لم يفتحها.
                                if (ticket.evidenceIds.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .tertiaryContainer,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.graphic_eq_rounded,
                                          size: 14,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onTertiaryContainer,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          s.text('دليل صوتي ({count})', {
                                            'count': '${ticket.evidenceIds.length}',
                                          }),
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onTertiaryContainer,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              ticket.subject,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              ticket.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    ticket.email,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  _formatTicketDate(ticket.createdAt),
                                  style:
                                      Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatTicketDate(DateTime date) {
    final local = date.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }
}


// ── ملاحظة على ما ليس هنا: لا تبويب لأجهزة الإدارة ────────────────────────
//
// كان هنا تعليق يصف «تبويب أجهزة الإدارة» — وصفاً لتبويب **غير موجود**،
// والتبويب نفسه أُزيل قبل هذه الجولة. وتعليق يصف شاشة غير موجودة أسوأ من
// غياب التعليق: القارئ يبحث عن ميزة لا وجود لها، أو يظنّها معطّلة.
//
// **ودورة حياة الجهاز لم تُفقد بإزالته:** صارت في `_toggleAdmin` — الترقية
// تكتب `adminDevices/{بصمة}` والسحب يحذفها، والخادم يفعل الأمر نفسه. والقائمة
// الكاملة للأجهزة المصرّحة متاحة من `AdminDeviceService.watchAuthorizedDevices`
// إن احتيج إليها يوماً.

