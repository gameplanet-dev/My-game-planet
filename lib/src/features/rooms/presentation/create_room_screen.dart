// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/models/game_definition.dart';
import '../../../shared/models/room.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../auth/application/session_controller.dart';
import '../../games/imported/imported_games_registry.dart';
import '../application/room_switch.dart';
import '../application/rooms_controller.dart';
import '../../../core/accessibility/modal_accessibility.dart';

class CreateRoomScreen extends ConsumerStatefulWidget {
  const CreateRoomScreen({super.key, this.tableType});

  final RoomTableType? tableType;

  @override
  ConsumerState<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends ConsumerState<CreateRoomScreen> {
  final _nameController = TextEditingController();
  final _customTopicController = TextEditingController();
  int _step = 0;
  bool _useMyName = true;
  RoomTableType _tableType = RoomTableType.voiceTable;
  String? _topic;
  bool _isCustomTopic = false;

  static const _readyTopics = [
    'عام',
    'سياسة',
    'إسلام',
    'علوم',
    'لغات',
    'اجتماعي',
    'نفسي',
  ];

  @override
  void initState() {
    super.initState();
    _tableType = widget.tableType ?? RoomTableType.voiceTable;
    if (widget.tableType != null) {
      _step = 1;
    }
    _nameController.text =
        ref.read(authControllerProvider).user?.displayName ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _customTopicController.dispose();
    super.dispose();
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step -= 1);
      Accessibility.announce(
        context,
        AppStrings.of(context)
            .text(_step == 0 ? 'اختيار نوع الغرفة.' : 'اسم الغرفة.'),
      );
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.rooms);
    }
  }

  void _continueFromName() {
    final nameLength = _nameController.text.trim().runes.length;
    if (nameLength < 1 || nameLength > 20) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('اسم الغرفة من حرف إلى 20 حرفاً.'),
      );
      return;
    }
    if (_tableType != RoomTableType.voiceTable) {
      _createRoom();
      return;
    }
    setState(() => _step = 2);
    Accessibility.announce(
      context,
      AppStrings.of(context).text('اختر موضوع الغرفة.'),
    );
  }

  Future<void> _createRoom() async {
    final user = ref.read(authControllerProvider).user;
    final game = GameRegistry.byRoomType(_tableType);
    final topic = _tableType != RoomTableType.voiceTable
        ? game?.titleFor(Localizations.localeOf(context).languageCode) ?? ''
        : _isCustomTopic
        ? _customTopicController.text.trim()
        : _topic?.trim() ?? '';
    if (user == null || topic.isEmpty) {
      Accessibility.announce(
        context,
        AppStrings.of(context)
            .text('اختر موضوعاً للغرفة أو اكتب موضوعاً خاصاً.'),
      );
      return;
    }
    final access = await _chooseRoomAccess(context);
    if (access == null || !mounted) return;
    // **الغرفة النشطة تُترك قبل إنشاء الجديدة.**
    // كان الإنشاء لا يمسّها، فيصير المستخدم مالكاً لغرفة جديدة وصوته ما زال
    // في قناة القديمة، ونبض حضوره على معرّفها. والانتقال لا يبدأ إلا الآن —
    // بعد اختيار نوع الوصول — كي لا يخرج من اختار «إلغاء» من غرفته.
    await leaveActiveRoomBeforeCreating(ref: ref);
    if (!mounted) return;
    Room room;
    try {
      if (access.accessMode == RoomAccessMode.password) {
        room = await ref
            .read(roomsControllerProvider.notifier)
            .createPasswordRoom(
              owner: user,
              name: _nameController.text,
              topic: topic,
              type: _tableType,
              password: access.password!,
            );
      } else {
        room = await ref
            .read(roomsControllerProvider.notifier)
            .create(
              owner: user,
              name: _nameController.text,
              topic: topic,
              privacy: access.isPrivate
                  ? RoomPrivacy.private
                  : RoomPrivacy.public,
              requiresKnock: access.isPrivate,
              accessMode: RoomAccessMode.knock,
              type: _tableType,
            );
      }
    } on StateError catch (error) {
      if (mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(error.message),
        );
      }
      return;
    } on FirebaseException catch (error) {
      if (mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(
            'تعذر حفظ الغرفة في قاعدة البيانات. حاول مرة أخرى.',
          ),
        );
      }
      debugPrint('create room Firestore failure: ${error.code}');
      return;
    }
    if (!mounted) {
      return;
    }
    final strings = AppStrings.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    // **لا تبديل على `RoomTableType` هنا.**
    //
    // كان هنا `switch` بأربع حالات بلا فرع `_`، فكل لعبة جديدة يضيفها
    // المستورد إلى التعداد تُفسد البناء في هذا الملف — وهو ملف غرفة لا يعنيه
    // اسم اللعبة أصلاً. والقالب العام أدناه يعيد النصوص الأربعة المنشورة
    // بحروفها بلا استثناء: أسماء كرة الهدف و99 وحجر ورقة مقص موجودة في
    // الكتالوج، وغرفة الدردشة وحدها عنوانها ليس اسم لعبة.
    final createdGame = GameRegistry.byRoomType(_tableType);
    final announcement = _tableType == RoomTableType.voiceTable
        ? strings.text('تم إنشاء غرفة الدردشة.')
        : strings.text('تم إنشاء غرفة {game}.', {
            'game': createdGame?.titleFor(languageCode) ?? strings.text('اللعبة'),
          });
    Accessibility.announce(context, announcement);
    context.pushReplacement('${AppRoutes.rooms}/${room.id}');
    unawaited(ref.read(audioFeedbackProvider).play(AppSound.roomMemberJoined));
  }

  Future<_RoomAccessChoice?> _chooseRoomAccess(BuildContext context) =>
      showGamePlanetDialog<_RoomAccessChoice>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const _RoomAccessDialog(),
      );

  @override
  Widget build(BuildContext context) {
    return GamePlanetScaffold(
      title: switch (_step) {
        0 => AppStrings.of(context).text('إنشاء غرفة'),
        1 => AppStrings.of(context).text('اسم الغرفة'),
        _ => AppStrings.of(context).text('موضوع الغرفة'),
      },
      showBackButton: true,
      onBack: _back,
      body: switch (_step) {
        0 => _TypeStep(
          onSelect: (type) {
            setState(() {
              _tableType = type;
              _step = 1;
            });
            Accessibility.announce(
              context,
              AppStrings.of(context).text('اكتب اسم الغرفة أو استخدم اسمك.'),
            );
          },
        ),
        1 => _NameStep(
          nameController: _nameController,
          useMyName: _useMyName,
          userName: ref.watch(authControllerProvider).user?.displayName ?? '',
          onUseMyNameChanged: (value) {
            setState(() {
              _useMyName = value;
              if (value) {
                _nameController.text =
                    ref.read(authControllerProvider).user?.displayName ?? '';
              }
            });
          },
          onContinue: _continueFromName,
        ),
        _ => _TopicStep(
          selectedTopic: _topic,
          isCustomTopic: _isCustomTopic,
          customTopicController: _customTopicController,
          onTopicSelected: (topic) {
            setState(() {
              _topic = topic;
              _isCustomTopic = false;
            });
          },
          onCustomTopicSelected: () => setState(() => _isCustomTopic = true),
          onCreate: _createRoom,
        ),
      },
    );
  }
}

