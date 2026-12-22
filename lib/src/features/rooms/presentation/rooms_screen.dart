import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/device/android_log_service.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/rooms/room_password_client.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/models/friendship.dart';
import '../../../shared/models/game_definition.dart';
import '../../../shared/models/room.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/theme/gameplanet_tokens.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../../shared/widgets/gameplanet_ui.dart';
import '../../games/imported/imported_games_registry.dart';
import '../../auth/application/session_controller.dart';
import '../../social/data/social_repository.dart';
import '../application/room_switch.dart';
import '../application/rooms_controller.dart';
import '../data/firestore_rooms_repository.dart';
import 'knock_wait_dialog.dart';
import '../../../core/accessibility/modal_accessibility.dart';

class RoomsScreen extends ConsumerStatefulWidget {
  const RoomsScreen({super.key, this.tableType});

  final RoomTableType? tableType;

  @override
  ConsumerState<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends ConsumerState<RoomsScreen> {
  RoomTableType? _selectedTableType;
  String? _knockingRoomId;
  String? _joiningRoomId;

  @override
  void initState() {
    super.initState();
    _selectedTableType = widget.tableType;
  }

  Future<void> _openRoom(BuildContext context, Room room) async {
    final user = ref.read(authControllerProvider).user;
    if (user == null || _joiningRoomId != null || _knockingRoomId != null) {
      return;
    }

    // استجابة فورية للغرف الخاصة (كلمة سر أو استئذان) دون إهدار ثوانٍ في انتظار استعلامات الشبكة
    if (room.privacy == RoomPrivacy.private) {
      unawaited(HapticFeedback.selectionClick());
      if (room.accessMode == RoomAccessMode.password) {
        await _showPasswordDialog(context, room);
        return;
      } else {
        await _knockAndWait(context, room);
        return;
      }
    }

    unawaited(HapticFeedback.selectionClick());
    setState(() => _joiningRoomId = room.id);
    // **الانضمام أولاً، ثم ترك الغرفة القديمة عند النجاح فقط (إصلاح v7).**
    // كان الترتيب معكوساً: تُترك الغرفة النشطة ثم تُحاول `join` — فإن فشل
    // الدخول (محظور/حظر شخصي/غرفة محذوفة/شبكة) وجد المستخدم نفسه بلا غرفة،
    // وإن كان مالكها كانت الملكية قد انتقلت لغيره. وثواني العضوية المزدوجة
    // هنا غير ضارة: ترك القديمة بعد النجاح ينظّفها (ويحذفها إن خلت) وأنت
    // في الجديدة.
    try {
      final result = await ref
          .read(roomsControllerProvider.notifier)
          .join(roomId: room.id, user: user);
      unawaited(
        AndroidLogService.joinOutcome(
          operation: 'join_room',
          roomId: room.id,
          roomType: room.type.name,
          privacy: room.privacy.name,
          outcome: result.name,
        ),
      );
      if (!mounted || !context.mounted) {
        return;
      }
      switch (result) {
        case RoomJoinResult.joined:
        case RoomJoinResult.alreadyMember:
          // نجح الدخول فنترك الغرفة السابقة — ولو فشل لبقي المستخدم فيها.
          await leaveActiveRoomBeforeJoining(ref: ref, targetRoomId: room.id);
          if (!mounted || !context.mounted) {
            return;
          }
          final isPrivate = room.privacy != RoomPrivacy.public;
          unawaited(
            ref
                .read(audioFeedbackProvider)
                .playRoomEntrySequence(isPrivateOrKnock: isPrivate),
          );
          if (room.privacy == RoomPrivacy.public) {
            Accessibility.announce(
              context,
              AppStrings.of(context)
                  .text('انضممت إلى الغرفة {room}.', {'room': room.name}),
            );
          } else {
            Accessibility.announce(
              context,
              AppStrings.of(
                context,
              ).text('تم فتح الباب. دخلت الغرفة {room}.', {'room': room.name}),
            );
          }
          if (context.mounted) {
            await context.push('${AppRoutes.rooms}/${room.id}');
          }
          return;
        case RoomJoinResult.knockRequired:
          await _knockAndWait(context, room);
          return;
        case RoomJoinResult.passwordRequired:
          await _showPasswordDialog(context, room);
          return;
        case RoomJoinResult.knockSubmitted:
          Accessibility.announce(
            context,
            AppStrings.of(context)
                .text('تم دق الباب. يرجى انتظار المالك ريثما يفتح لك الباب.'),
          );
          return;
        case RoomJoinResult.banned:
          Accessibility.announce(
            context,
            AppStrings.of(context).text('أنت محظور من هذه الغرفة.'),
          );
          return;
        case RoomJoinResult.blockedByOwner:
          Accessibility.announce(
            context,
            AppStrings.of(context).text('أنت محظور شخصيًا من طرف {name}.', {
              'name': room.ownerDisplayName,
            }),
          );
          return;
        case RoomJoinResult.ownerFriendsOnly:
          Accessibility.announce(
            context,
            AppStrings.of(context).text(
              'لا يمكنك الانضمام إلى هذه الغرفة بسبب إعدادات خصوصية المالك. الغرفة متاحة للأصدقاء فقط.',
            ),
          );
          return;
        case RoomJoinResult.notFound:
          Accessibility.announce(
            context,
            AppStrings.of(context).text('لم تعد هذه الغرفة متاحة.'),
          );
          return;
        case RoomJoinResult.roomFull:
          Accessibility.announce(
            context,
            AppStrings.of(context).text('الغرفة ممتلئة (الحد الأقصى 10 أعضاء).'),
          );
          return;
      }
    } catch (error, stackTrace) {
      unawaited(
        AndroidLogService.joinFailure(
          operation: 'join_room',
          roomId: room.id,
          roomType: room.type.name,
          privacy: room.privacy.name,
          error: error,
          stackTrace: stackTrace,
        ),
      );
      developer.log(
        'open_room failed type=${error.runtimeType}',
        name: 'GamePlanetJoin',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted && context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text(
            'تعذر الاتصال بخدمة الغرف حالياً. تحقق من اتصال الإنترنت ثم حاول مجدداً.',
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _joiningRoomId = null);
      }
    }
  }

  Future<void> _showPasswordDialog(BuildContext context, Room room) async {
    final passwordController = TextEditingController();
    final passwordFocusNode = FocusNode(debugLabel: 'room-password');
    var joined = false;
    try {
      await showGamePlanetDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          var checking = false;
          var terminalError = false;
          String? errorMessage;
          int? attemptsRemaining;
          return StatefulBuilder(
            builder: (dialogContext, setState) {
              Future<void> submit() async {
                if (checking || terminalError) return;
                final normalized = passwordController.text.trim();
                final strings = AppStrings.of(dialogContext);
                if (normalized.isEmpty) {
                  final message = strings.text('اكتب رمز الغرفة أولاً.');
                  setState(() => errorMessage = message);
                  Accessibility.announce(dialogContext, message);
                  FocusScope.of(dialogContext).requestFocus(passwordFocusNode);
                  return;
                }
                // الحدّ يُقاس بـ`length` (وحدات UTF-16) لا بـ`runes.length`:
                // الخادم يطبّق `asTrimmedString(password, 1, 16)` على `.length`
                // ويرفض ما زاد (لا يقتطعه)، فكان `runes.length` يمرّر رمزاً
                // أطول من المسموح فيصل الرفض من الخادم برسالة مضلّلة عن الشبكة.
                // القاعدة نفسها في `password_room_join_dialog.dart`.
                if (normalized.length > 16) {
                  final message = strings.text(
                    'كلمة مرور الغرفة من 1 إلى 16 حرفاً أو رقماً.',
                  );
                  setState(() => errorMessage = message);
                  Accessibility.announce(dialogContext, message);
                  FocusScope.of(dialogContext).requestFocus(passwordFocusNode);
                  return;
                }
                setState(() {
                  checking = true;
                  errorMessage = null;
                  attemptsRemaining = null;
                });
                Accessibility.announce(
                  dialogContext,
                  strings.text('جارٍ التحقق من رمز الغرفة.'),
                );
                try {
                  final result = await RoomPasswordClient().join(
                    roomId: room.id,
                    password: normalized,
                  );
                  if (!dialogContext.mounted) return;
                  switch (result.status) {
                    case PasswordRoomJoinStatus.joined:
                      joined = true;
                      Navigator.of(dialogContext).pop();
                      return;
                    case PasswordRoomJoinStatus.incorrectPassword:
                      final remaining = result.attemptsRemaining;
                      final reachedLimit = remaining != null && remaining <= 0;
                      final message = reachedLimit
                          ? strings.text(
                              'بلغت الحد الأقصى: ثلاث محاولات خلال ثماني دقائق. انتظر ثم حاول لاحقاً.',
                            )
                          : strings.text(
                              remaining == null
                                  ? 'كلمة المرور خاطئة. أعد المحاولة.'
                                  : 'كلمة المرور خاطئة. لديك {count} محاولات متبقية خلال ثماني دقائق.',
                              {'count': remaining},
                            );
                      setState(() {
                        checking = false;
                        terminalError = reachedLimit;
                        errorMessage = message;
                        attemptsRemaining = remaining;
                      });
                      Accessibility.announce(dialogContext, message);
                      if (!reachedLimit) {
                        FocusScope.of(dialogContext)
                            .requestFocus(passwordFocusNode);
                      }
                      return;
                    case PasswordRoomJoinStatus.attemptLimit:
                      final message = strings.text(
                        'بلغت الحد الأقصى: ثلاث محاولات خلال ثماني دقائق. انتظر ثم حاول لاحقاً.',
                      );
                      setState(() {
                        checking = false;
                        terminalError = true;
                        errorMessage = message;
                        attemptsRemaining = 0;
                      });
                      Accessibility.announce(dialogContext, message);
                      return;
                    case PasswordRoomJoinStatus.roomAttemptLimit:
                      // سقف الغرفة لا سقف اللاعب: نُبقي المحاولة متاحة كي لا
                      // نعاقب من لم يُخطئ، لكن لا نُوهمه أن الخطأ خطؤه.
                      final message = strings.text(
                        'الغرفة مزدحمة بمحاولات كثيرة الآن. انتظر دقيقتين ثم أعد المحاولة.',
                      );
                      setState(() {
                        checking = false;
                        terminalError = true;
                        errorMessage = message;
                      });
                      Accessibility.announce(dialogContext, message);
                      return;
                    case PasswordRoomJoinStatus.blocked:
                      errorMessage = strings.text(
                        'أنت محظور شخصيًا من طرف {name}.',
                        {'name': room.ownerDisplayName},
                      );
                    case PasswordRoomJoinStatus.banned:
                      errorMessage = strings.text('أنت محظور من هذه الغرفة.');
                    case PasswordRoomJoinStatus.ownerFriendsOnly:
                      errorMessage = strings.text(
                        'الغرفة متاحة للأصدقاء فقط وفق إعدادات خصوصية المالك.',
                      );
                    case PasswordRoomJoinStatus.notFound:
                      errorMessage = strings.text('لم تعد هذه الغرفة متاحة.');
                    case PasswordRoomJoinStatus.roomFull:
                      errorMessage = strings.text(
                        'الغرفة ممتلئة (الحد الأقصى 10 أعضاء).',
                      );
                    case PasswordRoomJoinStatus.unavailable:
                      errorMessage = strings.text(
                        'تعذر التحقق من رمز الغرفة حالياً. تحقق من الإنترنت ثم حاول مجدداً.',
                      );
                  }
                  final isRetryable =
                      result.status == PasswordRoomJoinStatus.unavailable;
                  setState(() {
                    checking = false;
                    terminalError = !isRetryable;
                  });
                  Accessibility.announce(dialogContext, errorMessage!);
                  if (isRetryable) {
                    FocusScope.of(dialogContext)
                        .requestFocus(passwordFocusNode);
                  }
                } catch (error) {
                  if (!dialogContext.mounted) return;
                  final message = error is StateError
                      ? error.message
                      : AppStrings.of(dialogContext)
                            .text('تعذر التحقق من رمز الغرفة. حاول مرة أخرى.');
                  setState(() {
                    checking = false;
                    errorMessage = message;
                  });
                  Accessibility.announce(dialogContext, message);
                  FocusScope.of(dialogContext).requestFocus(passwordFocusNode);
                }
              }

              final statusText = checking
                  ? AppStrings.of(dialogContext)
                        .text('جارٍ التحقق من رمز الغرفة.')
                  : errorMessage;
              return AlertDialog(
                title: Text(
                  AppStrings.of(dialogContext).text('غرفة بكلمة مرور'),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: passwordController,
                      focusNode: passwordFocusNode,
                      obscureText: true,
                      autofocus: true,
                      enabled: !checking && !terminalError,
                      maxLength: 16,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => unawaited(submit()),
                      decoration: InputDecoration(
                        labelText: AppStrings.of(dialogContext)
                            .text('اكتب رمز الغرفة'),
                      ),
                    ),
                    if (statusText != null)
                      Semantics(
                        liveRegion: true,
                        container: true,
                        label: statusText,
                        child: ExcludeSemantics(child: Text(statusText)),
                      ),
                    if (attemptsRemaining != null && attemptsRemaining! > 0)
                      Text(
                        AppStrings.of(dialogContext).text(
                          'المحاولات المتبقية: {count}',
                          {'count': attemptsRemaining!},
                        ),
                      ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: checking
                        ? null
                        : () => Navigator.of(dialogContext).pop(),
                    child: Text(AppStrings.of(dialogContext).text('إلغاء')),
                  ),
                  FilledButton(
                    onPressed: checking || terminalError
                        ? null
                        : () => unawaited(submit()),
                    child: checking
                        ? Semantics(
                            label: AppStrings.of(dialogContext)
                                .text('جارٍ التحقق'),
                            child: const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : Text(AppStrings.of(dialogContext).text('دخول')),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      passwordFocusNode.dispose();
      passwordController.dispose();
    }
    if (!joined || !mounted || !context.mounted) return;
    // **الغرفة القديمة تُترك قبل فتح الجديدة.**
    // الانضمام بكلمة المرور ينشئ العضوية على الخادم مباشرة، فبلا هذا السطر
    // يصير المستخدم عضواً في غرفتين: صوته في الأولى، ونبضه في الثانية،
    // وذاكرة الاستعادة تحمل أياً منهما. والقائمة تنتظر هنا بعد نجاح التحقق
    // لا قبله — فالخروج قبل كلمة المرور يُخرج من لم يدخل بعد.
    await leaveActiveRoomBeforeJoining(ref: ref, targetRoomId: room.id);
    if (!mounted || !context.mounted) return;
    unawaited(
      ref
          .read(audioFeedbackProvider)
          .playRoomEntrySequence(isPrivateOrKnock: true),
    );
    Accessibility.announce(
      context,
      AppStrings.of(context)
          .text('تفضل. تم فتح الباب. دخلت الغرفة {room}.', {'room': room.name}),
    );
    await context.push('${AppRoutes.rooms}/${room.id}');
  }

  Future<void> _knockAndWait(BuildContext context, Room room) async {
    if (_knockingRoomId != null) {
      return;
    }
    setState(() => _knockingRoomId = room.id);
    try {
      unawaited(ref.read(audioFeedbackProvider).play(AppSound.doorKnock));
      final result = await ref
          .read(roomsControllerProvider.notifier)
          .requestToJoin(
            roomId: room.id,
            user: ref.read(authControllerProvider).user!,
          );
      unawaited(
        AndroidLogService.joinOutcome(
          operation: 'request_room_entry',
          roomId: room.id,
          roomType: room.type.name,
          privacy: room.privacy.name,
          outcome: result.name,
        ),
      );
      if (!mounted || !context.mounted) {
        return;
      }
      unawaited(ref.read(audioFeedbackProvider).play(AppSound.doorKnock));
      if (result == RoomJoinResult.alreadyMember) {
        setState(() => _knockingRoomId = null);
        // **نفصل من الغرفة السابقة قبل الدخول (إصلاح v7):** بلا هذا يبقى
        // الداخل عضواً في غرفتين حتى تطرده مهلة الـ70 ثانية من القديمة،
        // فيُسجَّل خروجه منها «فقد اتصال» وتنتقل ملكيتها بمسار الطرد إن
        // كان مالكها.
        await leaveActiveRoomBeforeJoining(ref: ref, targetRoomId: room.id);
        if (!mounted || !context.mounted) {
          return;
        }
        unawaited(
          ref
              .read(audioFeedbackProvider)
              .playRoomEntrySequence(isPrivateOrKnock: true),
        );
        Accessibility.announce(
          context,
          AppStrings.of(context)
              .text('تم فتح الباب. دخلت الغرفة {room}.', {'room': room.name}),
        );
        if (context.mounted) {
          await context.push('${AppRoutes.rooms}/${room.id}');
        }
        return;
      }
      if (result != RoomJoinResult.knockSubmitted) {
        setState(() => _knockingRoomId = null);
        final message = switch (result) {
          RoomJoinResult.alreadyMember => 'أنت موجود بالفعل في هذه الغرفة.',
          RoomJoinResult.banned => 'أنت محظور من هذه الغرفة.',
          RoomJoinResult.blockedByOwner =>
            'لا يمكنك الانضمام إلى هذه الغرفة لأن مالكها قام بحظرك.',
          RoomJoinResult.ownerFriendsOnly => 'لا يمكنك الانضمام إلى هذه الغرفة بسبب إعدادات خصوصية المالك. الغرفة متاحة للأصدقاء فقط.',
          RoomJoinResult.notFound => 'لم تعد هذه الغرفة متاحة.',
          RoomJoinResult.roomFull => 'الغرفة ممتلئة (الحد الأقصى 10 أعضاء).',
          RoomJoinResult.joined => 'الغرفة عامة ويمكنك الانضمام إليها مباشرة.',
          RoomJoinResult.knockRequired => 'هذه الغرفة تحتاج إلى دق الباب.',
          RoomJoinResult.passwordRequired => 'هذه الغرفة تحتاج إلى رمز.',
          RoomJoinResult.knockSubmitted => '',
        };
        Accessibility.announce(context, AppStrings.of(context).text(message));
        return;
      }
      setState(() => _knockingRoomId = null);
      // **نافذة الانتظار هي المصدر الواحد لكل نهايات الانتظار الآن.**
      //
      // أُزيل من هذه الشاشة: مستمع `roomJoinRequestProvider` داخل `build`،
      // ومؤقّت محلي، ودالتا `_enterApprovedRoom` و`_handleWaitingRequest`.
      // الثلاثة كانت نسخة ثالثة من منطق صار له موضع واحد في
      // `knock_wait_dialog.dart` — تُستدعى من هنا ومن شاشتي الأصدقاء سواء.
      final outcome = await showKnockWaitDialog(
        context,
        roomId: room.id,
        roomName: room.name,
        ownerDisplayName: room.ownerDisplayName,
      );
      if (!mounted || !context.mounted) return;
      if (outcome == KnockWaitOutcome.entered) {
        // **الفصل من الغرفة السابقة عند فتح الباب لا قبل دقّه (إصلاح v7):**
        // فلو انفصلنا عند الدقّ لخسر من رُفض طلبه أو سحبه غرفته بلا سبب،
        // ولو تأخرنا بعد الدخول لبقيت عضوية مزدوجة حتى مهلة الطرد.
        await leaveActiveRoomBeforeJoining(ref: ref, targetRoomId: room.id);
        if (!mounted || !context.mounted) return;
        unawaited(
          ref
              .read(audioFeedbackProvider)
              .playRoomEntrySequence(isPrivateOrKnock: true),
        );
        await context.push('${AppRoutes.rooms}/${room.id}');
      }
    } catch (error, stackTrace) {
      unawaited(
        AndroidLogService.joinFailure(
          operation: 'request_room_entry',
          roomId: room.id,
          roomType: room.type.name,
          privacy: room.privacy.name,
          error: error,
          stackTrace: stackTrace,
        ),
      );
      developer.log(
        'knock_request failed type=${error.runtimeType}',
        name: 'GamePlanetJoin',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted && context.mounted) {
        setState(() => _knockingRoomId = null);
        Accessibility.announce(
          context,
          AppStrings.of(context).text('تعذر إرسال طلب الدخول. حاول مرة أخرى.'),
        );
      }
    }
  }

  Future<void> _showRoomMembers(BuildContext context, Room room) {
    return showGamePlanetDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => RoomMembersDialog(room: room),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final allRooms = ref.watch(roomsControllerProvider);
    final relationships = user == null
        ? const <Friendship>[]
        : ref.watch(friendshipsProvider(user.id)).asData?.value ??
              const <Friendship>[];
    final blockedUserIds = relationships
        .where(
          (item) =>
              item.status == FriendshipStatus.blocked ||
              item.status == FriendshipStatus.blockedByOther,
        )
        .map((item) => item.user.id)
        .toSet();
    final visibleRooms = allRooms
        .where((room) => !blockedUserIds.contains(room.ownerId))
        .toList(growable: false);
    final activeTableType = _selectedTableType;
    final filteredRooms = activeTableType == null
        ? visibleRooms
        : visibleRooms
              .where((room) => room.type == activeTableType)
              .toList(growable: false);
    final rooms = filteredRooms;
    final isTableList = activeTableType != null;
    final languageCode = Localizations.localeOf(context).languageCode;
    final availableGames = gameCatalog
        .where(
          (game) =>
              game.availability == GameAvailability.available &&
              game.roomType != null,
        )
        .toList(growable: false);
    final selectedGame = activeTableType == null
        ? null
        : GameRegistry.byRoomType(activeTableType);
    final roomCounts = <RoomTableType, int>{
      for (final game in availableGames)
        game.roomType!: visibleRooms
            .where((room) => room.type == game.roomType)
            .length,
    };
    return GamePlanetScaffold(
      title: isTableList
          ? selectedGame?.titleFor(languageCode) ??
                AppStrings.of(context).text('الانضمام إلى غرفة')
          : AppStrings.of(context).text('الانضمام إلى غرفة'),
      showBackButton: true,
      onBack: widget.tableType != null || activeTableType == null
          ? null
          : () => setState(() => _selectedTableType = null),
      body: isTableList
          ? _TableList(
              rooms: rooms,
              gameTitle: selectedGame?.titleFor(languageCode),
              emptyLabel: selectedGame == null
                  ? null
                  : AppStrings.of(context).text('لا توجد غرف {name} حالياً.', {
                      'name': selectedGame.titleFor(languageCode),
                    }),
              onOpen: (room) => _openRoom(context, room),
              // الإنشاء له مدخل مستقل في الرئيسية؛ شاشة الانضمام تعرض الغرف فقط.
              onCreate: null,
              knockingRoomId: _knockingRoomId,
              joiningRoomId: _joiningRoomId,
              onShowMembers: (room) => _showRoomMembers(context, room),
            )
          : _RoomTypeList(
              games: availableGames,
              roomCounts: roomCounts,
              onOpenRooms: (type) => setState(() => _selectedTableType = type),
            ),
    );
  }
}

class _RoomTypeList extends StatelessWidget {
  const _RoomTypeList({
    required this.games,
    required this.roomCounts,
    required this.onOpenRooms,
  });

  final List<GameDefinition> games;
  final Map<RoomTableType, int> roomCounts;
  final ValueChanged<RoomTableType> onOpenRooms;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (final game in games) ...[
          _GameTypeCard(
            game: game,
            count: roomCounts[game.roomType] ?? 0,
            languageCode: languageCode,
            onTap: () => onOpenRooms(game.roomType!),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _GameTypeCard extends StatelessWidget {
  const _GameTypeCard({
    required this.game,
    required this.count,
    required this.languageCode,
    required this.onTap,
  });

  final GameDefinition game;
  final int count;
  final String languageCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gameTitle = game.titleFor(languageCode);
    final label = '$gameTitle $count';
    final gp = context.gp;
    final theme = Theme.of(context);
    final iconData = _iconFor(game.roomType);

    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: GpCard(
          padding: EdgeInsets.zero,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: GpRadius.rLg,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: GpSpace.md,
                  vertical: GpSpace.md,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer.withValues(
                          alpha: context.gpIsDark ? 0.35 : 0.7,
                        ),
                        borderRadius: GpRadius.rMd,
                      ),
                      child: Icon(
                        iconData,
                        size: 26,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: GpSpace.md),
                    Expanded(
                      child: Text(
                        gameTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    GpStatusPill(
                      compact: true,
                      label: '$count',
                      icon: Icons.meeting_room_outlined,
                      color: count > 0 ? gp.online : gp.offline,
                    ),
                    const SizedBox(width: GpSpace.sm),
                    Icon(
                      Directionality.of(context) == TextDirection.rtl
                          ? Icons.chevron_left
                          : Icons.chevron_right,
                      color: theme.colorScheme.outline,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // مصدر واحد للأيقونة: تسجيل اللعبة. النسخة الثانية هنا كانت تنحرف عن
  // الأولى مع كل لعبة جديدة.
  IconData _iconFor(RoomTableType? type) => type == null
      ? Icons.extension_outlined
      : ImportedGamesRegistry.roomIconFor(type);
}

class _TableList extends StatelessWidget {
  const _TableList({
    required this.rooms,
    this.gameTitle,
    required this.emptyLabel,
    required this.onOpen,
    required this.onCreate,
    required this.knockingRoomId,
    required this.joiningRoomId,
    required this.onShowMembers,
  });

  final List<Room> rooms;
  final String? gameTitle;
  final String? emptyLabel;
  final ValueChanged<Room> onOpen;
  final VoidCallback? onCreate;
  final String? knockingRoomId;
  final String? joiningRoomId;
  final ValueChanged<Room> onShowMembers;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (onCreate != null) ...[
          ElevatedButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add_circle_outline),
            label: Text(
              gameTitle == null
                  ? AppStrings.of(context).text('إنشاء غرفة')
                  : AppStrings.of(context)
                        .text('إنشاء غرفة {name}', {'name': gameTitle!}),
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (rooms.isEmpty)
          GpEmptyState(
            icon: Icons.meeting_room_outlined,
            title:
                emptyLabel ?? AppStrings.of(context).text('لا توجد غرف دردشة.'),
          )
        else
          for (final room in rooms)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _TableCard(
                room: room,
                // الانتظار لم يعد مؤشّراً على بطاقة الغرفة: صارت النافذة
                // تُغطّي الشاشة أثناءه، فلا معنى لحالة «منتظر» على بطاقة
                // لا يراها أحد.
                isWaiting: false,
                isKnocking: knockingRoomId == room.id,
                isJoining: joiningRoomId == room.id,
                onOpen: () => onOpen(room),
                onShowMembers: () => onShowMembers(room),
              ),
            ),
      ],
    );
  }
}

class _TableCard extends StatelessWidget {
  const _TableCard({
    required this.room,
    required this.isWaiting,
    required this.isKnocking,
    required this.isJoining,
    required this.onOpen,
    required this.onShowMembers,
  });

  final Room room;
  final bool isWaiting;
  final bool isKnocking;
  final bool isJoining;
  final VoidCallback onOpen;
  final VoidCallback onShowMembers;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final gp = context.gp;
    final isDark = theme.brightness == Brightness.dark;
    final languageCode = Localizations.localeOf(context).languageCode;
    final game = GameRegistry.byRoomType(room.type);
    final gameTitle = game?.titleFor(languageCode);
    // السؤال المباشر للسجلّ، لا نفي الألعاب المدمجة: `type != goalball &&
    // type != ninetyNine && type != voiceTable` يبدو مكافئاً اليوم لكنه ينهار
    // صامتاً متى أُضيفت لعبة مدمجة رابعة — تُصنَّف «مستوردة» بلا أن يمسّها أحد.
    final isImportedGame = ImportedGamesRegistry.byRoomType(room.type) != null;
    final ownerLabel = strings.text('المالك: {owner}.', {
      'owner': room.ownerDisplayName,
    });
    final localizedRoomName = strings.text(room.name);
    final localizedTopic = strings.text(room.topic);

    final privacySemantic = room.isPasswordProtected
        ? strings.text('خاصة بكلمة مرور')
        : room.privacy == RoomPrivacy.private
        ? strings.text('خاصة بالاستئذان')
        : strings.text('عامة');

    final gameStatusSemantic = room.isGameActive
        ? strings.text('قيد اللعب')
        : strings.text('قيد الانتظار');

    final baseLabel = isJoining
        ? strings.text('غرفة {room}. جار الانضمام إلى الغرفة.', {
            'room': localizedRoomName,
          })
        : isKnocking
        ? strings.text('غرفة {room}. يجري دق الباب، يرجى الانتظار.', {
            'room': localizedRoomName,
          })
        : isWaiting
        ? strings.text('غرفة {room}. يرجى انتظار المالك ريثما يفتح لك الباب.', {
            'room': localizedRoomName,
          })
        : room.type == RoomTableType.goalball
        ? strings.text(
            'غرفة كرة الهدف {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.',
            {
              'room': localizedRoomName,
              'privacy': privacySemantic,
              'state': gameStatusSemantic,
              'count': room.visibleMemberCount,
            },
          )
        : room.type == RoomTableType.ninetyNine
        ? strings.text(
            'غرفة 99 {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.',
            {
              'room': localizedRoomName,
              'privacy': privacySemantic,
              'state': gameStatusSemantic,
              'count': room.visibleMemberCount,
            },
          )
        : isImportedGame
        ? strings.text(
            'غرفة {game} {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.',
            {
              'game': gameTitle,
              'room': localizedRoomName,
              'privacy': privacySemantic,
              'state': gameStatusSemantic,
              'count': room.visibleMemberCount,
            },
          )
        : strings.text(
            'غرفة {room} {privacy} {state}. الموضوع: {topic}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.',
            {
              'room': localizedRoomName,
              'privacy': privacySemantic,
              'state': gameStatusSemantic,
              'topic': localizedTopic,
              'count': room.visibleMemberCount,
            },
          );
    final label = isJoining || isKnocking || isWaiting
        ? baseLabel
        : '$baseLabel $ownerLabel';

    final roomTitleText = strings.text(
      room.type == RoomTableType.goalball
          ? 'غرفة كرة الهدف {room}'
          : room.type == RoomTableType.ninetyNine
          ? 'غرفة 99 {room}'
          : isImportedGame
          ? 'غرفة {game} {room}'
          : 'غرفة {room}',
      {'game': gameTitle, 'room': localizedRoomName},
    );

    // الأيقونة من السجلّ لا من نوع الطاولة: كل لعبة مستوردة تُعلن أيقونتها في
    // تسجيلها. وكانت هذه الحالة الثالثة تُعطي كل لعبة مستوردة `extension`
    // العامة — أي أن اللعبة تظهر بأيقونة لا تملك تغييرها، بخلاف شاشة الإنشاء
    // التي تقرأ `roomIconFor` منذ البداية.
    final roomIcon = ImportedGamesRegistry.roomIconFor(room.type);

    final (privacyLabel, privacyIcon, privacyColor) = room.isPasswordProtected
        ? (
            strings.text('خاصة بكلمة مرور'),
            Icons.lock_outline,
            theme.colorScheme.secondary,
          )
        : room.privacy == RoomPrivacy.private
        ? (
            strings.text('خاصة بالاستئذان'),
            Icons.door_sliding_outlined,
            gp.warning,
          )
        : (strings.text('عامة'), Icons.public, gp.online);

    final gameStatusColor = room.isGameActive
        ? gp.online
        : (isDark ? Colors.white60 : Colors.black54);
    final gameStatusIcon = room.isGameActive
        ? Icons.sports_esports_outlined
        : Icons.hourglass_empty_rounded;

    final inProgressAction = isJoining || isKnocking || isWaiting;

    return Semantics(
      button: true,
      label: label,
      onTap: inProgressAction ? null : onOpen,
      onLongPress: onShowMembers,
      onLongPressHint: strings.text('عرض أعضاء الغرفة'),
      child: ExcludeSemantics(
        child: GpCard(
          padding: EdgeInsets.zero,
          glowColor: inProgressAction ? gp.online : null,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: inProgressAction ? null : onOpen,
              onLongPress: onShowMembers,
              borderRadius: GpRadius.rLg,
              child: Padding(
                padding: const EdgeInsets.all(GpSpace.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: privacyColor.withValues(
                              alpha: isDark ? 0.20 : 0.12,
                            ),
                            borderRadius: GpRadius.rSm,
                          ),
                          child: Icon(roomIcon, size: 22, color: privacyColor),
                        ),
                        const SizedBox(width: GpSpace.sm),
                        Expanded(
                          child: Text(
                            roomTitleText,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GpStatusPill(
                          compact: true,
                          label: privacyLabel,
                          icon: privacyIcon,
                          color: privacyColor,
                        ),
                      ],
                    ),
                    if (inProgressAction) ...[
                      const SizedBox(height: GpSpace.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: GpSpace.sm,
                          vertical: GpSpace.xs,
                        ),
                        decoration: BoxDecoration(
                          color: gp.online.withValues(
                            alpha: isDark ? 0.15 : 0.10,
                          ),
                          borderRadius: GpRadius.rSm,
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: gp.online,
                              ),
                            ),
                            const SizedBox(width: GpSpace.xs),
                            Expanded(
                              child: Text(
                                isJoining
                                    ? strings.text('جار الانضمام إلى الغرفة.')
                                    : isKnocking
                                    ? strings.text(
                                        'يجري دق الباب، يرجى الانتظار.',
                                      )
                                    : strings.text(
                                        'يرجى انتظار المالك ريثما يفتح لك الباب.',
                                      ),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: gp.online,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else if (room.topic.isNotEmpty &&
                        room.topic != room.name) ...[
                      const SizedBox(height: GpSpace.xs),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 48),
                        child: Text(
                          strings.text('الموضوع: {topic}', {
                            'topic': localizedTopic,
                          }),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    const SizedBox(height: GpSpace.sm),
                    Row(
                      children: [
                        GpStatusPill(
                          compact: true,
                          label: '${room.visibleMemberCount}',
                          icon: Icons.group_outlined,
                          color: gp.online,
                        ),
                        const SizedBox(width: GpSpace.xs),
                        GpStatusPill(
                          compact: true,
                          label: gameStatusSemantic,
                          icon: gameStatusIcon,
                          color: gameStatusColor,
                        ),
                        const SizedBox(width: GpSpace.sm),
                        Expanded(
                          child: Text(
                            ownerLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          Directionality.of(context) == TextDirection.rtl
                              ? Icons.chevron_left
                              : Icons.chevron_right,
                          size: 18,
                          color: theme.colorScheme.outline,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RoomMembersDialog extends ConsumerWidget {
  const RoomMembersDialog({super.key, required this.room});

  final Room room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final gp = context.gp;
    final isDark = theme.brightness == Brightness.dark;

    final roomAsync = ref.watch(roomDetailsProvider(room.id));
    final liveRoom = roomAsync.asData?.value ?? room;
    final members = liveRoom.members.isNotEmpty
        ? liveRoom.members
        : room.members;
    final localizedRoomName = strings.text(room.name);
    final dialogTitle = strings.text('أعضاء غرفة {room}', {
      'room': localizedRoomName,
    });
    final headingSemantics = strings.text(
      'أعضاء غرفة {room}، العدد: {count}.',
      {'room': localizedRoomName, 'count': members.length},
    );

    return Dialog(
      backgroundColor: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: GpRadius.rXl),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Semantics(
        container: true,
        label: headingSemantics,
        child: Padding(
          padding: const EdgeInsets.all(GpSpace.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: gp.online.withValues(alpha: isDark ? 0.20 : 0.12),
                      borderRadius: GpRadius.rMd,
                    ),
                    child: Icon(
                      Icons.groups_rounded,
                      color: gp.online,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: GpSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dialogTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          strings.text('عدد الأعضاء: {count}', {
                            'count': members.length,
                          }),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GpStatusPill(
                    compact: true,
                    label: '${members.length}',
                    icon: Icons.person_outline,
                    color: gp.online,
                  ),
                ],
              ),
              const SizedBox(height: GpSpace.md),
              const Divider(height: 1),
              const SizedBox(height: GpSpace.sm),
              // Members list
              if (roomAsync.isLoading && members.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: GpSpace.xl),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        ),
                        const SizedBox(height: GpSpace.md),
                        Text(
                          strings.text('جارٍ تحميل أعضاء الغرفة...'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (members.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: GpSpace.xl),
                  child: Center(
                    child: Text(
                      strings.text('لا يوجد أعضاء في هذه الغرفة حالياً.'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                  ),
                )
              else
                Flexible(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: members.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final member = members[index];
                        final isOwner = liveRoom.isOwner(member.userId);
                        final isHost = member.role == RoomMemberRole.host;
                        final isListener = member.isGameListener;

                        final roleLabel = isOwner
                            ? strings.text('المالك')
                            : isHost
                            ? strings.text('مضيف')
                            : isListener
                            ? strings.text('مستمع')
                            : strings.text('عضو');

                        final roleColor = isOwner
                            ? Colors.amber
                            : isHost
                            ? theme.colorScheme.primary
                            : isListener
                            ? theme.colorScheme.secondary
                            : gp.online;

                        final roleIcon = isOwner
                            ? Icons.star_rounded
                            : isHost
                            ? Icons.shield_outlined
                            : isListener
                            ? Icons.headphones_outlined
                            : Icons.person_outline;

                        final initial = member.displayName.trim().isNotEmpty
                            ? member.displayName
                                  .trim()
                                  .characters
                                  .first
                                  .toUpperCase()
                            : '?';

                        return Semantics(
                          label: strings.text('{name}، {role}', {
                            'name': member.displayName,
                            'role': roleLabel,
                          }),
                          child: ExcludeSemantics(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: GpSpace.sm,
                                horizontal: GpSpace.xs,
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: roleColor.withValues(
                                      alpha: isDark ? 0.25 : 0.15,
                                    ),
                                    child: Text(
                                      initial,
                                      style: TextStyle(
                                        color: roleColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: GpSpace.md),
                                  Expanded(
                                    child: Text(
                                      member.displayName,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: GpSpace.sm),
                                  GpStatusPill(
                                    compact: true,
                                    label: roleLabel,
                                    icon: roleIcon,
                                    color: roleColor,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              const SizedBox(height: GpSpace.md),
              const Divider(height: 1),
              const SizedBox(height: GpSpace.md),
              // Close button
              FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, size: 18),
                label: Text(strings.text('إغلاق')),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: GpRadius.rMd),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
