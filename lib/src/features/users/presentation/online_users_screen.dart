import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../../shared/widgets/gameplanet_ui.dart';
import '../data/user_directory_client.dart';
import 'friend_room_status.dart';

class OnlineUsersScreen extends ConsumerStatefulWidget {
  const OnlineUsersScreen({super.key});

  @override
  ConsumerState<OnlineUsersScreen> createState() => _OnlineUsersScreenState();
}

class _OnlineUsersScreenState extends ConsumerState<OnlineUsersScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode(debugLabel: 'online-users-search');

  /// عميل واحد للشاشة كلها، لا عميل لكل تحميل.
  ///
  /// **ولماذا هذا ليس تحسيناً تجميلياً:** `UserDirectoryClient` يملك
  /// `http.Client` خاصاً به، وهذا الأخير يملك تجمّع اتصالات. وكان يُنشأ داخل
  /// `_loadUsers` مع كل نداء — أي مع كل حرف بعد تأخير ٣٥٠ms، ومع كل دورة من
  /// المؤقّت كل ٢٥ ثانية — ولا يُغلق أبداً. فتبقى كل تلك الاتصالات مفتوحة حتى
  /// يجمعها جامع القمامة، وقد لا يجمعها: `http.Client` يمسك موارد نظام لا
  /// تُحرَّر بالمرجع وحده. والنتيجة على جهاز بطيء: مقابس مستنزفة وبطارية
  /// تُستهلك في اتصالات يتيمة.
  final UserDirectoryClient _directoryClient = UserDirectoryClient();

  List<DirectoryUser> _users = const [];
  bool _loading = true;
  bool _hasError = false;
  Timer? _debounceTimer;
  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    // تحديث دوري تلقائي للمتصلين بشكل متغير كل 25 ثانية عندما لا يكون هناك بحث نشط
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      if (mounted && _searchController.text.trim().isEmpty) {
        _loadUsers(silent: true);
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _autoRefreshTimer?.cancel();
    // يُغلق مع الشاشة، فيتحرّر تجمّع الاتصالات كله دفعة واحدة.
    _directoryClient.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        _loadUsers();
      }
    });
  }

  Future<void> _loadUsers({
    bool silent = false,
    bool openSingleMatch = false,
  }) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _hasError = false;
      });
      Accessibility.announce(
        context,
        AppStrings.of(context).text('جارٍ تحميل المستخدمين المتصلين.'),
      );
    }
    final query = _searchController.text.trim();
    try {
      final client = _directoryClient;
      List<DirectoryUser> results;
      if (query.isEmpty) {
        // جلب جميع المتصلين حالياً
        results = await client.online();
      } else {
        // بحث احترافي: البحث في المتصلين أولاً، ثم البحث العام في الدليل لإظهار جميع المطابقات
        final onlineResults = await client.online(query: query);
        final combined = List<DirectoryUser>.of(onlineResults);
        try {
          final searchResults = await client.search(query);
          final seenIds = combined.map((u) => u.id).toSet();
          for (final user in searchResults) {
            if (seenIds.add(user.id)) {
              combined.add(user);
            }
          }
        } catch (_) {}
        results = combined;
      }
      if (!mounted) return;
      final unique = _uniqueUsers(results);
      setState(() {
        _users = unique;
        _hasError = false;
      });
      // **الفتح المباشر عند طلب صريح فقط.** هذه الشاشة تُصفّي القائمة مع كل
      // حرف (بتأخير ٣٥٠ms)، فلو فُتح تلقائياً داخل التصفية لَخُطف المستخدم إلى
      // ملف شخصي في منتصف الكتابة. لذلك لا يُفتح إلا بضغط «بحث» أو مفتاح البحث،
      // وعندها فقط إن كانت المطابقة واحدة بلا لبس.
      if (openSingleMatch && query.isNotEmpty && unique.length == 1) {
        final only = unique.single;
        Accessibility.announce(
          context,
          AppStrings.of(context).text('جارٍ فتح ملف {name} الشخصي.', {
            'name': only.displayName,
          }),
        );
        await context.push(
          AppRoutes.userProfile(only.id, returnTo: AppRoutes.onlineUsers),
        );
        if (mounted) _searchFocusNode.requestFocus();
        return;
      }
      if (!silent) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text(
            'المستخدمون المتصلون: {count}',
            {'count': _users.length},
          ),
        );
      }
    } on StateError {
      if (!mounted) return;
      setState(() => _hasError = true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _hasError = true);
    } finally {
      if (mounted && !silent) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return GamePlanetScaffold(
      title: s.text('المستخدمون المتصلون'),
      showBackButton: true,
      body: RefreshIndicator(
        onRefresh: () => _loadUsers(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              textInputAction: TextInputAction.search,
              onChanged: _onSearchChanged,
              // الطلب الصريح وحده يفتح المطابقة الوحيدة مباشرة (لا التصفية الحيّة).
              onSubmitted: (_) => _loadUsers(openSingleMatch: true),
              decoration: InputDecoration(
                labelText: s.text('البحث عن مستخدم'),
                hintText: s.text('اكتب الاسم الظاهر أو المعرّف'),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: s.text('مسح'),
                        onPressed: () {
                          _searchController.clear();
                          _loadUsers();
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : IconButton(
                        tooltip: s.text('بحث'),
                        onPressed: () => _loadUsers(openSingleMatch: true),
                        icon: const Icon(Icons.search),
                      ),
              ),
            ),
            const SizedBox(height: 14),
            Semantics(
              liveRegion: true,
              child: Text(
                s.text('المستخدمون المتصلون: {count}', {
                  'count': _users.length,
                }),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            if (_loading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Semantics(
                  label: s.text('جارٍ تحميل المستخدمين المتصلين.'),
                  liveRegion: true,
                  child: const Center(child: CircularProgressIndicator()),
                ),
              )
            else if (_hasError)
              _DirectoryError(onRetry: () => _loadUsers())
            else if (_users.isEmpty)
              Semantics(
                liveRegion: true,
                child: GpEmptyState(
                  icon: Icons.people_outline,
                  title: s.text('لا يوجد مستخدمون متصلون مطابقون حالياً.'),
                ),
              )
            else
              ..._users.map(
                (user) => Card(
                  child: Semantics(
                    container: true,
                    label: _userDescription(context, user),
                    button: true,
                    excludeSemantics: true,
                    child: ListTile(
                      title: Text(user.displayName),
                      subtitle: Text(_userDescription(context, user)),
                      trailing: const ExcludeSemantics(
                        child: Icon(Icons.chevron_right),
                      ),
                      // الضغط على أي مستخدم يدخل مباشرة إلى ملفه الشخصي الشامل
                      onTap: () async {
                        await context.push(
                          AppRoutes.userProfile(
                            user.id,
                            returnTo: AppRoutes.onlineUsers,
                          ),
                        );
                        if (mounted) _searchFocusNode.requestFocus();
                      },
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// وصف المستخدم لـ`Semantics` والـ`subtitle`.
  ///
  /// **والمصدر واحد لا نسخة ثالثة.**
  ///
  /// كان هنا تبديل على نوع الغرفة مكتوباً بيده:
  /// `'goalball'` · `'ninetyNine'` · `'voiceTable'` ثم `_ =>` عامّ. فبقي
  /// **غير مذكور فيه أي لعبة مستوردة** — فصديق داخل «جزيرة الظلام» كان
  /// يُوصف «في غرفة دردشة»، **وهو اسم لعبة خاطئ** لا مجرد إبهام: اللاعب
  /// يسمع أنه في دردشة صوتية فيظن أن الصديق غير مشغول بلعبة.
  ///
  /// **والأسوأ من النص الخاطئ أن التبديل يُنسخ.** شاشة الأصدقاء المتصلين
  /// وورقة الدعوة أُصلحتا مرةً إلى مصدر واحد (`friendRoomStatus`)، وهذه
  /// الشاشة **بقيت نسخة ثالثة** لم يمسّها الإصلاح — لأن عقد «مصدر واحد»
  /// كان يحرس الملفين المعروفين لا كل موضع.
  ///
  /// **والاسم لا يُمرَّر للمصدر الواحد** لأن هذه القائمة تعرضه في `title`
  /// مستقلاً؛ فلو مرّرناه لتكرّر في `Semantics` مرتين.
  String _userDescription(BuildContext context, DirectoryUser user) {
    final handle = user.handle.isEmpty ? '' : '@${user.handle}. ';
    return '${user.displayName}. $handle${_roomPhrase(context, user)}';
  }

  /// العبارة وحدها بلا اسم — والمصدر الواحد يبني «{name} متصل في …»، فنُعطيه
  /// اسماً فارغاً ونجرّد المسافة والبادئة الناتجة، بدل كتابة العبارة مرة ثانية.
  String _roomPhrase(BuildContext context, DirectoryUser user) => friendRoomStatus(
    strings: AppStrings.of(context),
    languageCode: Localizations.localeOf(context).languageCode,
    displayName: '',
    room: user.room,
  ).replaceFirst(RegExp(r'^\s*متصل\s+'), '');

  List<DirectoryUser> _uniqueUsers(Iterable<DirectoryUser> users) {
    final unique = <String, DirectoryUser>{};
    for (final user in users) {
      unique.putIfAbsent(user.id, () => user);
    }
    return unique.values.toList(growable: false);
  }
}

class _DirectoryError extends StatelessWidget {
  const _DirectoryError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.of(context)
              .text('تعذر تحميل المستخدمين المتصلين. حاول مرة أخرى.'),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: onRetry,
          child: Text(AppStrings.of(context).text('إعادة المحاولة')),
        ),
      ],
    ),
  );
}
