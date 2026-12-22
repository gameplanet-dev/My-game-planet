import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:audio_session/audio_session.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/account/account_deletion_client.dart';
import '../../../core/accessibility/accessibility.dart';
import '../../../core/audio/ambient_sound_service.dart';
import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/audio/system_audio_service.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/notifications/gameplanet_notification_service.dart';
import '../../../core/permissions/app_permissions_service.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/last_route_memory.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/theme/gameplanet_theme.dart';
import '../../../core/theme/gameplanet_tokens.dart';
import '../../../core/voice/agora_voice_service.dart';
import '../../../shared/models/app_settings.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../auth/application/session_controller.dart';
import '../../rooms/application/voice_room_controller.dart';
import '../../auth/data/firebase_auth_service.dart';
import '../application/settings_controller.dart';
import '../../../core/accessibility/modal_accessibility.dart';

/// شاشة الإعدادات.
///
/// **لماذا لا [TabBar] أفقي؟** كان عرض علامات التبويب الخمس متجاورة يعني شريطاً
/// مضغوطاً نصّه مقصوص على الشاشات الصغيرة، وقارئ الشاشة يمرّ على الخمسة كلها
/// قبل أن يصل إلى أي إعداد. الآن تظهر **تبويبة واحدة** — «عام» افتراضياً —
/// والضغط عليها يفتح نافذة اختيار تحمل كل التبويبات بأسمائها وأيقوناتها.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  /// مفاتيح التبويبات بترتيبها. النص العربي هو مفتاح الترجمة نفسه.
  static const List<String> _tabLabels = <String>[
    'عام',
    'مستويات الصوت',
    'الدردشة الصوتية',
    'الخصوصية',
    'الحساب',
    'إمكانية الوصول',
  ];

  static const List<IconData> _tabIcons = <IconData>[
    Icons.tune,
    Icons.volume_up_outlined,
    Icons.mic_none_outlined,
    Icons.lock_outline,
    Icons.person_outline,
    Icons.accessibility_new_outlined,
  ];

  /// **الفهرس الحالي للتبويب** — يبدأ من الصفر حيث يعرض الإعدادات العامة.
  int _index = 0;

  Widget _bodyFor(int index) => switch (index) {
        0 => const _GeneralSettings(),
        1 => const _AudioSettings(),
        2 => const _VoiceSettings(),
        3 => const _PrivacySettings(),
        4 => const _AccountSettings(),
        _ => const _AccessibilitySettings(),
      };

  Future<void> _openTabPicker() async {
    final strings = AppStrings.of(context);
    final selected = await showGamePlanetDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _SettingsTabPicker(
        currentIndex: _index,
        labels: [for (final key in _tabLabels) strings.text(key)],
        icons: _tabIcons,
      ),
    );
    if (selected == null || !mounted) return;
    setState(() => _index = selected);
    // **الإعلان إلزامي:** اللاعب الأعمى لا يرى تغيّر المحتوى، والنافذة أُغلقت
    // فلم يعد لها ما تنطق. بلا هذا الإعلان يضغط ويظنّ أن لا شيء حدث.
    Accessibility.announce(
      context,
      strings.text('التبويب: {tab}.', {
        'tab': strings.text(_tabLabels[selected]),
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return GamePlanetScaffold(
      title: strings.text('الإعدادات'),
      showBackButton: true,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
            child: Card(
              child: ListTile(
                leading: ExcludeSemantics(child: Icon(_tabIcons[_index])),
                title: Text(strings.text('التبويب الحالي')),
                subtitle: Text(strings.text(_tabLabels[_index])),
                trailing: const ExcludeSemantics(
                  child: Icon(Icons.expand_more),
                ),
                onTap: _openTabPicker,
              ),
            ),
          ),
          Expanded(child: _bodyFor(_index)),
        ],
      ),
    );
  }
}

/// نافذة اختيار التبويب.
///
/// الاحتراف هنا ليس زخرفة: عنوان واضح، وأيقونة لكل تبويب، وعلامة صحّ على
/// المحدَّد، وزرّ إغلاق. والمحدَّد يُعلَن **بالنصّ** لا بالأيقونة وحدها، لأن
/// اللون وعلامة الصحّ لا يصلان إلى قارئ الشاشة.
class _SettingsTabPicker extends StatelessWidget {
  const _SettingsTabPicker({
    required this.currentIndex,
    required this.labels,
    required this.icons,
  });

