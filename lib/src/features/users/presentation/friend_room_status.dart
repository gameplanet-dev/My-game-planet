import '../../../core/l10n/app_strings.dart';
import '../../../shared/models/game_definition.dart';
import '../data/user_directory_client.dart';

/// صياغة «أين يقف صديقي الآن» — **مصدر واحد** لا نسختان.
///
/// **لماذا ملف مستقلّ؟** لأن العطل الذي شكا منه المستخدم («خاصة بلا اسم، وعامة
/// باسم») وُجد في **موضعين** ينسخان المنطق نفسه: شاشة الأصدقاء المتصلين، وورقة
/// دعوة الأصدقاء داخل تفاصيل الغرفة. وأي إصلاح في أحدهما كان يترك الآخر قديماً،
/// وهو ما حدث فعلاً: كُتب الإصلاح في ملف وتُركت النسخة الأخرى على حالها. فجُمع
/// المنطق هنا ليكون تعديله واحداً بالضرورة.
///
/// **السياسة المُطبَّقة:**
///
/// * **الغرفة العامة** ← تُسمّى بنوعها صراحةً: «أحمد متصل في غرفة حجر ورقة مقص
///   عامة». النوع ليس سرّاً، والباب مفتوح لكل أحد.
/// * **الغرفة الخاصة** ← تُسمّى بنوعها **وطريقة دخولها** لا باسمها:
///   «أحمد متصل في غرفة حجر ورقة مقص خاصة بالاستئذان»، أو «…خاصة بكلمة مرور».
///   **والاسم لا يظهر عمداً** — التفصيل في `publicRoomSummary` بالخادم: اسم
///   الغرفة الخاصة قد يكون اسم صاحبها أو موضوعاً يكشف علاقة، وهو لا يُرسل إلى
///   العميل أصلاً. والنوع وحده **بمستوى النوع لا الهوية**: «ورقة مقص» تصف كل
///   غرف ذلك النوع ولا تدلّ على غرفة بعينها.
/// * **لا غرفة** ← «أحمد متصل في الرئيسية».
String friendRoomStatus({
  required AppStrings strings,
  required String languageCode,
  required String displayName,
  required OnlineRoomSummary? room,
}) {
  final visibility = room?.visibility;
  if (visibility == OnlineRoomVisibility.private) {
    final game = _gameTitle(languageCode, room?.type);
    // بلا نوع معروف لا نخترع اسماً: نبقى على الصيغة الآمنة العامة.
    if (game == null) {
      return strings.text('{name} متصل في غرفة خاصة', {'name': displayName});
    }
    // الغياب يعني «استئذان» — وهو الافتراضي في النموذج، فالتوافق مع خادم
    // لم يُحدَّث بعد لا يُنتج نصاً خاطئاً.
    final byPassword = room?.accessMode == OnlineRoomAccessMode.password;
    return strings.text(
      byPassword
          ? '{name} متصل في غرفة {game} خاصة بكلمة مرور'
          : '{name} متصل في غرفة {game} خاصة بالاستئذان',
      {'name': displayName, 'game': game},
    );
  }
  if (visibility == OnlineRoomVisibility.public) {
    final game = _gameTitle(languageCode, room?.type);
    if (game == null) {
      // غرفة عامة بنوع لا يعرفه العميل (لعبة أحدث من التطبيق): لا نسمّيها
      // باسم خاطئ، ونكتفي بأنها عامة.
      return strings.text('{name} متصل في غرفة عامة', {'name': displayName});
    }
    return strings.text('{name} متصل في غرفة {game} عامة', {
      'name': displayName,
      'game': game,
    });
  }
  return strings.text('{name} متصل في الرئيسية', {'name': displayName});
}

/// نوع الطاولة كما يُعرض للاعب بلغته، أو `null` إن كان النوع مجهولاً.
///
/// **لا تبديل على أسماء الألعاب هنا.** كان في الموضعين السابقين `'goalball'`
/// و`'ninetyNine'` مكتوبين صراحةً، وكلاهما **حالة ميتة** لأن معجم `gameCatalog`
/// يحمل الأنواع بمعرّفاتها وبأسماء أنواعها، فالقراءة أدناه تلتقطها. والأخطر
/// أنها كانت **قدوة تُنسخ**: كاتب لعبة جديدة يضيف `'myGame' =>` فيعود العطل.
String? _gameTitle(String languageCode, String? type) {
  if (type == null || type.isEmpty) return null;
  final game = gameCatalog
      .where((g) => g.roomType?.name == type || g.id == type)
      .firstOrNull;
  return game?.titleFor(languageCode);
}
