import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/audio/voice_recorder_service.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/voice/voice_storage_service.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/models/direct_message.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/data/user_profile_repository.dart';
import '../../social/data/social_repository.dart';
import 'voice_message_card.dart';
import '../../../core/accessibility/modal_accessibility.dart';

class DirectChatScreen extends ConsumerStatefulWidget {
  const DirectChatScreen({super.key, required this.peerUserId});

  final String peerUserId;

  @override
  ConsumerState<DirectChatScreen> createState() => _DirectChatScreenState();
}

class _DirectChatScreenState extends ConsumerState<DirectChatScreen> {
  final _messageController = TextEditingController();
  final _messageFocusNode = FocusNode(debugLabel: 'direct-message-composer');
  bool _isSending = false;
  bool _isRecordingVoice = false;
  Set<String> _listenedMessageIds = {};

  @override
  void initState() {
    super.initState();
    _loadListenedMessages();
  }

  Future<void> _loadListenedMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('listened_voice_messages') ?? [];
    if (mounted) {
      setState(() => _listenedMessageIds = list.toSet());
    }
  }

  Future<void> _markListened(String conversationId, String messageId) async {
    if (!_listenedMessageIds.contains(messageId)) {
      setState(() => _listenedMessageIds.add(messageId));
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        'listened_voice_messages',
        _listenedMessageIds.toList(),
      );
    }
    unawaited(
      ref
          .read(socialRepositoryProvider)
          .markVoiceMessageListened(
            conversationId: conversationId,
            messageId: messageId,
          )
          .catchError((_) {}),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _messageFocusNode.dispose();
    super.dispose();
  }

  Future<void> _send(AppUser sender, AppUser peer) async {
    if (_isSending || _isRecordingVoice) return;
    final normalized = _messageController.text.trim();
    if (normalized.isEmpty) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('اكتب رسالة قبل الإرسال.'),
      );
      return;
    }
    if (normalized.runes.length > 300) {
      Accessibility.announce(
        context,
        AppStrings.of(context)
            .text('لا يمكن أن تتجاوز الرسالة الخاصة 300 حرفاً.'),
      );
      return;
    }
    // ردّ فوري ولحظي **بلا إعلان نجاح**: تفريغ الحقل وإعادة التركيز وتعطيل
    // الإرسال. أمّا الصوت والإعلان فبعد `await` لا قبله — لأن `messageSent`
    // صوت **نجاح** لا بدء، وإعلان «تم الإرسال» قبل الكتابة ثم فشلها يُنتج
    // لقارئ الشاشة **إفادة كاذبة يتبعها تناقض**: «تم الإرسال» ثم «تعذّر».
    // (ونفس القاعدة المكتوبة في نواة القرارات: كل نجاح مُعلَن أوسع من أثره = عطل.)
    unawaited(HapticFeedback.lightImpact());
    _messageController.clear();
    _messageFocusNode.requestFocus();
    setState(() => _isSending = true);
    try {
      await ref
          .read(socialRepositoryProvider)
          .sendDirectMessage(sender: sender, recipient: peer, body: normalized);
      if (mounted) {
        unawaited(ref.read(audioFeedbackProvider).play(AppSound.messageSent));
        Accessibility.announce(
          context,
          AppStrings.of(context).text('تم إرسال الرسالة بنجاح.'),
        );
      }
    } on StateError catch (error) {
      if (mounted) {
        _messageController.text = normalized;
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(error.message),
        );
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        _messageController.text = normalized;
        Accessibility.announce(
          context,
          AppStrings.of(context)
              .errorText('${error.code}: ${error.message ?? ''}'),
        );
      }
    } catch (_) {
      if (mounted) {
        _messageController.text = normalized;
        Accessibility.announce(
          context,
          AppStrings.of(context)
              .text('تعذر إرسال الرسالة. يرجى المحاولة لاحقاً.'),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _startVoiceRecording() async {
    if (_isSending || _isRecordingVoice) return;
    // كتم قارئ الشاشة وإيقاف أي نطق صوتي جارٍ
    Accessibility.announce(context, '');
    // اهتزاز حسي متوسط لتأكيد بدء التسجيل بدون صوت
    unawaited(HapticFeedback.mediumImpact());
    setState(() => _isRecordingVoice = true);

    final started = await ref.read(voiceRecorderServiceProvider).start();
    if (!started && mounted) {
      setState(() => _isRecordingVoice = false);
      Accessibility.announce(
        context,
        AppStrings.of(context)
            .text('تعذر إكمال العملية. حاول مرة أخرى.'),
      );
    }
  }

  Future<void> _stopAndSendVoiceRecording(AppUser sender, AppUser peer) async {
    if (!_isRecordingVoice) return;
    // اهتزاز حسي متوسط لتأكيد إنهاء التسجيل
    unawaited(HapticFeedback.mediumImpact());
    setState(() => _isRecordingVoice = false);

    final recorded = await ref.read(voiceRecorderServiceProvider).stop();
    if (recorded == null || recorded.durationMs < 1000) {
      if (mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context)
              .text('تم إلغاء التسجيل لأن المدة قصيرة جداً.'),
        );
      }
      return;
    }

    // بلا إعلان نجاح هنا: الصوت والإعلان بعد `await` (انظر `_send`).
    setState(() => _isSending = true);
    try {
      await ref.read(socialRepositoryProvider).sendVoiceMessage(
            sender: sender,
            recipient: peer,
            audioBytes: recorded.bytes,
            durationMs: recorded.durationMs,
          );
      if (mounted) {
        unawaited(ref.read(audioFeedbackProvider).play(AppSound.messageSent));
        Accessibility.announce(
          context,
          AppStrings.of(context).text('تم إرسال الرسالة بنجاح.'),
        );
      }
    } on StateError catch (error) {
      // ── سبب الرفض يُقال، لا يُبتلع ──────────────────────────────────
      //
      // **العطل الذي يُغلق:** `sendVoiceMessage` يرفع المقطع ثم يعقد معاملة
      // Firestore، والمعاملة ترفع `StateError` برسالة مفهومة («لا يمكن
      // المراسلة قبل قبول الصداقة»، «لا يمكنك إرسال رسالة إلى هذا
      // المستخدم»). وكان `catch (_)` هنا يمحوها ويقول «تعذر إرسال الرسالة»،
      // فيسمع الكفيف نصّاً عامّاً لا يدلّه على فعل: هل الشبكة؟ أم أن الآخر
      // حظره؟ أم أن الصداقة لم تُقبل؟ والرسالة النصية في `_send` تُعلن السبب
      // — فكان الصوت أسوأ حالاً من النص في الشاشة نفسها.
      if (mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(error.message),
        );
      }
    } catch (_) {
      if (mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context)
              .text('تعذر إرسال الرسالة. يرجى المحاولة لاحقاً.'),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final strings = AppStrings.of(context);
    if (user == null) {
      return GamePlanetScaffold(
        title: strings.text('إرسال رسالة'),
        showBackButton: true,
        body: Center(child: Text(strings.text('يجب تسجيل الدخول للمراسلة.'))),
      );
    }
    final peerAsync = ref.watch(userProfileByIdProvider(widget.peerUserId));
    return peerAsync.when(
      loading: () => GamePlanetScaffold(
        title: strings.text('إرسال رسالة'),
        showBackButton: true,
        body: Semantics(
          liveRegion: true,
          label: strings.text('جارٍ تحميل ملف الصديق.'),
          child: const Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (_, _) => GamePlanetScaffold(
        title: strings.text('إرسال رسالة'),
        showBackButton: true,
        body: Semantics(
          liveRegion: true,
          child: Center(child: Text(strings.text('تعذر تحميل ملف الصديق.'))),
        ),
      ),
      data: (peer) {
        if (peer == null) {
          return GamePlanetScaffold(
            title: strings.text('إرسال رسالة'),
            showBackButton: true,
            body: Center(child: Text(strings.text('هذا الملف لم يعد متاحاً.'))),
          );
        }
        final conversationId = socialConversationId(user.id, peer.id);
        ref.listen<AsyncValue<List<DirectMessage>>>(
          directMessagesProvider(conversationId),
          (prev, next) {
            final msgs = next.asData?.value ?? const [];
            for (final msg in msgs) {
              if (msg.recipientId == user.id && !msg.isRead) {
                unawaited(
                  ref
                      .read(socialRepositoryProvider)
                      .markMessageRead(
                        conversationId: conversationId,
                        messageId: msg.id,
                      )
                      .catchError((_) {}),
                );
              }
            }
          },
        );
        final messages = ref.watch(directMessagesProvider(conversationId));
        final rawItems = messages.asData?.value ?? const <DirectMessage>[];
        final items = rawItems
            .where((m) => !m.isDeletedFor(user.id))
            .toList(growable: false);
        if (items.isNotEmpty) {
          unawaited(
            ref
                .read(socialRepositoryProvider)
                .markConversationRead(
                  conversationId: conversationId,
                  userId: user.id,
                )
                .catchError((_) {}),
          );
          for (final msg in items) {
            if (msg.recipientId == user.id && !msg.isRead) {
              unawaited(
                ref
                    .read(socialRepositoryProvider)
                    .markMessageRead(
                      conversationId: conversationId,
                      messageId: msg.id,
                    )
                    .catchError((_) {}),
              );
            }
          }
        }

        final latestVoice = items.where((m) => m.isVoice).lastOrNull;

        return GamePlanetScaffold(
          title: strings.text('إرسال رسالة'),
          showBackButton: true,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (items.isNotEmpty) ...[
                    OutlinedButton.icon(
                      onPressed: () async {
                        await context.push(AppRoutes.directHistory(peer.id));
                        if (mounted) _messageFocusNode.requestFocus();
                      },
                      icon: const Icon(Icons.history_outlined),
                      label: Text(
                        strings.text('الرسائل القديمة ({count})', {
                          'count': items.length,
                        }),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (latestVoice != null) ...[
                    VoiceMessageCard(
                      message: latestVoice,
                      isMine: latestVoice.senderId == user.id,
                      isListened: latestVoice.isListened ||
                          _listenedMessageIds.contains(latestVoice.id),
                      onListened: () => _markListened(conversationId, latestVoice.id),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      focusNode: _messageFocusNode,
                      enabled: !_isSending && !_isRecordingVoice,
                      maxLength: 300,
                      minLines: 3,
                      maxLines: 6,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        labelText: strings.text('اكتب رسالة'),
                        helperText: strings.text('الحد الأقصى: 300 حرفاً.'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Voice Recording Button (Push To Talk)
                  GestureDetector(
                    onLongPressStart: (_) => _startVoiceRecording(),
                    onLongPressEnd: (_) =>
                        _stopAndSendVoiceRecording(user, peer),
                    child: Semantics(
                      button: true,
                      excludeSemantics: _isRecordingVoice,
                      label: strings.text(
                        'تسجيل رسالة صوتية، اضغط مطولاً للتسجيل ثم أفلت للإرسال',
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _isRecordingVoice
                              ? Theme.of(context).colorScheme.errorContainer
                              : Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isRecordingVoice
                                ? Theme.of(context).colorScheme.error
                                : Theme.of(context).colorScheme.primary,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isRecordingVoice
                                  ? Icons.fiber_manual_record
                                  : Icons.mic,
                              color: _isRecordingVoice
                                  ? Theme.of(context).colorScheme.error
                                  : Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _isRecordingVoice
                                  ? strings.text('جارٍ تسجيل رسالة صوتية...')
                                  : strings.text('تسجيل رسالة صوتية، اضغط مطولاً للتسجيل ثم أفلت للإرسال'),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: _isRecordingVoice
                                        ? Theme.of(context).colorScheme.error
                                        : Theme.of(context)
                                            .colorScheme
                                            .onPrimaryContainer,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: (_isSending || _isRecordingVoice)
                              ? null
                              : () => context.pop(),
                          child: Text(strings.text('إلغاء إرسال')),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: (_isSending || _isRecordingVoice)
                              ? null
                              : () => _send(user, peer),
                          child: _isSending
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(strings.text('إرسال')),
                        ),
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
  }
}

class DirectHistoryScreen extends ConsumerStatefulWidget {
  const DirectHistoryScreen({super.key, required this.peerUserId});

  final String peerUserId;

  @override
  ConsumerState<DirectHistoryScreen> createState() =>
      _DirectHistoryScreenState();
}

class _DirectHistoryScreenState extends ConsumerState<DirectHistoryScreen>
    with SingleTickerProviderStateMixin {
  bool _newestFirst = true;
  bool _isDeleting = false;
  bool _isDownloading = false;
  int _lastTabIndex = 0;
  Set<String> _listenedMessageIds = {};
  final Set<String> _selectedMessageIds = <String>{};
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabChange);
    _loadListenedMessages();
  }

  void _handleTabChange() {
    if (_tabController.index == _lastTabIndex) return;
    _lastTabIndex = _tabController.index;
    if (_selectedMessageIds.isNotEmpty && mounted) {
      setState(() => _selectedMessageIds.clear());
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  void _clearSelection({bool announce = false}) {
    if (_selectedMessageIds.isEmpty) return;
    setState(() => _selectedMessageIds.clear());
    if (announce && mounted) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('تم إلغاء التحديد.'),
      );
    }
  }

  void _selectOnLongPress(String messageId, Iterable<DirectMessage> tabItems) {
    final validIds = tabItems.map((m) => m.id).toSet();
    final strings = AppStrings.of(context);
    setState(() {
      _selectedMessageIds.retainWhere(validIds.contains);
      if (_selectedMessageIds.contains(messageId)) {
        _selectedMessageIds.remove(messageId);
      } else {
        _selectedMessageIds.add(messageId);
      }
    });
    Accessibility.announce(
      context,
      _selectedMessageIds.isEmpty
          ? strings.text('تم إلغاء التحديد.')
          : strings.text('تم تحديد الرسالة. المحدد: {count}', {
              'count': _selectedMessageIds.length,
            }),
    );
  }

  void _toggleSelection(String messageId, Iterable<DirectMessage> tabItems) {
    final validIds = tabItems.map((m) => m.id).toSet();
    final strings = AppStrings.of(context);
    final selectedNow = !_selectedMessageIds.contains(messageId);
    setState(() {
      _selectedMessageIds.retainWhere(validIds.contains);
      if (selectedNow) {
        _selectedMessageIds.add(messageId);
      } else {
        _selectedMessageIds.remove(messageId);
      }
    });
    if (_selectedMessageIds.isEmpty) {
      Accessibility.announce(context, strings.text('تم إلغاء التحديد.'));
    } else if (selectedNow) {
      Accessibility.announce(
        context,
        strings.text('تم تحديد الرسالة. المحدد: {count}', {
          'count': _selectedMessageIds.length,
        }),
      );
    } else {
      Accessibility.announce(
        context,
        strings.text('تم إلغاء تحديد الرسالة. المحدد: {count}', {
          'count': _selectedMessageIds.length,
        }),
      );
    }
  }

  void _selectAllInTab(List<DirectMessage> tabItems) {
    setState(() {
      _selectedMessageIds
        ..clear()
        ..addAll(tabItems.map((m) => m.id));
    });
    Accessibility.announce(
      context,
      AppStrings.of(context).text('تم تحديد الرسالة. المحدد: {count}', {
        'count': tabItems.length,
      }),
    );
  }

  Future<void> _loadListenedMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('listened_voice_messages') ?? [];
    if (mounted) {
      setState(() => _listenedMessageIds = list.toSet());
    }
  }

  Future<void> _markListened(String conversationId, String messageId) async {
    if (!_listenedMessageIds.contains(messageId)) {
      setState(() => _listenedMessageIds.add(messageId));
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        'listened_voice_messages',
        _listenedMessageIds.toList(),
      );
    }
    unawaited(
      ref
          .read(socialRepositoryProvider)
          .markVoiceMessageListened(
            conversationId: conversationId,
            messageId: messageId,
          )
          .catchError((_) {}),
    );
  }

  Future<void> _deleteVoiceHistory({
    required String conversationId,
    required String userId,
    required String peerId,
    required String peerName,
  }) async {
    final strings = AppStrings.of(context);
    final confirmed = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          strings.text('هل تريد حذف جميع الرسائل الصوتية مع {name}؟', {
            'name': peerName,
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.text('إلغاء')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.text('نعم')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _isDeleting = true);
    try {
      await ref.read(socialRepositoryProvider).deleteVoiceMessages(
            conversationId: conversationId,
            userId: userId,
            otherUserId: peerId,
          );
      if (!mounted) return;
      Accessibility.announce(
        context,
        strings.text('تم حذف جميع الرسائل الصوتية.'),
      );
    } on StateError catch (error) {
      if (mounted) {
        Accessibility.announce(context, strings.errorText(error.message));
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        Accessibility.announce(
          context,
          strings.errorText('${error.code}: ${error.message ?? ''}'),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  Future<void> _deleteTextHistory({
    required String conversationId,
    required String userId,
    required String peerId,
    required String peerName,
  }) async {
    final strings = AppStrings.of(context);
    final confirmed = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          strings.text('هل تريد حذف جميع الرسائل الكتابية مع {name}؟', {
            'name': peerName,
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.text('إلغاء')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.text('نعم')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _isDeleting = true);
    try {
      await ref.read(socialRepositoryProvider).deleteTextMessages(
            conversationId: conversationId,
            userId: userId,
            otherUserId: peerId,
          );
      if (!mounted) return;
      Accessibility.announce(
        context,
        strings.text('تم حذف جميع الرسائل الكتابية.'),
      );
    } on StateError catch (error) {
      if (mounted) {
        Accessibility.announce(context, strings.errorText(error.message));
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        Accessibility.announce(
          context,
          strings.errorText('${error.code}: ${error.message ?? ''}'),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  Future<void> _deleteSelectedForBoth({
    required String conversationId,
    required String userId,
    required String peerId,
    required List<DirectMessage> selectedItems,
  }) async {
    if (selectedItems.isEmpty || _isDeleting || _isDownloading) return;
    final strings = AppStrings.of(context);
    final confirmed = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          selectedItems.length == 1
              ? strings.text('هل تريد حذف هذه الرسالة من عند الطرفين؟')
              : strings.text('هل تريد حذف {count} رسائل محددة من عند الطرفين؟', {
                  'count': selectedItems.length,
                }),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.text('إلغاء')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.text('نعم')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _isDeleting = true);
    try {
      await ref.read(socialRepositoryProvider).deleteMessagesForBoth(
            conversationId: conversationId,
            userId: userId,
            otherUserId: peerId,
            messageIds: selectedItems.map((m) => m.id).toList(),
          );
      if (!mounted) return;
      setState(() => _selectedMessageIds.clear());
      Accessibility.announce(
        context,
        strings.text('تم حذف المحدد من عند الطرفين.'),
      );
    } on StateError catch (error) {
      if (mounted) {
        Accessibility.announce(context, strings.errorText(error.message));
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        Accessibility.announce(
          context,
          strings.errorText('${error.code}: ${error.message ?? ''}'),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  Future<void> _deleteSelectedForMe({
    required String conversationId,
    required String userId,
    required String peerId,
    required List<DirectMessage> selectedItems,
  }) async {
    if (selectedItems.isEmpty || _isDeleting || _isDownloading) return;
    final strings = AppStrings.of(context);
    final confirmed = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          selectedItems.length == 1
              ? strings.text('هل تريد حذف هذه الرسالة من عندك فقط؟')
              : strings.text('هل تريد حذف {count} رسائل محددة من عندك فقط؟', {
                  'count': selectedItems.length,
                }),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.text('إلغاء')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.text('نعم')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _isDeleting = true);
    try {
      await ref.read(socialRepositoryProvider).deleteMessagesForMe(
            conversationId: conversationId,
            userId: userId,
            otherUserId: peerId,
            messageIds: selectedItems.map((m) => m.id).toList(),
          );
      if (!mounted) return;
      setState(() => _selectedMessageIds.clear());
      Accessibility.announce(
        context,
        strings.text('تم حذف المحدد من عندك.'),
      );
    } on StateError catch (error) {
      if (mounted) {
        Accessibility.announce(context, strings.errorText(error.message));
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        Accessibility.announce(
          context,
          strings.errorText('${error.code}: ${error.message ?? ''}'),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  Future<void> _downloadSelectedVoices(
    List<DirectMessage> selectedItems,
  ) async {
    if (selectedItems.isEmpty || _isDeleting || _isDownloading) return;
    final strings = AppStrings.of(context);
    setState(() => _isDownloading = true);
    var savedCount = 0;
    var failedCount = 0;
    try {
      for (final msg in selectedItems) {
        final saved = await VoiceStorageService.downloadVoiceToDevice(
          messageId: msg.id,
          audioUrl: msg.audioUrl,
          sentAt: msg.sentAt,
        );
        if (saved != null && saved.isNotEmpty) {
          savedCount += 1;
        } else {
          failedCount += 1;
        }
      }
      if (!mounted) return;
      if (savedCount > 0) {
        setState(() => _selectedMessageIds.clear());
      }
      if (savedCount > 0 && failedCount == 0) {
        Accessibility.announce(
          context,
          savedCount == 1
              ? strings.text('تم تنزيل الرسالة الصوتية إلى الهاتف.')
              : strings.text('تم تنزيل {count} رسائل صوتية إلى الهاتف.', {
                  'count': savedCount,
                }),
        );
      } else if (savedCount > 0) {
        Accessibility.announce(
          context,
          strings.text('تم تنزيل {saved} رسائل وتعذر تنزيل {failed}.', {
            'saved': savedCount,
            'failed': failedCount,
          }),
        );
      } else {
        Accessibility.announce(
          context,
          strings.text(
            'تعذر تنزيل الرسالة الصوتية. قد تكون منتهية الصلاحية أو تعذر الاتصال.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  Future<void> _copySelectedTexts(List<DirectMessage> selectedItems) async {
    if (selectedItems.isEmpty || _isDeleting || _isDownloading) return;
    final strings = AppStrings.of(context);
    final payload = selectedItems.map((m) => m.body).join('\n');
    await Clipboard.setData(ClipboardData(text: payload));
    if (!mounted) return;
    final count = selectedItems.length;
    setState(() => _selectedMessageIds.clear());
    Accessibility.announce(
      context,
      count == 1
          ? strings.text('تم نسخ الرسالة إلى الحافظة.')
          : strings.text('تم نسخ {count} رسائل إلى الحافظة.', {'count': count}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final strings = AppStrings.of(context);
    if (user == null) {
      return GamePlanetScaffold(
        title: strings.text('الرسائل القديمة'),
        showBackButton: true,
        body: Center(
          child: Text(strings.text('يجب تسجيل الدخول لفتح الرسائل.')),
        ),
      );
    }
    final peerAsync = ref.watch(userProfileByIdProvider(widget.peerUserId));
    return peerAsync.when(
      loading: () => GamePlanetScaffold(
        title: strings.text('الرسائل القديمة'),
        showBackButton: true,
        body: Semantics(
          liveRegion: true,
          label: strings.text('جارٍ تحميل ملف الصديق.'),
          child: const Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (_, _) => GamePlanetScaffold(
        title: strings.text('الرسائل القديمة'),
        showBackButton: true,
        body: Semantics(
          liveRegion: true,
          child: Center(child: Text(strings.text('تعذر تحميل ملف الصديق.'))),
        ),
      ),
      data: (peer) {
        if (peer == null) {
          return GamePlanetScaffold(
            title: strings.text('الرسائل القديمة'),
            showBackButton: true,
            body: Center(child: Text(strings.text('هذا الملف لم يعد متاحاً.'))),
          );
        }
        final conversationId = socialConversationId(user.id, peer.id);
        ref.listen<AsyncValue<List<DirectMessage>>>(
          directMessagesProvider(conversationId),
          (prev, next) {
            final msgs = next.asData?.value ?? const [];
            for (final msg in msgs) {
              if (msg.recipientId == user.id && !msg.isRead) {
                unawaited(
                  ref
                      .read(socialRepositoryProvider)
                      .markMessageRead(
                        conversationId: conversationId,
                        messageId: msg.id,
                      )
                      .catchError((_) {}),
                );
              }
            }
          },
        );
        final messages = ref.watch(directMessagesProvider(conversationId));
        final rawItems = messages.asData?.value ?? const <DirectMessage>[];
        final items = rawItems
            .where((m) => !m.isDeletedFor(user.id))
            .toList(growable: false);
        if (items.isNotEmpty) {
          unawaited(
            ref
                .read(socialRepositoryProvider)
                .markConversationRead(
                  conversationId: conversationId,
                  userId: user.id,
                )
                .catchError((_) {}),
          );
          for (final msg in items) {
            if (msg.recipientId == user.id && !msg.isRead) {
              unawaited(
                ref
                    .read(socialRepositoryProvider)
                    .markMessageRead(
                      conversationId: conversationId,
                      messageId: msg.id,
                    )
                    .catchError((_) {}),
              );
            }
          }
        }
        return PopScope(
          canPop: _selectedMessageIds.isEmpty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _selectedMessageIds.isNotEmpty) {
              _clearSelection(announce: true);
            }
          },
          child: GamePlanetScaffold(
            title: strings.text('الرسائل القديمة'),
            showBackButton: true,
            body: messages.when(
              loading: () => Semantics(
                liveRegion: true,
                label: strings.text('جارٍ تحميل الرسائل السابقة.'),
                child: const Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => Semantics(
                liveRegion: true,
                child: Center(
                  child: Text(strings.text('تعذر تحميل الرسائل السابقة.')),
                ),
              ),
              data: (rawHistoryItems) {
                final visibleItems = rawHistoryItems
                    .where((m) => !m.isDeletedFor(user.id))
                    .toList(growable: false);
                final textItems = visibleItems.where((m) => !m.isVoice).toList()
                  ..sort(
                    (a, b) => _newestFirst
                        ? b.sentAt.compareTo(a.sentAt)
                        : a.sentAt.compareTo(b.sentAt),
                  );
                final voiceItems = visibleItems.where((m) => m.isVoice).toList()
                  ..sort(
                    (a, b) => _newestFirst
                        ? b.sentAt.compareTo(a.sentAt)
                        : a.sentAt.compareTo(b.sentAt),
                  );

                return Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      tabs: [
                        Tab(
                          icon: const Icon(Icons.mic_outlined),
                          text: strings.text('الرسائل الصوتية'),
                        ),
                        Tab(
                          icon: const Icon(Icons.text_fields_outlined),
                          text: strings.text('الرسائل الكتابية'),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                      child: DropdownButtonFormField<bool>(
                        initialValue: _newestFirst,
                        isDense: true,
                        decoration: InputDecoration(
                          labelText: strings.text('ترتيب الرسائل'),
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: true,
                            child: Text(strings.text('الأحدث أولاً')),
                          ),
                          DropdownMenuItem(
                            value: false,
                            child: Text(strings.text('الأقدم أولاً')),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _newestFirst = value);
                          }
                        },
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          // Tab 1: Voice Messages
                          _buildVoiceMessagesTab(
                            voiceItems: voiceItems,
                            user: user,
                            peer: peer,
                            conversationId: conversationId,
                            strings: strings,
                          ),
                          // Tab 2: Text Messages
                          _buildTextMessagesTab(
                            textItems: textItems,
                            user: user,
                            peer: peer,
                            conversationId: conversationId,
                            strings: strings,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabHeaderRow({
    required List<DirectMessage> tabItems,
    required List<DirectMessage> selectedItems,
    required String countLabel,
    required AppStrings strings,
  }) {
    final isSelectionMode = selectedItems.isNotEmpty;
    final statusText = isSelectionMode
        ? strings.text('المحدد: {count}', {'count': selectedItems.length})
        : countLabel;
    final statusLabel = Semantics(
      liveRegion: true,
      label: statusText,
      child: Text(statusText),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            statusLabel,
            if (isSelectionMode)
              Wrap(
                spacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (tabItems.length > 1 &&
                      selectedItems.length < tabItems.length)
                    TextButton(
                      style: TextButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: _isDeleting || _isDownloading
                          ? null
                          : () => _selectAllInTab(tabItems),
                      child: Text(strings.text('تحديد الكل')),
                    ),
                  TextButton(
                    style: TextButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: _isDeleting || _isDownloading
                        ? null
                        : () => _clearSelection(announce: true),
                    child: Text(strings.text('إلغاء التحديد')),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionActionBar({
    required bool isVoiceTab,
    required List<DirectMessage> tabItems,
    required List<DirectMessage> selectedItems,
    required AppUser user,
    required AppUser peer,
    required String conversationId,
    required AppStrings strings,
  }) {
    if (selectedItems.isEmpty) {
      return const SizedBox.shrink();
    }

    final busy = _isDeleting || _isDownloading;
    final allSelected =
        tabItems.length > 1 && selectedItems.length == tabItems.length;
    final allMine = selectedItems.every((m) => m.senderId == user.id);

    Widget buildActionButton({
      required VoidCallback? onPressed,
      required IconData icon,
      required String label,
      bool isPrimaryDestructive = false,
      bool isTonal = false,
      bool showSpinner = false,
    }) {
      final iconWidget = showSpinner
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(icon);
      final style = OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 38),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      );
      if (isPrimaryDestructive) {
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: busy ? null : onPressed,
            icon: iconWidget,
            label: Text(label),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 38),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
          ),
        );
      }
      if (isTonal) {
        return SizedBox(
          width: double.infinity,
          child: FilledButton.tonalIcon(
            onPressed: busy ? null : onPressed,
            icon: iconWidget,
            label: Text(label),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 38),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            ),
          ),
        );
      }
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: busy ? null : onPressed,
          icon: iconWidget,
          label: Text(label),
          style: style,
        ),
      );
    }

    final List<Widget> buttons;
    if (allSelected) {
      buttons = [
        buildActionButton(
          onPressed: () async {
            if (isVoiceTab) {
              await _deleteVoiceHistory(
                conversationId: conversationId,
                userId: user.id,
                peerId: peer.id,
                peerName: peer.displayName,
              );
            } else {
              await _deleteTextHistory(
                conversationId: conversationId,
                userId: user.id,
                peerId: peer.id,
                peerName: peer.displayName,
              );
            }
            if (mounted) {
              setState(() => _selectedMessageIds.clear());
            }
          },
          icon: Icons.delete_sweep_outlined,
          label: strings.text(
            isVoiceTab ? 'حذف كل الرسائل الصوتية' : 'حذف كل الرسائل الكتابية',
          ),
          isPrimaryDestructive: true,
          showSpinner: _isDeleting,
        ),
      ];
    } else {
      buttons = [
        if (allMine)
          buildActionButton(
            onPressed: () => _deleteSelectedForBoth(
              conversationId: conversationId,
              userId: user.id,
              peerId: peer.id,
              selectedItems: selectedItems,
            ),
            icon: Icons.delete_forever_outlined,
            label: strings.text('حذف الرسالة من عند الطرفين'),
            isPrimaryDestructive: true,
            showSpinner: _isDeleting,
          ),
        buildActionButton(
          onPressed: () => _deleteSelectedForMe(
            conversationId: conversationId,
            userId: user.id,
            peerId: peer.id,
            selectedItems: selectedItems,
          ),
          icon: Icons.delete_outline,
          label: strings.text('حذف الرسالة من عندي'),
          showSpinner: _isDeleting && !allMine,
        ),
        if (isVoiceTab)
          buildActionButton(
            onPressed: () => _downloadSelectedVoices(selectedItems),
            icon: Icons.download_outlined,
            label: strings.text('تنزيل الرسالة إلى الهاتف'),
            isTonal: true,
            showSpinner: _isDownloading,
          )
        else
          buildActionButton(
            onPressed: () => _copySelectedTexts(selectedItems),
            icon: Icons.copy_outlined,
            label: strings.text('نسخ الرسالة إلى الحافظة'),
            isTonal: true,
          ),
      ];
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < buttons.length; i++) ...[
              if (i > 0) const SizedBox(height: 5),
              buttons[i],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceMessagesTab({
    required List<DirectMessage> voiceItems,
    required AppUser user,
    required AppUser peer,
    required String conversationId,
    required AppStrings strings,
  }) {
    if (voiceItems.isEmpty) {
      return Semantics(
        liveRegion: true,
        child: Center(child: Text(strings.text('لا توجد رسائل صوتية.'))),
      );
    }

    final selectedItems = voiceItems
        .where((m) => _selectedMessageIds.contains(m.id))
        .toList(growable: false);
    final isSelectionMode = selectedItems.isNotEmpty;

    return Column(
      children: [
        _buildTabHeaderRow(
          tabItems: voiceItems,
          selectedItems: selectedItems,
          countLabel: strings.text('عدد الرسائل الصوتية: {count}', {
            'count': voiceItems.length,
          }),
          strings: strings,
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            itemCount: voiceItems.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, index) {
              final msg = voiceItems[index];
              final isSelected = _selectedMessageIds.contains(msg.id);
              return VoiceMessageCard(
                message: msg,
                isMine: msg.senderId == user.id,
                isListened: msg.isListened || _listenedMessageIds.contains(msg.id),
                onListened: () => _markListened(conversationId, msg.id),
                isSelectionMode: isSelectionMode,
                isSelected: isSelected,
                onLongPress: () => _selectOnLongPress(msg.id, voiceItems),
                onSelectionToggle: () => _toggleSelection(msg.id, voiceItems),
              );
            },
          ),
        ),
        _buildSelectionActionBar(
          isVoiceTab: true,
          tabItems: voiceItems,
          selectedItems: selectedItems,
          user: user,
          peer: peer,
          conversationId: conversationId,
          strings: strings,
        ),
      ],
    );
  }

  Widget _buildTextMessagesTab({
    required List<DirectMessage> textItems,
    required AppUser user,
    required AppUser peer,
    required String conversationId,
    required AppStrings strings,
  }) {
    if (textItems.isEmpty) {
      return Semantics(
        liveRegion: true,
        child: Center(child: Text(strings.text('لا توجد رسائل كتابية.'))),
      );
    }

    final selectedItems = textItems
        .where((m) => _selectedMessageIds.contains(m.id))
        .toList(growable: false);
    final isSelectionMode = selectedItems.isNotEmpty;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        _buildTabHeaderRow(
          tabItems: textItems,
          selectedItems: selectedItems,
          countLabel: strings.text('عدد الرسائل الكتابية: {count}', {
            'count': textItems.length,
          }),
          strings: strings,
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            itemCount: textItems.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, index) {
              final message = textItems[index];
              final isMine = message.senderId == user.id;
              final isSelected = _selectedMessageIds.contains(message.id);
              final baseLabel = strings.text('{name}: {message}', {
                'name': isMine ? strings.text('أنت') : message.senderDisplayName,
                'message': message.body,
              });
              final semanticLabel = isSelectionMode
                  ? '${isSelected ? strings.text('الرسالة محددة') : strings.text('الرسالة غير محددة')}. $baseLabel'
                  : baseLabel;

              return Semantics(
                container: true,
                selected: isSelectionMode ? isSelected : null,
                onTap: isSelectionMode
                    ? () => _toggleSelection(message.id, textItems)
                    : null,
                onLongPress: () => _selectOnLongPress(message.id, textItems),
                label: semanticLabel,
                child: Card(
                  color: isSelected
                      ? colorScheme.primaryContainer.withAlpha(110)
                      : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: isSelected
                        ? BorderSide(color: colorScheme.primary, width: 1.8)
                        : BorderSide.none,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: isSelectionMode
                        ? () => _toggleSelection(message.id, textItems)
                        : null,
                    onLongPress: () =>
                        _selectOnLongPress(message.id, textItems),
                    child: ListTile(
                      leading: isSelectionMode
                          ? Icon(
                              isSelected
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: isSelected
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                            )
                          : null,
                      title: Text(
                        isMine
                            ? strings.text('أنت')
                            : message.senderDisplayName,
                      ),
                      subtitle: Text(message.body),
                      trailing: isMine
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  message.status == MessageDeliveryStatus.sent
                                      ? Icons.check
                                      : Icons.done_all,
                                  size: 14,
                                  color: (message.status ==
                                              MessageDeliveryStatus.read ||
                                          message.status ==
                                              MessageDeliveryStatus.listened)
                                      ? colorScheme.primary
                                      : context.gp.offline,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  switch (message.status) {
                                    MessageDeliveryStatus.listened =>
                                      strings.text('تمت القراءة'),
                                    MessageDeliveryStatus.read =>
                                      strings.text('تمت القراءة'),
                                    MessageDeliveryStatus.delivered =>
                                      strings.text('تم التسليم'),
                                    MessageDeliveryStatus.sent =>
                                      strings.text('تم الإرسال'),
                                  },
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: (message.status ==
                                                    MessageDeliveryStatus.read ||
                                                message.status ==
                                                    MessageDeliveryStatus.listened)
                                            ? colorScheme.primary
                                            : context.gp.offline,
                                      ),
                                ),
                              ],
                            )
                          : null,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        _buildSelectionActionBar(
          isVoiceTab: false,
          tabItems: textItems,
          selectedItems: selectedItems,
          user: user,
          peer: peer,
          conversationId: conversationId,
          strings: strings,
        ),
      ],
    );
  }
}
