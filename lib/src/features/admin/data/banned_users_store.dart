import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../shared/models/app_user.dart';
import '../../auth/data/user_profile_repository.dart';
import 'banned_users_codec.dart';

export 'banned_users_codec.dart' show BannedUserRecord;

/// **موضع واحد لحالة الحظر في واجهة الإدارة.**
///
/// كان في الشاشتين مصدران مختلفان لنفس المفهوم، وأحدهما لا يُحمَّل ولا يُحفظ:
/// - `admin_center_screen`: معرّفات محفوظة في `SharedPreferences` — تبقى بعد
///   إعادة التشغيل.
/// - `admin_users_screen`: قائمة في الذاكرة وحدها (`build() => []`) بلا تحميل
///   ولا حفظ ⇒ شاشة **«قائمة المستخدمين المحظورين»** تقول **«لا يوجد مستخدمون
///   محظورون حالياً.»** في **كل** تشغيل ولو كان هناك محظورون، وتُفرغ نفسها عند
///   الخروج، وتخالف شاشة مركز الإدارة. وهذا ليس نقصاً في العرض بل **إفادة كاذبة
///   عن حالة المنصة**.
///
/// فجُمعا هنا في موضع واحد يُحمَّل ويُحفظ، وتقرأ منه الشاشتان فتتّفقان.
///
/// **وحدّ «محلي على جهاز المسؤول» أُغلق:** كان هذا السجلّ محلياً، فمسؤول على
/// جهاز آخر يرى قائمة فارغة. والآن يُضاف إليه `isBanned` من وثيقة المستخدم —
/// يكتبه الخادم عند الحظر وفكّه — فيقرأه كل مسؤول على كل جهاز. انظر
/// `serverBannedUserIdsProvider` أدناه: المحلي يبقى للأسماء وللعمل بلا شبكة،
/// والخادمي هو الحقيقة المشتركة.
///
/// ومنطق الترميز والترقية في `banned_users_codec.dart` — **خالص بلا Flutter**
/// ليُختبر بـ`dart run` (انظر `tool/banned_users_codec_check.dart`).
class BannedUsersNotifier extends Notifier<List<BannedUserRecord>> {
  static const _recordsKey = 'admin_banned_users_v2';

  /// مفتاح الإصدار السابق (معرّفات بلا أسماء) — يُقرأ مرة للترقية فلا يفقد
  /// مسؤولٌ قائمته القائمة عند التحديث.
  static const _legacyIdsKey = 'admin_banned_user_ids';

  @override
  List<BannedUserRecord> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    state = decodeBannedRecords(
      recordsJson: preferences.getString(_recordsKey),
      legacyIds: preferences.getStringList(_legacyIdsKey),
    );
  }

  bool isBanned(String userId) => state.any((record) => record.id == userId);

  Future<void> ban(String userId, String displayName) async {
    final id = userId.trim();
    if (id.isEmpty) {
      return;
    }
    final label = displayName.trim();
    state = [
      ...state.where((record) => record.id != id),
      BannedUserRecord(
        id: id,
        displayName: label.isEmpty ? id : label,
      ),
    ];
    await _persist();
  }

  Future<void> unban(String userId) async {
    state = state.where((record) => record.id != userId.trim()).toList();
    await _persist();
  }

  Future<void> _persist() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_recordsKey, encodeBannedRecords(state));
    // المفتاح القديم يُكتب أيضاً، فلو رجع إصدار أقدم لا يجد قائمة فارغة.
    await preferences.setStringList(
      _legacyIdsKey,
      state.map((record) => record.id).toList(),
    );
  }
}

final bannedUsersProvider =
    NotifierProvider<BannedUsersNotifier, List<BannedUserRecord>>(
  BannedUsersNotifier.new,
);

/// المحظورون حسب **الخادم** — يُقرأ من `isBanned` في وثائق المستخدمين.
///
/// **وهذا هو نصف الحل الذي كان ناقصاً:** كان الحظر يعيش في
/// `SharedPreferences` على جهاز المسؤول وحده، ووثيقة المستخدم لا تحمل أثراً.
/// فأثر ذلك ثلاثة أعطال:
///
/// 1. مسؤول على جهاز ثانٍ يرى محظوراً سابقاً **غير محظور**، فيضغط الزر
///    فيرسل أمر حظر ثانٍ أو — الأسوأ — «فك حظر» عن شخص محظور فعلاً فيظن أنه
///    حرّره.
/// 2. إعادة تثبيت التطبيق أو مسح بياناته تمسح القائمة، فيظهر المحظورون
///    جميعاً غير محظورين بلا أن يتغيّر شيء على الخادم.
/// 3. لا قائمة واحدة يمكن الاعتماد عليها في أي حكم إداري.
///
/// **والحقل يكتبه الخادم وحده** (`handleModerateUser` في الـWorker عبر Admin
/// SDK الذي يتجاوز القواعد)، فلا يستطيع عميل مُعدَّل أن يمحو حظره.
final serverBannedUserIdsProvider = Provider<Set<String>>((ref) {
  final users = ref.watch(allUsersProvider).value ?? const <AppUser>[];
  return <String>{
    for (final user in users)
      if (user.isBanned) user.id,
  };
});

/// مجموعة المعرّفات، لفحص سريع في القوائم.
///
/// **اتحاد لا اختيار:** المحلي يغطّي ما فعله هذا الجهاز ويعمل بلا شبكة (ومعه
/// الأسماء)، والخادمي يغطّي ما فعله غيرنا ويبقى بعد إعادة التثبيت. ولو أخذنا
/// أحدهما وحده لضاع نصف الحقيقة — وكلاهما «صحيح» من زاويته.
final bannedUserIdsProvider = Provider<Set<String>>((ref) {
  final local = ref.watch(bannedUsersProvider).map((record) => record.id);
  final server = ref.watch(serverBannedUserIdsProvider);
  return <String>{...local, ...server};
});
