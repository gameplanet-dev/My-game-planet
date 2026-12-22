import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../../core/accessibility/accessibility.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/rooms/room_password_client.dart';

class PasswordRoomJoinDialog extends StatefulWidget {
  const PasswordRoomJoinDialog({
    required this.roomId,
    required this.ownerDisplayName,
    super.key,
  });

  final String roomId;
  final String ownerDisplayName;

  @override
  State<PasswordRoomJoinDialog> createState() => _PasswordRoomJoinDialogState();
}

class _PasswordRoomJoinDialogState extends State<PasswordRoomJoinDialog> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode(debugLabel: 'room-password');
  // نستخدم Client واحد ونغلقه عند dispose لتجنب تسريب الموارد
  final _httpClient = http.Client();

  /// **ويُمرَّر إلى العميل لا يُترك بجانبه.** كان هذا العميل يُنشأ ويُغلق في
  /// `dispose` بلا أن يستعمله أحد: `RoomPasswordClient` كان يستدعي `http.post`
  /// العليا، فيفتح اتصالاً جديداً لكل محاولة ويُغلقه. فكانت النتيجة عكس
  /// المقصود — مصافحة TLS كاملة مع كل إدخال رمز، و`_httpClient` مورداً ميتاً.
  /// و`late` هنا ضرورية: مُهيّئ الحقل لا يصل إلى `this`، فلا يرى `_httpClient`.
  late final RoomPasswordClient _passwordClient = RoomPasswordClient(
    httpClient: _httpClient,
  );
  bool _checking = false;
  bool _terminalError = false;
  String? _errorMessage;
  int? _attemptsRemaining;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _httpClient.close();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_checking || _terminalError) return;
    final strings = AppStrings.of(context);
    final normalized = _controller.text.trim();
    if (normalized.isEmpty) {
      _showError(strings.text('اكتب رمز الغرفة أولاً.'), refocus: true);
      return;
    }
    // إصلاح runes vs characters: نستخدم length المنتظم (عدد وحدات UTF-16) مع حد 16 حرفاً
    // runes.length يعد نقاط الترميز وقد يختلف عن إدراك المستخدم للأحرف المركبة،
    // بينما maxLength في TextField يعد بالوحدات المنطقية. نستخدم normalized.length
    // و maxLengthEnforcement للاتساق. لا نستخدم runes.length هنا.
    if (normalized.length > 16) {
      _showError(
        strings.text('كلمة مرور الغرفة من 1 إلى 16 حرفاً أو رقماً.'),
        refocus: true,
      );
      return;
    }

    setState(() {
      _checking = true;
      _errorMessage = null;
      _attemptsRemaining = null;
    });
    Accessibility.announce(context, strings.text('جارٍ التحقق من رمز الغرفة.'));

    try {
      final result = await _passwordClient.join(
        roomId: widget.roomId,
        password: normalized,
      );
      if (!mounted) return;
      switch (result.status) {
        case PasswordRoomJoinStatus.joined:
          Navigator.of(context).pop(true);
          return;
        case PasswordRoomJoinStatus.incorrectPassword:
          final remaining = result.attemptsRemaining;
          final reachedLimit = remaining != null && remaining <= 0;
          _setResultError(
            reachedLimit
                ? strings.text(
                    'بلغت الحد الأقصى: ثلاث محاولات خلال ثماني دقائق. انتظر ثم حاول لاحقاً.',
                  )
                : (remaining == null
                    ? strings.text('كلمة المرور خاطئة. أعد المحاولة.')
                    : strings.text(
                        'كلمة المرور خاطئة. لديك {count} محاولات متبقية خلال ثماني دقائق.',
                        {'count': remaining},
                      )),
            attemptsRemaining: remaining,
            terminal: reachedLimit,
            refocus: !reachedLimit,
          );
          return;
        case PasswordRoomJoinStatus.attemptLimit:
          _setResultError(
            strings.text(
              'بلغت الحد الأقصى: ثلاث محاولات خلال ثماني دقائق. انتظر ثم حاول لاحقاً.',
            ),
            attemptsRemaining: 0,
            terminal: true,
          );
          return;
        case PasswordRoomJoinStatus.roomAttemptLimit:
          // سقف الغرفة: رسالة تخصّ ازدحام الغرفة لا خطأ اللاعب، فلا تُنسَب إليه.
          _setResultError(
            strings.text(
              'الغرفة مزدحمة بمحاولات كثيرة الآن. انتظر دقيقتين ثم أعد المحاولة.',
            ),
            terminal: true,
          );
          return;
        case PasswordRoomJoinStatus.blocked:
          _setResultError(
            strings.text('أنت محظور شخصيًا من طرف {name}.', {
              'name': widget.ownerDisplayName,
            }),
            terminal: true,
          );
          return;
        case PasswordRoomJoinStatus.banned:
          _setResultError(
            strings.text('أنت محظور من هذه الغرفة.'),
            terminal: true,
          );
          return;
        case PasswordRoomJoinStatus.ownerFriendsOnly:
          _setResultError(
            strings.text(
              'الغرفة متاحة للأصدقاء فقط وفق إعدادات خصوصية المالك.',
            ),
            terminal: true,
          );
          return;
        case PasswordRoomJoinStatus.notFound:
          _setResultError(
            strings.text('لم تعد هذه الغرفة متاحة.'),
            terminal: true,
          );
          return;
        case PasswordRoomJoinStatus.roomFull:
          _setResultError(
            strings.text('الغرفة ممتلئة (الحد الأقصى 10 أعضاء).'),
            terminal: true,
          );
          return;
        case PasswordRoomJoinStatus.unavailable:
          _setResultError(
            strings.text(
              'تعذر التحقق من رمز الغرفة حالياً. تحقق من الإنترنت ثم حاول مجدداً.',
            ),
            refocus: true,
          );
          return;
      }
    } catch (error) {
      if (!mounted) return;
      _setResultError(
        error is StateError
            ? error.message
            : strings.text('تعذر التحقق من رمز الغرفة. حاول مرة أخرى.'),
        refocus: true,
      );
    }
  }

  void _showError(String message, {required bool refocus}) {
    if (!mounted) return;
    setState(() => _errorMessage = message);
    Accessibility.announce(context, message);
    if (refocus) _requestFocus();
  }

  void _setResultError(
    String message, {
    int? attemptsRemaining,
    bool terminal = false,
    bool refocus = false,
  }) {
    if (!mounted) return;
    setState(() {
      _checking = false;
      _terminalError = terminal;
      _errorMessage = message;
      _attemptsRemaining = attemptsRemaining;
    });
    Accessibility.announce(context, message);
    if (refocus) _requestFocus();
  }

  void _requestFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_terminalError) _focusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final statusText = _checking
        ? strings.text('جارٍ التحقق من رمز الغرفة.')
        : _errorMessage;
    return AlertDialog(
      title: Text(strings.text('غرفة بكلمة مرور')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            focusNode: _focusNode,
            obscureText: true,
            autofocus: true,
            enabled: !_checking && !_terminalError,
            maxLength: 16,
            maxLengthEnforcement: MaxLengthEnforcement.truncateAfterCompositionEnds,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => unawaited(_submit()),
            decoration: InputDecoration(
              labelText: strings.text('اكتب رمز الغرفة'),
            ),
          ),
          if (statusText != null)
            Semantics(
              liveRegion: true,
              container: true,
              label: statusText,
              child: ExcludeSemantics(child: Text(statusText)),
            ),
          if (_attemptsRemaining != null && _attemptsRemaining! > 0)
            Text(
              strings.text('المحاولات المتبقية: {count}', {
                'count': _attemptsRemaining!,
              }),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _checking ? null : () => Navigator.of(context).pop(false),
          child: Text(strings.text('إلغاء')),
        ),
        FilledButton(
          onPressed: _checking || _terminalError
              ? null
              : () => unawaited(_submit()),
          child: _checking
              ? Semantics(
                  label: strings.text('جارٍ التحقق'),
                  child: const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : Text(strings.text('دخول')),
        ),
      ],
    );
  }
}
