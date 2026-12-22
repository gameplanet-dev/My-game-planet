import 'package:shared_preferences/shared_preferences.dart';

/// يحتفظ بآخر واجهة داخلية للمستخدم المسجل حتى يعود إليها بعد إيقاف Android
/// للعملية. لا تحفظ مسارات الدخول أو شاشة البداية كي لا تلتف على المصادقة.
class LastRouteMemory {
  static const _key = 'last_authenticated_route';
  static SharedPreferences? _cachedPrefs;

  Future<SharedPreferences> _prefs() async {
    return _cachedPrefs ??= await SharedPreferences.getInstance();
  }

  Future<void> save(String location) async {
    if (!_isRestorable(location)) {
      return;
    }
    // منع حفظ مسارات تحتوي returnTo مسموم
    final uri = Uri.tryParse(location);
    if (uri != null && uri.queryParameters.containsKey('returnTo')) {
      final rt = uri.queryParameters['returnTo']!;
      if (rt.isNotEmpty && !_isRestorable(rt)) return;
    }
    final preferences = await _prefs();
    await preferences.setString(_key, location);
  }

  Future<String?> load() async {
    final preferences = await _prefs();
    final location = preferences.getString(_key);
    return location != null && _isRestorable(location) ? location : null;
  }

  Future<void> clear() async {
    final preferences = await _prefs();
    await preferences.remove(_key);
  }

  bool _isRestorable(String location) {
    if (location.isEmpty) return false;
    final uri = Uri.tryParse(location);
    if (uri == null) return false;
    final path = uri.path;
    return path == '/home' ||
        path == '/profile' ||
        path == '/profile/edit' ||
        path.startsWith('/friends') ||
        path.startsWith('/messages') ||
        path.startsWith('/players/') ||
        path.startsWith('/rooms') ||
        path.startsWith('/games') ||
        path.startsWith('/settings') ||
        path == '/support' ||
        path == '/support/create' ||
        path.startsWith('/support/tickets/');
  }
}
