import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../data/user_directory_client.dart';

class FindUsersScreen extends StatefulWidget {
  const FindUsersScreen({super.key});

  @override
  State<FindUsersScreen> createState() => _FindUsersScreenState();
}

class _FindUsersScreenState extends State<FindUsersScreen> {
  final _controller = TextEditingController();
  final _searchFocusNode = FocusNode(debugLabel: 'find-users-search');
  // عميل واحد للشاشة، لا عميل لكل بحث: `UserDirectoryClient()` ينشئ
  // `http.Client()` جديداً ولا يُغلقه أحد، فكان كل ضغطة «بحث» تسرّب اتصالاً.
  final _directory = UserDirectoryClient();
  List<DirectoryUser> _results = const [];
  bool _loading = false;
  String? _message;

  @override
  void dispose() {
    _controller.dispose();
    _searchFocusNode.dispose();
    _directory.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.runes.length < 2) {
      setState(() => _message = 'اكتب حرفين على الأقل للبحث عن مستخدم.');
      Accessibility.announce(
        context,
        AppStrings.of(context).text('اكتب حرفين على الأقل للبحث عن مستخدم.'),
      );
      _searchFocusNode.requestFocus();
      return;
    }
    setState(() {
      _loading = true;
      _message = null;
    });
    Accessibility.announce(
      context,
      AppStrings.of(context).text('جارٍ البحث عن المستخدمين.'),
    );
    try {
      final results = await _directory.search(query);
      if (!mounted) return;
      // **قرار الانتقال الآلي.** مطابقة واحدة لا تحتاج قائمة: عرض عنصر وحيد
      // على قارئ الشاشة يعني إعلاناً ثم تنقّلاً ثم نقرة إضافية بلا أي قرار.
      // ومطابقة معرّف تامة واحدة تُغني عن القائمة أيضاً لأن دلالتها قاطعة.
      // وما عدا ذلك قائمة — لأن الترجيح بين الأسماء قرار المستخدم لا التطبيق.
      final exactHandle = results.where(
        (item) => item.handle.toLowerCase() == query.toLowerCase(),
      );
      final DirectoryUser? directTarget = results.length == 1
          ? results.single
          : (exactHandle.length == 1 ? exactHandle.single : null);
      if (directTarget != null) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text('جارٍ فتح ملف {name} الشخصي.', {
            'name': directTarget.displayName,
          }),
        );
        await context.push(
          AppRoutes.userProfile(directTarget.id, returnTo: AppRoutes.findUsers),
        );
        if (mounted) _searchFocusNode.requestFocus();
        return;
      }
      setState(() {
        _results = results;
        _message = results.isEmpty
            ? 'لا يوجد مستخدم مطابق للاسم أو المعرّف الذي أدخلته.'
            : 'اختر مستخدماً من النتائج لفتح ملفه الشخصي.';
      });
    } on StateError {
      if (!mounted) return;
      setState(
        () => _message = 'تعذر البحث عن المستخدم حالياً. حاول مرة أخرى.',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return GamePlanetScaffold(
      title: s.text('إضافة صديق'),
      showBackButton: true,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 12),
          Text(s.text('اكتب معرّف المستخدم أو اسمه الظاهر ثم اضغط بحث.')),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            focusNode: _searchFocusNode,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              labelText: s.text('البحث عن مستخدم'),
              hintText: s.text('اكتب الاسم الظاهر أو المعرّف'),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _loading ? null : _search,
            icon: const Icon(Icons.search),
            label: Text(s.text('بحث')),
          ),
          if (_loading)
            Semantics(
              liveRegion: true,
              label: s.text('جارٍ البحث عن المستخدمين.'),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          if (_message != null) ...[
            const SizedBox(height: 18),
            Semantics(liveRegion: true, child: Text(s.text(_message!))),
          ],
          const SizedBox(height: 10),
          ..._results.map(
            (user) => Card(
              child: Semantics(
                label:
                    '${user.displayName}. @${user.handle}. ${s.text('فتح الملف الشخصي')}',
                button: true,
                child: ListTile(
                  title: Text(user.displayName),
                  subtitle: Text('@${user.handle}'),
                  trailing: const ExcludeSemantics(
                    child: Icon(Icons.person_outline),
                  ),
                  onTap: () => context.push(
                    AppRoutes.userProfile(
                      user.id,
                      returnTo: AppRoutes.findUsers,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