  final int currentIndex;
  final List<String> labels;
  final List<IconData> icons;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.text('اختر تبويباً'),
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: strings.text('إغلاق'),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 6),
                itemCount: labels.length,
                itemBuilder: (context, index) {
                  final isCurrent = index == currentIndex;
                  return ListTile(
                    leading: ExcludeSemantics(child: Icon(icons[index])),
                    // **المحدَّد يُقال بالكلام.** علامة الصحّ وحدها لا تُنطق.
                    title: Text(
                      isCurrent
                          ? '${labels[index]}. ${strings.text('المحدَّد حالياً')}'
                          : labels[index],
                    ),
                    trailing: isCurrent
                        ? const ExcludeSemantics(child: Icon(Icons.check))
                        : null,
                    selected: isCurrent,
                    onTap: () => Navigator.of(context).pop(index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// معاينة مصغّرة لألوان الوضع، تُعرض بجانب خيار المظهر.
///
/// زخرفية بالكامل: [RadioListTile] نفسه يعلن اسم الوضع وحالته المختارة،
/// فلو نُطقت هذه المعاينة أيضاً لسمع المستخدم الخيار مرتين.
class _AppearanceSwatch extends StatelessWidget {
  const _AppearanceSwatch({
    required this.background,
    required this.panel,
    required this.accent,
    this.panelBorder,
  });

  final Color background;
  final Color panel;
  final Color accent;

  /// حدّ حول كتل «اللوحة» داخل المصغّرة.
  ///
  /// نحتاجه في التباين العالي وحده: هناك الصفحة واللوحة **بنفس الأسود**،
  /// فكتل المصغّرة تختفي تماماً ولا تشرح شيئاً. إظهارها بحدّ ساطع يجعل
  /// المصغّرة صادقة: هذا الوضع يفصل بالحدّ لا باللون.
  final Color? panelBorder;

  @override
  Widget build(BuildContext context) {
    final outline = panelBorder == null
        ? null
        : Border.all(color: panelBorder!);
    return ExcludeSemantics(
      child: Container(
        width: 44,
        height: 44,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: background,
          borderRadius: GpRadius.rSm,
          border: Border.all(color: context.gp.hairlineStrong),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(3),
                border: outline,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: panel,
                    shape: BoxShape.circle,
                    border: outline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(3),
                  border: outline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GeneralSettings extends ConsumerStatefulWidget {
  const _GeneralSettings();
  @override
  ConsumerState<_GeneralSettings> createState() => _GeneralSettingsState();
}

class _GeneralSettingsState extends ConsumerState<_GeneralSettings> {
  Future<void> _setPushNotifications(bool enabled) async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;
    final settings = ref.read(settingsControllerProvider);
    final notifications = ref.read(gamePlanetNotificationServiceProvider);
    if (!enabled) {
      await notifications.disable();
      if (!mounted) return;
      ref
          .read(settingsControllerProvider.notifier)
          .update(settings.copyWith(allowPushNotifications: false));
      Accessibility.announce(
        context,
        AppStrings.of(context).text('تم إيقاف إشعارات الهاتف.'),
      );
      return;
    }
    final result = await notifications.requestAndRegister(
      userId: user.id,
      language: settings.language,
    );
    if (!mounted || result == NotificationRegistrationResult.cancelled) return;
    final shouldRemainEnabled =
        result == NotificationRegistrationResult.enabled;
    ref
        .read(settingsControllerProvider.notifier)
        .update(settings.copyWith(allowPushNotifications: shouldRemainEnabled));
    Accessibility.announce(
      context,
      _notificationResultMessage(context, result),
    );
    if (result == NotificationRegistrationResult.permissionDenied) {
      await openAppSettings();
    }
  }

  String _notificationResultMessage(
    BuildContext context,
    NotificationRegistrationResult result,
  ) {
    final s = AppStrings.of(context);
    return switch (result) {
      NotificationRegistrationResult.enabled => s.text(
        'تم تفعيل إشعارات الهاتف وتسجيل هذا الجهاز.',
      ),
      NotificationRegistrationResult.permissionDenied => s.text(
        'إذن إشعارات Android غير مفعّل. فعّل الإشعارات من إعدادات النظام ثم أعد المحاولة.',
      ),
      NotificationRegistrationResult.tokenUnavailable => s.text(
        'تعذر الحصول على رمز إشعارات هذا الجهاز. تحقق من إعداد Firebase ثم أعد المحاولة.',
      ),
      NotificationRegistrationResult.unauthenticated => s.text(
        'انتهت جلسة الدخول. سجّل الدخول مجدداً ثم فعّل الإشعارات.',
      ),
      NotificationRegistrationResult.serverUnavailable => s.text(
        'تم تفعيل إذن Android، لكن تعذر تسجيل الجهاز بالخادم. تحقق من نشر Worker وإعدادات Firebase ثم أعد المحاولة.',
      ),
      NotificationRegistrationResult.cancelled => s.text(
        'تم إلغاء طلب الإشعارات السابق.',
      ),
    };
  }

  Future<void> _setBackgroundWork(bool enabled) async {
    final settings = ref.read(settingsControllerProvider);
    if (!enabled) {
      ref
          .read(settingsControllerProvider.notifier)
          .update(settings.copyWith(allowBackgroundWork: false));
      await ref
          .read(voiceRoomControllerProvider.notifier)
          .setBackgroundWorkEnabled(false, language: settings.language);
      return;
    }
    final status = await ref
        .read(appPermissionsServiceProvider)
        .requestBackgroundWorkPermission();
    if (!mounted) {
      return;
    }
    final granted = status == PermissionStatus.granted;
    final announcement = granted
        ? AppStrings.of(context).text('تم السماح للتطبيق بالعمل في الخلفية.')
        : AppStrings.of(context).text('لم يمنح النظام إذن العمل في الخلفية.');
    ref
        .read(settingsControllerProvider.notifier)
        .update(settings.copyWith(allowBackgroundWork: granted));
    await ref
        .read(voiceRoomControllerProvider.notifier)
        .setBackgroundWorkEnabled(granted, language: settings.language);
    if (!mounted) return;
    Accessibility.announce(context, announcement);
    if (!granted && status == PermissionStatus.permanentlyDenied) {
      await openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);
    final s = AppStrings.of(context);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.language_outlined),
            title: Text(s.text('لغة التطبيق')),
            subtitle: Text(
              s.text('يتغير التطبيق وقارئ الشاشة إلى اللغة المختارة.'),
            ),
            trailing: Text(_languageLabel(context, settings.language)),
            onTap: () => _chooseLanguage(context, ref, settings),
          ),
        ),
        Card(
          child: SwitchListTile(
            title: Text(s.text('السماح بالعمل في الخلفية')),
            subtitle: Text(
              s.text(
                'يسمح باستمرار المحادثة الصوتية النشطة عند الانتقال إلى تطبيق آخر. لا يعمل هذا الخيار من دون دخولك فعلياً إلى محادثة صوتية.',
              ),
            ),
            value: settings.allowBackgroundWork,
            onChanged: _setBackgroundWork,
          ),
        ),
        Card(
          child: SwitchListTile(
            title: Text(s.text('إشعارات الهاتف')),
            subtitle: Text(
              s.text(
                'يسمح بإظهار الرسائل الخاصة ودعوات الغرف في شريط إشعارات الهاتف حتى عند استخدام تطبيق آخر.',
              ),
            ),
            value: settings.allowPushNotifications,
            onChanged: _setPushNotifications,
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(s.text('مظهر التطبيق')),
            subtitle: Text(
              '${s.text('اختر مظهرك المفضل. الوضع الافتراضي داكن.')}\n'
              '${s.text('الحالي:')} ${switch (settings.appearance) {
                AppAppearance.dark => s.text('الوضع الداكن الافتراضي'),
                AppAppearance.light => s.text('الوضع الفاتح'),
                AppAppearance.highContrast => s.text('عالي التباين الفاتح'),
              }}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final selected = await showGamePlanetDialog<AppAppearance>(
                context: context,
                barrierDismissible: false,
                builder: (dialogContext) => SimpleDialog(
                  title: Text(s.text('مظهر التطبيق')),
                  children: [
                    // ignore: deprecated_member_use
                    RadioListTile<AppAppearance>(
                      value: AppAppearance.dark,
                      // ignore: deprecated_member_use
                      groupValue: settings.appearance,
                      title: Text(s.text('الوضع الداكن الافتراضي')),
                      secondary: const _AppearanceSwatch(
                        background: GamePlanetColors.midnight,
                        panel: GamePlanetColors.deepSpace,
                        accent: GamePlanetColors.gold,
                      ),
                      // ignore: deprecated_member_use
                      onChanged: (val) => Navigator.of(dialogContext).pop(val),
                    ),
                    // ignore: deprecated_member_use
                    RadioListTile<AppAppearance>(
                      value: AppAppearance.light,
                      // ignore: deprecated_member_use
                      groupValue: settings.appearance,
                      title: Text(s.text('الوضع الفاتح')),
                      secondary: const _AppearanceSwatch(
                        background: GamePlanetColors.cloud,
                        panel: GamePlanetColors.skySurface,
                        accent: Color(0xFF855800),
                      ),
                      // ignore: deprecated_member_use
                      onChanged: (val) => Navigator.of(dialogContext).pop(val),
                    ),
                    // ignore: deprecated_member_use
                    RadioListTile<AppAppearance>(
                      value: AppAppearance.highContrast,
                      // ignore: deprecated_member_use
                      groupValue: settings.appearance,
                      title: Text(s.text('عالي التباين الفاتح')),
                      subtitle: Text(
                        s.text(
                          'أقل راحة للعين ولكن بتباين عالٍ جداً. '
                          'خيار جيد لضعاف البصر والمكفوفين.',
                        ),
                      ),
                      secondary: const _AppearanceSwatch(
                        background: Color(0xFF000000),
                        panel: Color(0xFF000000),
                        accent: Color(0xFFF6C65D),
                        panelBorder: Color(0xFFE8EDF5),
                      ),
                      // ignore: deprecated_member_use
                      onChanged: (val) => Navigator.of(dialogContext).pop(val),
                    ),
                  ],
                ),
              );

              if (selected != null) {
                ref
                    .read(settingsControllerProvider.notifier)
                    .update(settings.copyWith(appearance: selected));
                if (!context.mounted) return;
                Accessibility.announce(
                  context,
                  switch (selected) {
                    AppAppearance.dark => s.text('تم التبديل للمظهر الداكن.'),
                    AppAppearance.light => s.text('تم التبديل للمظهر الفاتح.'),
                    AppAppearance.highContrast => s.text(
                      'تم التبديل لنمط التباين العالي.',
                    ),
                  },
                );
              }
            },
          ),
        ),
      ],
    );
  }

  String _languageLabel(BuildContext context, AppLanguage language) =>
      switch (language) {
        AppLanguage.arabic => AppStrings.of(context).text('العربية'),
        AppLanguage.english => 'English',
        AppLanguage.french => 'Français',
        AppLanguage.spanish => 'Español',
      };

  Future<void> _chooseLanguage(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) async {
    final selected = await showGamePlanetDialog<AppLanguage>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => SimpleDialog(
        title: Text(AppStrings.of(context).text('اختر لغة التطبيق')),
        children: [
          for (final language in AppLanguage.values)
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(language),
              child: Text(_languageLabel(context, language)),
            ),
        ],
      ),
    );
    if (selected == null) {
      return;
    }
    ref.read(settingsControllerProvider.notifier).selectLanguage(selected);
    if (!context.mounted) {
      return;
    }
    Accessibility.announce(
      context,
      AppStrings.of(context).text('تم تغيير لغة التطبيق إلى {language}.', {
        'language': _languageLabel(context, selected),
      }),
    );
  }
}