class _RoomAccessChoice {
  const _RoomAccessChoice.public()
    : isPrivate = false,
      accessMode = RoomAccessMode.knock,
      password = null;

  const _RoomAccessChoice.knock()
    : isPrivate = true,
      accessMode = RoomAccessMode.knock,
      password = null;

  const _RoomAccessChoice.password(this.password)
    : isPrivate = true,
      accessMode = RoomAccessMode.password;

  final bool isPrivate;
  final RoomAccessMode accessMode;
  final String? password;
}

class _RoomAccessDialog extends StatefulWidget {
  const _RoomAccessDialog();

  @override
  State<_RoomAccessDialog> createState() => _RoomAccessDialogState();
}

class _RoomAccessDialogState extends State<_RoomAccessDialog> {
  final _passwordController = TextEditingController();
  var _isPrivate = false;
  var _accessMode = RoomAccessMode.knock;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _confirm() {
    if (!_isPrivate) {
      Navigator.of(context).pop(const _RoomAccessChoice.public());
      return;
    }
    if (_accessMode == RoomAccessMode.password) {
      final password = _passwordController.text.trim();
      // `length` (وحدات UTF-16) لا `runes.length`: الخادم يقيس `.length` ويرفض
      // ما زاد على 16 بدل اقتطاعه، فاختلاف المقياس يسمح بإنشاء غرفة بكلمة مرور
      // يقبلها العميل ويرفضها الخادم. القاعدة نفسها في `password_room_join_dialog.dart`.
      if (password.isEmpty || password.length > 16) {
        Accessibility.announce(
          context,
          AppStrings.of(context)
              .text('كلمة مرور الغرفة من 1 إلى 16 حرفاً أو رقماً.'),
        );
        return;
      }
      Navigator.of(context).pop(_RoomAccessChoice.password(password));
      return;
    }
    Navigator.of(context).pop(const _RoomAccessChoice.knock());
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return AlertDialog(
      title: Text(strings.text('خيارات الخصوصية')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SwitchListTile(
              title: Text(strings.text('غرفة خاصة')),
              value: _isPrivate,
              onChanged: (value) {
                setState(() {
                  _isPrivate = value;
                });
              },
            ),
            if (_isPrivate) ...[
              RadioListTile<RoomAccessMode>(
                title: Text(strings.text('طلب الانضمام (الاستئذان)')),
                value: RoomAccessMode.knock,
                groupValue: _accessMode,
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _accessMode = value;
                    });
                  }
                },
              ),
              RadioListTile<RoomAccessMode>(
                title: Text(strings.text('كلمة مرور')),
                value: RoomAccessMode.password,
                groupValue: _accessMode,
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _accessMode = value;
                    });
                  }
                },
              ),
              if (_accessMode == RoomAccessMode.password)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: strings.text('كلمة المرور'),
                      hintText: strings.text('أدخل كلمة المرور'),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.text('إلغاء')),
        ),
        FilledButton(
          onPressed: _confirm,
          child: Text(strings.text('تأكيد')),
        ),
      ],
    );
  }
}