class _AudioSettings extends ConsumerWidget {
  const _AudioSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final strings = AppStrings.of(context);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        _VolumeSetting(
          label: strings.text('مستوى صوت الألعاب'),
          value: settings.gameVolume,
          onChanged: (value) {
            ref
                .read(settingsControllerProvider.notifier)
                .update(settings.copyWith(gameVolume: value));
            ref.read(audioFeedbackProvider).updateGameVolume(value);
            ref.read(systemAudioServiceProvider).setMediaVolume(value);
          },
        ),
        const SizedBox(height: 16),
        _VolumeSetting(
          label: strings.text('مستوى صوت المحادثات'),
          value: settings.voiceVolume,
          onChanged: (value) {
            ref
                .read(settingsControllerProvider.notifier)
                .update(settings.copyWith(voiceVolume: value));
            // **ولا يُنادى منه مستوى المؤثرات.** كان يُنادى
            // `updateVoiceVolume` فيخدم الصوت مخدومٌ من منزلق المحادثات، فمن
            // أسكته ليُسكت الآخرين أسكت معه نغمات فقدان الاتصال. وهذا المنزلق
            // الآن لصوت الآخرين وحده (محرّك الصوت الحي).
            ref
                .read(voiceRoomControllerProvider.notifier)
                .setPlaybackVolume(value);
          },
        ),
        const SizedBox(height: 16),
        _VolumeSetting(
          label: strings.text('مستوى أصوات النظام والتنبيهات'),
          value: settings.systemVolume,
          onChanged: (value) {
            ref
                .read(settingsControllerProvider.notifier)
                .update(settings.copyWith(systemVolume: value));
            ref.read(audioFeedbackProvider).updateSystemVolume(value);
          },
        ),
        // **ولماذا مستوى ثالث؟** لأنّ ما يسمعه اللاعب ثلاثة أصناف لا صنفان:
        // صوت الآخرين (المحادثات)، وأصوات الألعاب، **وأصوات المنصّة نفسها**.
        // وكان الصنف الثالث مخفياً داخل منزلق المحادثات، فيسقط معه: نغمة فقدان
        // الاتصال، وطرق الباب، وفتح المايك، ودخول الأعضاء، والرسائل، والصيانة.
        // وأخطرها نغمة فقدان الاتصال: تصل في اللحظة التي لا يستطيع فيها اللاعب
        // الكفيف قراءة الشاشة، وهي التي تُخبره أن شيئاً ما انقطع.
        Padding(
          padding: const EdgeInsets.only(top: 8, right: 4, left: 4),
          child: Text(
            strings.text(
              'مستوى أصوات النظام يضبط ما تسمعه من المنصّة نفسها: تنبيهات فقدان الاتصال واستعادته، وطرق الباب، وفتح المايك وإغلاقه، ودخول الأعضاء وخروجهم، والرسائل. وهو مستقلّ عن مستوى المحادثات، فإسكات الآخرين لا يُسكت تنبيهات الاتصال.',
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),

        // **المؤثرات الصوتية هنا لا في «الدردشة الصوتية».** هي صوت **يسمعه**
        // اللاعب، فموضعها الطبيعي مع مستويات الصوت. أما «الدردشة الصوتية»
        // فمكان إعدادات المايك — ما **يُلتقط** من اللاعب. التقسيم صار على
        // محور «يسمع / يُرسل» بدل أن يكون عشوائياً.
        Card(
          child: ListTile(
            leading: const Icon(Icons.spa_outlined),
            title: Text(strings.text('المؤثرات الصوتية')),
            subtitle: Text(
              settings.ambientSoundEnabled
                  ? _ambientSoundName(strings, settings.ambientSoundType)
                  : strings.text(
                      'أصوات طبيعة هادئة في الخلفية تضفي أجواء مريحة أثناء الدردشة والتصفح.',
                    ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openAmbientSoundSettings(context),
          ),
        ),
      ],
    );
  }

  void _openAmbientSoundSettings(BuildContext context) {
    showGamePlanetDialog<void>(
      context: context,
      barrierDismissible: false,
      useSafeArea: false,
      builder: (context) => const _AmbientSoundSettingsDialog(),
    );
  }

  static String _ambientSoundName(AppStrings strings, AmbientSoundType type) =>
      switch (type) {
        AmbientSoundType.campfire =>
          strings.text('صوت نار وحطب للاسترخاء والراحة'),
        AmbientSoundType.rain => strings.text('صوت مطر هادئ'),
        AmbientSoundType.forest =>
          strings.text('صوت غابة هادئة في الليل مع أصوات الحشرات'),
        AmbientSoundType.village =>
          strings.text('صوت قرية هادئة في النهار مع تغريد الطيور'),
      };
}

/// اختيار جودة المايك على ثلاث درجات.
///
/// **المبدأ:** القرار قرار اللاعب لا قرار البرنامج. الشرح لا يقول «الأفضل»
/// بل يقول ما يكسبه وما يخسره، لأن رفع الجودة يفتح احتمال أن يعيد المايك
/// التقاط صوت قارئ الشاشة — وهو الخطر الذي بُني عليه اختيار الجودة المنخفضة
/// أصلاً. ولهذا السبب نفسه **يُعلَن الخيار الجديد** عند تغييره: اللاعب الأعمى
/// لا يرى تغيّراً بصرياً يؤكّد اختياره.
class _VoiceQualitySetting extends ConsumerWidget {
  const _VoiceQualitySetting({required this.quality});