class _TypeStep extends StatelessWidget {
  const _TypeStep({required this.onSelect});

  final ValueChanged<RoomTableType> onSelect;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final availableGames = gameCatalog
        .where(
          (game) =>
              game.availability == GameAvailability.available &&
              game.roomType != null,
        )
        .toList(growable: false);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (final game in availableGames)
          ListTile(
            leading: Icon(_iconFor(game.roomType!)),
            title: Text(game.titleFor(languageCode)),
            onTap: () => onSelect(game.roomType!),
          ),
      ],
    );
  }

  // الأيقونة تأتي من تسجيل اللعبة لا من تعداد هنا: أيقونةٌ مكتوبة في هذا
  // الملف تعني أن كل لعبة جديدة تحتاج تعديل الغرفة المشتركة، وتأخذ أيقونة
  // عامة لا يملك صاحبها تغييرها.
  IconData _iconFor(RoomTableType type) =>
      ImportedGamesRegistry.roomIconFor(type);
}

class _NameStep extends StatelessWidget {
  const _NameStep({
    required this.nameController,
    required this.useMyName,
    required this.userName,
    required this.onUseMyNameChanged,
    required this.onContinue,
  });

  final TextEditingController nameController;
  final bool useMyName;
  final String userName;
  final ValueChanged<bool> onUseMyNameChanged;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          controller: nameController,
          maxLength: 20,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: AppStrings.of(context).text('اسم الغرفة'),
          ),
        ),
        SwitchListTile(
          title: Text(AppStrings.of(context).text('استخدام اسمي')),
          value: useMyName,
          onChanged: onUseMyNameChanged,
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: onContinue,
          child: Text(AppStrings.of(context).text('متابعة')),
        ),
      ],
    );
  }
}

class _TopicStep extends StatelessWidget {
  const _TopicStep({
    required this.selectedTopic,
    required this.isCustomTopic,
    required this.customTopicController,
    required this.onTopicSelected,
    required this.onCustomTopicSelected,
    required this.onCreate,
  });

  final String? selectedTopic;
  final bool isCustomTopic;
  final TextEditingController customTopicController;
  final ValueChanged<String> onTopicSelected;
  final VoidCallback onCustomTopicSelected;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        RadioGroup<String>(
          groupValue: isCustomTopic ? 'خاص' : selectedTopic,
          onChanged: (value) {
            if (value == 'خاص') {
              onCustomTopicSelected();
            } else if (value != null) {
              onTopicSelected(value);
            }
          },
          child: Column(
            children: [
              for (final topic in _CreateRoomScreenState._readyTopics)
                RadioListTile<String>(
                  title: Text(AppStrings.of(context).text(topic)),
                  value: topic,
                ),
              RadioListTile<String>(
                title: Text(AppStrings.of(context).text('موضوع خاص')),
                value: 'خاص',
              ),
            ],
          ),
        ),
        if (isCustomTopic) ...[
          const SizedBox(height: 8),
          TextField(
            controller: customTopicController,
            maxLength: 30,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: AppStrings.of(context).text('اكتب موضوعك'),
            ),
          ),
        ],
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: onCreate,
          icon: const Icon(Icons.meeting_room_outlined),
          label: Text(AppStrings.of(context).text('هيا إلى الغرفة')),
        ),
      ],
    );
  }
}