  final VoiceQuality quality;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.mic_outlined),
        title: Text(strings.text('جودة المايك')),
        subtitle: Text(
          '${strings.text('حدّد جودة الصوت التي يُرسلها مايكك في المحادثات. الحماية من صوت قارئ الشاشة تبقى مفعّلة في الخيارات الثلاثة كلها.')}\n'
          '${strings.text('المختار حالياً:')} ${_qualityLabel(strings, quality)}',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openQualityPicker(context, ref, quality),
      ),
    );
  }

  String _qualityLabel(AppStrings strings, VoiceQuality quality) =>
      switch (quality) {
        VoiceQuality.balanced => strings.text('متوازن'),
        VoiceQuality.high => strings.text('عالٍ'),
        VoiceQuality.maximum => strings.text('أقصى'),
      };

  String _qualityDescription(AppStrings strings, VoiceQuality quality) =>
      switch (quality) {
        VoiceQuality.balanced => strings.text(
            'أدنى استهلاك للبيانات (‎18 كيلوبت/ث‎) وأقوى حماية من صوت قارئ الشاشة. '
                'مناسب للشبكات الضعيفة.'),
        VoiceQuality.high => strings.text(
            'صوت أوضح (‎48 كيلوهرتز‎، ‎96 كيلوبت/ث‎) بجودة قريبة من مكالمات '
                'التطبيقات الكبيرة، مع بقاء الحماية من قارئ الشاشة.'),
        VoiceQuality.maximum => strings.text(
            'أعلى جودة ممكنة (‎48 كيلوهرتز‎، ‎128 كيلوبت/ث‎، ستيريو). تحتاج شبكة '
                'قوية وتستهلك بيانات أكثر.'),
      };

  Future<void> _openQualityPicker(
    BuildContext context,
    WidgetRef ref,
    VoiceQuality current,
  ) async {
    final strings = AppStrings.of(context);
    final selected = await showGamePlanetDialog<VoiceQuality>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => SimpleDialog(
        title: Text(strings.text('اختر جودة المايك')),
        children: [
          for (final option in VoiceQuality.values)
            // ignore: deprecated_member_use
            RadioListTile<VoiceQuality>(
              value: option,
              // ignore: deprecated_member_use
              groupValue: current,
              title: Semantics(
                label: '${_qualityLabel(strings, option)}. '
                    '${_qualityDescription(strings, option)}',
                excludeSemantics: true,
                child: Text(_qualityLabel(strings, option)),
              ),
              subtitle: Text(_qualityDescription(strings, option)),
              // ignore: deprecated_member_use
              onChanged: (value) => Navigator.of(dialogContext).pop(value),
            ),
        ],
      ),
    );
    if (selected == null || selected == current) return;

    ref.read(settingsControllerProvider.notifier).update(
          ref.read(settingsControllerProvider).copyWith(voiceQuality: selected),
        );

    if (!context.mounted) return;
    Accessibility.announce(
      context,
      strings.text('جودة المايك: {quality}.', {
        'quality': _qualityLabel(strings, selected),
      }),
    );
  }
}

/// تفعيل أو إيقاف الصوت المكاني (توزيع جهات أصوات المتحدثين).
///
/// **المبدأ:** يسمع اللاعب كل متحدث من جهة مختلفة ليعرف من تكلّم بالاتجاه.
/// الخيار يحتاج سماعات رأس لكي يُسمع أثره، ولذلك نذكر هذا القيد صراحةً
/// في الواجهة حتى لا يظن اللاعب الذي يستخدم مكبّر الهاتف أن الميزة معطوبة.
class _SpatialAudioSetting extends ConsumerWidget {
  const _SpatialAudioSetting({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);
    return Card(
      child: SwitchListTile(
        title: Text(
          strings.text('الصوت المكاني ثلاثي الأبعاد (3D Spatial Audio)'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            strings.text(
              'يوزع أصوات اللاعبين في بيئة ثلاثية الأبعاد بمسافات واتجاهات دقيقة كأنهم معك في نفس الغرفة (يتطلب سماعات رأس).',
            ),
          ),
        ),
        value: enabled,
        onChanged: (value) async {
          if (value) {
            // تحقق من وجود سماعات متصلة
            final session = await AudioSession.instance;
            final devices = await session.getDevices();
            final hasHeadphones = devices.any(
              // ignore: experimental_member_use
              (d) => isHeadphoneAudioDeviceType(d.type),
            );

            if (!hasHeadphones) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(strings.text('يجب ارتداء سماعات الأذن أو البلوتوث لتشغيل هذه الميزة.'))),
                );
                Accessibility.announce(context, strings.text('يجب ارتداء سماعات الأذن أو البلوتوث لتشغيل هذه الميزة.'));
              }
              return;
            }
          }

          ref
              .read(settingsControllerProvider.notifier)
              .update(
                ref
                    .read(settingsControllerProvider)
                    .copyWith(spatialAudio: value),
              );
          ref
              .read(voiceRoomControllerProvider.notifier)
              .updateSpatialAudio(value);
          
          if (context.mounted) {
            Accessibility.announce(
              context,
              strings.text(
                value
                    ? 'تم تفعيل الصوت المكاني.'
                    : 'تم إيقاف الصوت المكاني.',
              ),
            );
          }
        },
      ),
    );
  }
}

class _VolumeSetting extends StatelessWidget {
  const _VolumeSetting({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Semantics(
              slider: true,
              label: AppStrings.of(context).text('{label}: {value} بالمئة', {
                'label': label,
                'value': value,
              }),
              child: Slider(
                value: value.toDouble(),
                min: 0,
                max: 100,
                divisions: 20,
                semanticFormatterCallback: (newValue) =>
                    AppStrings.of(context)
                        .text('{value} بالمئة', {'value': newValue.round()}),
                onChanged: (newValue) {
                  onChanged(newValue.round());
                  Accessibility.announce(
                    context,
                    AppStrings.of(context).text('{label}: {value} بالمئة', {
                      'label': label,
                      'value': newValue.round(),
                    }),
                  );
                },
              ),
            ),
            Text(
              AppStrings.of(context).text('{value} بالمئة', {'value': value}),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceSettings extends ConsumerWidget {
  const _VoiceSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final strings = AppStrings.of(context);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // **جودة المايك هنا لا في «مستويات الصوت».** هي إعداد لما **يُلتقط**
        // من اللاعب، ومستويات الصوت للاستماع. القسمان الآن على محور واحد
        // واضح: ما يسمعه اللاعب / ما يُرسله.
        _VoiceQualitySetting(quality: settings.voiceQuality),
        const SizedBox(height: 16),
        Card(
          child: SwitchListTile(
            title: Text(strings.text('تجميل الصوت (Voice Beautifier)')),
            subtitle: Text(
              strings.text('يجعل صوتك أعمق وأكثر جاذبية ونقاءً، كصوت المذيعين.'),
            ),
            value: settings.voiceBeautifierEnabled,
            onChanged: (value) {
              ref
                  .read(settingsControllerProvider.notifier)
                  .update(settings.copyWith(voiceBeautifierEnabled: value));
              Accessibility.announce(
                context,
                value
                    ? strings.text('تم تفعيل تجميل الصوت.')
                    : strings.text('تم إيقاف تجميل الصوت.'),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        _SpatialAudioSetting(enabled: settings.spatialAudio),
        const SizedBox(height: 16),
        Card(
          child: SwitchListTile(
            title: Text(
              strings.text('تفعيل الميكروفون تلقائياً'),
            ),
            subtitle: Text(
              strings.text('عند دخول غرفة صوتية. يمكنك إيقافه في أي وقت.'),
            ),
            value: settings.autoEnableMicrophone,
            onChanged: (value) => ref
                .read(settingsControllerProvider.notifier)
                .update(settings.copyWith(autoEnableMicrophone: value)),
          ),
        ),
        Card(
          child: SwitchListTile(
            title: Text(strings.text('تنبيه عند مغادرة الغرفة')),
            subtitle: Text(
              strings.text('يطلب منك التطبيق التأكيد قبل مغادرة الغرفة.'),
            ),
            value: settings.showLeaveWarning,
            onChanged: (value) => ref
                .read(settingsControllerProvider.notifier)
                .update(settings.copyWith(showLeaveWarning: value)),
          ),
        ),
      ],
    );
  }
}

class _AmbientSoundSettingsDialog extends ConsumerStatefulWidget {
  const _AmbientSoundSettingsDialog();

  @override
  ConsumerState<_AmbientSoundSettingsDialog> createState() =>
      _AmbientSoundSettingsDialogState();
}

class _AmbientSoundSettingsDialogState
    extends ConsumerState<_AmbientSoundSettingsDialog> {
  late bool _enabled;
  late AmbientSoundType _selectedType;
  late int _volume;
  late bool _appWide;
  bool _userToggledEnabled = false;
  bool _handledExit = false;
  StreamSubscription<AmbientSoundType?>? _previewSub;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsControllerProvider);
    _enabled = settings.ambientSoundEnabled;
    _selectedType = settings.ambientSoundType;
    _volume = settings.ambientSoundVolume;
    _appWide = settings.ambientSoundAppWide;

    _previewSub = ref
        .read(ambientSoundServiceProvider)
        .previewStateStream
        .listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _previewSub?.cancel();
    if (!_handledExit) {
      unawaited(ref.read(ambientSoundServiceProvider).stopPreview());
    }
    super.dispose();
  }

  String _soundTitle(AppStrings strings, AmbientSoundType type) =>
      switch (type) {
        AmbientSoundType.campfire =>
          strings.text('صوت نار وحطب للاسترخاء والراحة'),
        AmbientSoundType.rain => strings.text('صوت مطر هادئ'),
        AmbientSoundType.forest =>
          strings.text('صوت غابة هادئة في الليل مع أصوات الحشرات'),
        AmbientSoundType.village =>
          strings.text('صوت قرية هادئة في النهار مع تغريد الطيور'),
      };

  void _togglePreview(AmbientSoundType type) {
    final service = ref.read(ambientSoundServiceProvider);
    if (service.previewingSound == type) {
      unawaited(service.stopPreview());
    } else {
      setState(() {
        _selectedType = type;
      });
      unawaited(service.startPreview(type, volume: _volume));
    }
  }

  void _onSave() {
    _handledExit = true;
    final service = ref.read(ambientSoundServiceProvider);

    final previous = ref.read(settingsControllerProvider);
    final next = previous.copyWith(
      ambientSoundEnabled: _enabled,
      ambientSoundType: _selectedType,
      ambientSoundVolume: _volume,
      ambientSoundAppWide: _appWide,
    );
    unawaited(service.stopPreview());
    ref.read(settingsControllerProvider.notifier).update(next);

    final strings = AppStrings.of(context);
    if (previous.ambientSoundEnabled != _enabled) {
      Accessibility.announce(
        context,
        strings.text(
          _enabled
              ? 'تم تفعيل المؤثرات الصوتية.'
              : 'تم إيقاف المؤثرات الصوتية.',
        ),
      );
    }

    Navigator.of(context).pop();
  }

  void _onCancel() {
    _handledExit = true;
    unawaited(ref.read(ambientSoundServiceProvider).stopPreview());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final service = ref.read(ambientSoundServiceProvider);
    final previewing = service.previewingSound;

    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: strings.text('رجوع'),
            onPressed: _onCancel,
          ),
          title: Text(strings.text('المؤثرات الصوتية')),
          actions: [
            TextButton(
              onPressed: _onCancel,
              child: Text(strings.text('إلغاء')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(76, 40),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              onPressed: _onSave,
              child: Text(strings.text('موافق')),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Card(
              child: SwitchListTile(
                title: Text(
                  strings.text('تفعيل المؤثرات الصوتية'),
                  style: theme.textTheme.titleMedium,
                ),
                subtitle: Text(
                  strings.text(
                    'أصوات طبيعة هادئة في الخلفية تضفي أجواء مريحة أثناء الدردشة والتصفح.',
                  ),
                ),
                value: _enabled,
                onChanged: (value) {
                  setState(() {
                    _userToggledEnabled = true;
                    _enabled = value;
                  });
                },
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.text('اختر مؤثرك الصوتي المفضل'),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    RadioGroup<AmbientSoundType>(
                      groupValue: _selectedType,
                      onChanged: (selected) {
                        if (selected == null) return;
                        setState(() {
                          _selectedType = selected;
                        });
                      },
                      child: Column(
                        children: [
                          for (final type in AmbientSoundType.values)
                            RadioListTile<AmbientSoundType>(
                              value: type,
                              title: Text(_soundTitle(strings, type)),
                              secondary: IconButton(
                                icon: Icon(
                                  previewing == type
                                      ? Icons.stop_circle_outlined
                                      : Icons.play_circle_outline,
                                  color: previewing == type
                                      ? theme.colorScheme.error
                                      : theme.colorScheme.primary,
                                  size: 32,
                                ),
                                tooltip: strings.text(
                                  previewing == type
                                      ? 'إيقاف معاينة {name}'
                                      : 'معاينة {name}',
                                  {'name': _soundTitle(strings, type)},
                                ),
                                onPressed: () => _togglePreview(type),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.text('مستوى صوت المؤثرات: {volume}%', {
                        'volume': _volume,
                      }),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Semantics(
                      slider: true,
                      label: strings.text('مستوى صوت المؤثرات: {volume}%', {
                        'volume': _volume,
                      }),
                      child: Slider(
                        value: _volume.toDouble(),
                        min: 0,
                        max: 100,
                        divisions: 20,
                        onChanged: (value) {
                          final v = value.round();
                          setState(() {
                            _volume = v;
                          });
                          service.updatePreviewVolume(v);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: SwitchListTile(
                title: Text(
                  strings.text('تشغيل في كامل التطبيق'),
                  style: theme.textTheme.titleMedium,
                ),
                subtitle: Text(
                  strings.text(
                    'تشغيل المؤثر الصوتي أثناء تصفح التطبيق وليس فقط داخل الغرف.',
                  ),
                ),
                value: _appWide,
                onChanged: (value) {
                  setState(() {
                    _appWide = value;
                    if (value && !_enabled && !_userToggledEnabled) {
                      _enabled = true;
                    }
                  });
                },
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _onCancel,
                    child: Text(strings.text('إلغاء')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _onSave,
                    child: Text(strings.text('موافق')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacySettings extends ConsumerWidget {
  const _PrivacySettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final s = AppStrings.of(context);
    if (user == null) {
      return Center(child: Text(s.text('يجب تسجيل الدخول لتعديل الخصوصية.')));
    }
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        _PrivacyCard(
          icon: Icons.chat_bubble_outline,
          title: s.text('من يستطيع مراسلتي'),
          subtitle: s.text('اختر من يمكنه بدء رسالة خاصة معك.'),
          value: user.messagePrivacy,
          onChanged: (value) => _updatePrivacy(
            context,
            ref,
            messagePrivacy: value,
            roomJoinPrivacy: user.roomJoinPrivacy,
            invisibleMode: user.invisibleMode,
          ),
        ),
        const SizedBox(height: 12),
        _PrivacyCard(
          icon: Icons.meeting_room_outlined,
          title: s.text('من يمكنه الانضمام إليك'),
          subtitle: s.text('يحدد من تظهر غرفته ضمن غرف الأصدقاء للالتحاق السريع.'),
          value: user.roomJoinPrivacy,
          onChanged: (value) => _updatePrivacy(
            context,
            ref,
            messagePrivacy: user.messagePrivacy,
            roomJoinPrivacy: value,
            callPrivacy: user.callPrivacy,
            invisibleMode: user.invisibleMode,
          ),
        ),
        const SizedBox(height: 12),
        _CallPrivacyCard(
          icon: Icons.call_outlined,
          title: s.text('من يستطيع الاتصال بي'),
          subtitle: s.text('يحدد من يمكنه طلب مكالمة صوتية خاصة معك أو إخفاء زر الاتصال في ملفك.'),
          value: user.callPrivacy,
          onChanged: (value) => _updatePrivacy(
            context,
            ref,
            messagePrivacy: user.messagePrivacy,
            roomJoinPrivacy: user.roomJoinPrivacy,
            callPrivacy: value,
            invisibleMode: user.invisibleMode,
          ),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          value: user.invisibleMode,
          onChanged: (value) => _updatePrivacy(
            context,
            ref,
            messagePrivacy: user.messagePrivacy,
            roomJoinPrivacy: user.roomJoinPrivacy,
            invisibleMode: value,
          ),
          title: Text(s.text('وضع التخفي')),
          subtitle: Text(s.text('تظهر للجميع كأنك غير متصل، وتتجول في الغرف بصمت.')),
          secondary: const Icon(Icons.visibility_off_outlined),
        ),
        const SizedBox(height: 12),
        // v12 (قرار المالك): مطفأ افتراضياً. مفعّلاً يظهر نص الرسالة في
        // الإشعار؛ مطفأً يظهر «لديك رسالة جديدة» فقط.
        SwitchListTile(
          value: user.showMessageTextInNotifications,
          onChanged: (value) => _updatePrivacy(
            context,
            ref,
            messagePrivacy: user.messagePrivacy,
            roomJoinPrivacy: user.roomJoinPrivacy,
            invisibleMode: user.invisibleMode,
            showMessageText: value,
          ),
          title: Text(s.text('إظهار نص الرسالة في الإشعارات')),
          subtitle: Text(s.text(
              'عند الإيقاف يظهر «لديك رسالة جديدة» فقط، دون نص الرسالة، حتى على شاشة القفل.')),
          secondary: const Icon(Icons.notifications_active_outlined),
        ),
      ],
    );
  }

  Future<void> _updatePrivacy(
    BuildContext context,
    WidgetRef ref, {
    required PlayerPrivacy messagePrivacy,
    required PlayerPrivacy roomJoinPrivacy,
    CallPrivacy? callPrivacy,
    required bool invisibleMode,
    bool? showMessageText,
  }) async {
    try {
      await ref
          .read(authControllerProvider.notifier)
          .updatePrivacy(
            messagePrivacy: messagePrivacy,
            roomJoinPrivacy: roomJoinPrivacy,
            callPrivacy: callPrivacy,
            invisibleMode: invisibleMode,
            showMessageTextInNotifications: showMessageText,
          );
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text('تم حفظ إعدادات الخصوصية.'),
        );
      }
    } catch (_) {
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context)
              .text('تعذر حفظ إعدادات الخصوصية. حاول مرة أخرى.'),
        );
      }
    }
  }
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final PlayerPrivacy value;
  final ValueChanged<PlayerPrivacy> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final valueLabel = value == PlayerPrivacy.everyone
        ? strings.text('أي شخص')
        : strings.text('الأصدقاء فقط');

    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text('$subtitle\n${strings.text('الحالي:')} $valueLabel'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          final selected = await showGamePlanetDialog<PlayerPrivacy>(
            context: context,
            barrierDismissible: false,
            builder: (dialogContext) => SimpleDialog(
              title: Text(title),
              children: [
                // ignore: deprecated_member_use
                RadioListTile<PlayerPrivacy>(
                  value: PlayerPrivacy.everyone,
                  // ignore: deprecated_member_use
                  groupValue: value,
                  title: Text(strings.text('أي شخص')),
                  // ignore: deprecated_member_use
                  onChanged: (val) => Navigator.of(dialogContext).pop(val),
                ),
                // ignore: deprecated_member_use
                RadioListTile<PlayerPrivacy>(
                  value: PlayerPrivacy.friendsOnly,
                  // ignore: deprecated_member_use
                  groupValue: value,
                  title: Text(strings.text('الأصدقاء فقط')),
                  // ignore: deprecated_member_use
                  onChanged: (val) => Navigator.of(dialogContext).pop(val),
                ),
              ],
            ),
          );
          if (selected != null) {
            onChanged(selected);
          }
        },
      ),
    );
  }
}

class _CallPrivacyCard extends StatelessWidget {
  const _CallPrivacyCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final CallPrivacy value;
  final ValueChanged<CallPrivacy> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final valueLabel = switch (value) {
      CallPrivacy.friendsOnly => strings.text('الأصدقاء فقط'),
      CallPrivacy.everyone => strings.text('أي شخص'),
      CallPrivacy.nobody => strings.text('إيقاف المكالمات الخاصة'),
    };

    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text('$subtitle\n${strings.text('الحالي:')} $valueLabel'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          final selected = await showGamePlanetDialog<CallPrivacy>(
            context: context,
            barrierDismissible: false,
            builder: (dialogContext) => SimpleDialog(
              title: Text(title),
              children: [
                // ignore: deprecated_member_use
                RadioListTile<CallPrivacy>(
                  value: CallPrivacy.friendsOnly,
                  // ignore: deprecated_member_use
                  groupValue: value,
                  title: Text(strings.text('الأصدقاء فقط')),
                  // ignore: deprecated_member_use
                  onChanged: (val) => Navigator.of(dialogContext).pop(val),
                ),
                // ignore: deprecated_member_use
                RadioListTile<CallPrivacy>(
                  value: CallPrivacy.everyone,
                  // ignore: deprecated_member_use
                  groupValue: value,
                  title: Text(strings.text('أي شخص')),
                  // ignore: deprecated_member_use
                  onChanged: (val) => Navigator.of(dialogContext).pop(val),
                ),
                // ignore: deprecated_member_use
                RadioListTile<CallPrivacy>(
                  value: CallPrivacy.nobody,
                  // ignore: deprecated_member_use
                  groupValue: value,
                  title: Text(strings.text('إيقاف المكالمات الخاصة')),
                  // ignore: deprecated_member_use
                  onChanged: (val) => Navigator.of(dialogContext).pop(val),
                ),
              ],
            ),
          );
          if (selected != null) {
            onChanged(selected);
          }
        },
      ),
    );
  }
}

class _AccountSettings extends ConsumerWidget {
  const _AccountSettings();

  Future<void> _confirmDeletion(BuildContext context, WidgetRef ref) async {
    final passwordController = TextEditingController();
    final passwordFocusNode = FocusNode(debugLabel: 'delete-account-password');
    await showGamePlanetDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        var submitting = false;
        return StatefulBuilder(
          builder: (dialogContext, setState) => AlertDialog(
            title: Text(AppStrings.of(context).text('هل تريد حذف حسابك نهائياً؟')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.of(context).text(
                    'الحذف النهائي لا يمكن التراجع عنه. سيُطلب منك تأكيد هويتك ثم تُحذف بياناتك وحسابك نهائياً.',
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: passwordController,
                  focusNode: passwordFocusNode,
                  autofocus: true,
                  obscureText: true,
                  enabled: !submitting,
                  decoration: InputDecoration(
                    labelText: AppStrings.of(context)
                        .text('كلمة المرور لحساب البريد فقط'),
                    helperText: AppStrings.of(context).text(
                      'اتركه فارغاً إذا كنت تستخدم Google؛ سيظهر تأكيد Google.',
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: submitting
                    ? null
                    : () => Navigator.of(dialogContext).pop(),
                child: Text(AppStrings.of(context).text('إلغاء')),
              ),
              FilledButton.icon(
                onPressed: submitting
                    ? null
                    : () async {
                        setState(() => submitting = true);
                        try {
                          await ref
                              .read(authControllerProvider.notifier)
                              .deleteAccount(
                                password: passwordController.text.trim().isEmpty
                                    ? null
                                    : passwordController.text.trim(),
                              );
                          if (!dialogContext.mounted) return;
                          Navigator.of(dialogContext).pop();
                          Accessibility.announce(
                            context,
                            AppStrings.of(context)
                                .text('تم حذف الحساب وتسجيل الخروج بنجاح.'),
                          );
                          await LastRouteMemory().clear();
                          if (context.mounted) {
                            GoRouter.of(context).go(AppRoutes.auth);
                          }
                        } on AuthenticationFailure catch (error) {
                          if (!context.mounted) return;
                          final message = AppStrings.of(context)
                              .errorText(error.message);
                          Accessibility.announce(context, message);
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(message)));
                        } on AccountDeletionException catch (error) {
                          if (!context.mounted) return;
                          final message = AppStrings.of(context)
                              .errorText(error.message);
                          Accessibility.announce(context, message);
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(message)));
                        } finally {
                          if (dialogContext.mounted) {
                            setState(() => submitting = false);
                          }
                        }
                      },
                icon: submitting
                    ? Semantics(
                        liveRegion: true,
                        label: AppStrings.of(context).text('جارٍ حذف الحساب.'),
                        child: const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : const Icon(Icons.delete_forever_outlined),
                label: Text(AppStrings.of(context).text('نعم')),
              ),
            ],
          ),
        );
      },
    );
    passwordController.dispose();
    passwordFocusNode.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authControllerProvider).user;
    // `isAdmin` يأتي مضبوطاً من `AppUser.fromData` بنفس منطق `isSystemAdmin`
    // على نفس البريد، فقراءة `FirebaseAuth` هنا كانت تكراراً بلا فائدة —
    // وتُبقي الشاشة تعرف Firebase بلا سبب. حذفها لا يغيّر أي قرار صلاحية.
    final isCurrentUserAdmin = currentUser?.isAdmin ?? false;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        if (isCurrentUserAdmin) ...[
          FilledButton.icon(
            onPressed: () => context.push(AppRoutes.adminUsers),
            icon: const Icon(Icons.admin_panel_settings_outlined),
            label: Text(AppStrings.of(context).text('مركز الإدارة')),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 12),
        ],
        OutlinedButton.icon(
          onPressed: () => _confirmDeletion(context, ref),
          icon: const Icon(Icons.delete_forever_outlined),
          label: Text(AppStrings.of(context).text('حذف حسابك نهائياً')),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () async {
            final confirm = await showGamePlanetDialog<bool>(
              context: context,
              barrierDismissible: false,
              builder: (dialogContext) => AlertDialog(
                title: Text(AppStrings.of(context).text('هل تريد تسجيل الخروج؟')),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: Text(AppStrings.of(context).text('إلغاء')),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: Text(AppStrings.of(context).text('نعم')),
                  ),
                ],
              ),
            );
            if (confirm != true || !context.mounted) return;

            final router = GoRouter.of(context);
            await ref.read(authControllerProvider.notifier).signOut();
            if (!context.mounted) return;
            await LastRouteMemory().clear();
            if (!context.mounted) return;
            Accessibility.announce(
              context,
              AppStrings.of(context).text('تم تسجيل الخروج.'),
            );
            router.go(AppRoutes.auth);
          },
          icon: const Icon(Icons.logout_outlined),
          label: Text(AppStrings.of(context).text('تسجيل الخروج')),
        ),
      ],
    );
  }
}
class _AccessibilitySettings extends ConsumerWidget {
  const _AccessibilitySettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final s = AppStrings.of(context);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Card(
          child: SwitchListTile(
            title: Text(s.text('نطق أحداث اللعبة')),
            subtitle: Text(
              s.text(
                'سيتم نطق الإشعارات المهمة. هذا الخيار مفيد للمكفوفين '
                'وضعاف البصر (مثل إعلان بدء اللعبة، أو انتهاء الجولة) من دون '
                'النظر للشاشة. ملاحظة: لن تعمل في حال كان هاتفك في '
                'وضع الصامت.',
              ),
            ),
            value: settings.spokenGameAnnouncements,
            onChanged: (value) {
              ref
                  .read(settingsControllerProvider.notifier)
                  .update(settings.copyWith(spokenGameAnnouncements: value));
              Accessibility.announce(
                context,
                value
                    ? s.text('تم تشغيل نطق أحداث اللعبة.')
                    : s.text('تم إيقاف نطق أحداث اللعبة.'),
              );
            },
          ),
        ),
        Card(
          child: SwitchListTile(
            title: Text(s.text('نطق اسم المتحدث عند تبديل المايك')),
            subtitle: Text(
              s.text(
                'سيتم نطق اسم اللاعب. هذا الخيار مفيد في حال كنت لا تنظر '
                'إلى الشاشة لمعرفة من بدأ يتحدث ومن أنهى حديثه. لو قمت '
                'أنت بالضغط فلن يتم النطق لأنك من قام بالعملية وليس غيرك.',
              ),
            ),
            value: settings.spokenSpeakerAnnouncements,
            onChanged: (value) {
              ref
                  .read(settingsControllerProvider.notifier)
                  .update(
                    settings.copyWith(spokenSpeakerAnnouncements: value),
                  );
              Accessibility.announce(
                context,
                value
                    ? s.text('تم تشغيل نطق أسماء المتحدثين.')
                    : s.text('تم إيقاف نطق أسماء المتحدثين.'),
              );
            },
          ),
        ),
      ],
    );
  }
}
