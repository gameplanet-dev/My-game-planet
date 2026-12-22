part of 'game_panel.dart';

class DarkIslandActionButton extends StatelessWidget {
  const DarkIslandActionButton({
    required this.labelKey,
    required this.onPressed,
    super.key,
  });

  /// مفتاح معجم عربي — يُترجم هنا، لا في موضع النداء.
  final String labelKey;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final text = strings.text(labelKey);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        container: true,
        button: true,
        label: text,
        hint: strings.text('اضغط مرتين للتنفيذ'),
        onTap: onPressed,
        child: ExcludeSemantics(
          child: OutlinedButton(onPressed: onPressed, child: Text(text)),
        ),
      ),
    );
  }
}

/// أمرٌ واحد في وضع الأزرار: مفتاح إيماءة + مفتاح معجم لاسمه.
typedef DarkIslandCommand = ({String gesture, String labelKey});

/// **لوحة أوامر بلا إيماءات: أمرٌ واحد لكل زرّ، بلمسة واحدة.**
///
/// **وهي بديلٌ لقارئ الشاشة لا إضافة.** سطح الإيماءات يقرأ الإزاحة الخام عبر
/// `Listener`، وقارئ الشاشة يستهلك السحب قبل أن يصل — فاللاعب الكفيف يبقى
/// بسطحٍ لا يستجيب، ويظنّ أن اللعبة عطلت. والزرّ لا يحتاج إيماءة: نقرة واحدة
/// (أو نقرة مزدوجة مع قارئ الشاشة) تُنفّذ الأمر.
///
/// **و`onCommand` تُرجع مفتاح الإيماءة لا الفعل** — فالقاعدة (أي بطاقة تُستخدم
/// ومتى) تبقى في `_handleGesture` وحدها، ولا تُنسخ هنا.
class DarkIslandCommandPad extends StatelessWidget {
  const DarkIslandCommandPad({
    required this.commands,
    required this.onCommand,
    super.key,
  });

  final List<DarkIslandCommand> commands;
  final void Function(String gesture) onCommand;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final command in commands)
          DarkIslandActionButton(
            labelKey: command.labelKey,
            onPressed: () => onCommand(command.gesture),
          ),
      ],
    ),
  );
}

/// **زرّ واحد يبدّل سطح التحكم: إيماءات ⇄ أزرار.**
///
/// **والاسم يقول ما سيحدث لا ما هو كائن:** في وضع الإيماءات يقرأ «التبديل إلى
/// أزرار التحكم»، وفي وضع الأزرار يقرأ «التبديل إلى الإيماءات». ولو سُمّي بحالته
/// («أزرار التحكم») لصار زرّاً يُخبر ولا يُغيّر — وهو الفرق بين مفتاحٍ وعلامة.
///
/// **والافتراضي إيماءات:** أسرع لمن تعوّدها، والتبديل قرار اللاعب لا قرارنا.
class DarkIslandControlModeToggle extends StatelessWidget {
  const DarkIslandControlModeToggle({
    required this.gesturesActive,
    required this.onToggle,
    super.key,
  });

  final bool gesturesActive;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => DarkIslandActionButton(
    labelKey: gesturesActive ? 'التبديل إلى أزرار التحكم' : 'التبديل إلى الإيماءات',
    onPressed: onToggle,
  );
}

/// سطح لعب بلا أزرار مرئية؛ يمرر السحب بإصبع أو بإصبعين والنقر المزدوج والضغط المطوّل إلى منطق اللعبة.
class ExpandedGestureSurface extends StatefulWidget {
  const ExpandedGestureSurface({
    required this.onGesture,
    required this.child,
    this.onDoubleTap,
    this.onLongPressStart,
    this.onLongPressEnd,
    this.onLongPressCancel,
    super.key,
  });

  final void Function(String gesture, int fingers) onGesture;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onLongPressStart;
  final VoidCallback? onLongPressEnd;
  final VoidCallback? onLongPressCancel;
  final Widget child;

  @override
  State<ExpandedGestureSurface> createState() => _ExpandedGestureSurfaceState();
}

class _ExpandedGestureSurfaceState extends State<ExpandedGestureSurface> {
  final Map<int, Offset> _starts = <int, Offset>{};
  final Map<int, Offset> _ends = <int, Offset>{};
  final Set<int> _released = <int>{};
  int _maximumFingers = 0;

  /// الاتجاه الذي أُرسل فعلاً في هذه اللمسة (منعاً لتكرار الإرسال).
  String? _sentDirection;

  /// بلغت الإيماءة عتبة الحسم: توقّف التقييم حتى نهاية اللمسة.
  bool _settled = false;

  /// تمنع إرسال سحب بالخطأ عند رفع الإصبع بعد ضغط مطوّل.
  bool _longPressActive = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onDoubleTap: widget.onDoubleTap,
    onLongPressStart: widget.onLongPressStart == null
        ? null
        : (_) {
            _longPressActive = true;
            widget.onLongPressStart!();
          },
    onLongPressEnd: widget.onLongPressEnd == null
        ? null
        : (_) {
            _longPressActive = false;
            widget.onLongPressEnd!();
          },
    onLongPressCancel: () {
      _longPressActive = false;
      widget.onLongPressCancel?.call();
    },
    onVerticalDragStart: (_) {},
    onVerticalDragUpdate: (_) {},
    onVerticalDragEnd: (_) {},
    onHorizontalDragStart: (_) {},
    onHorizontalDragUpdate: (_) {},
    onHorizontalDragEnd: (_) {},
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: _onUp,
      onPointerCancel: (_) => _clear(),
      child: widget.child,
    ),
  );

  void _onDown(PointerDownEvent event) {
    if (_released.isNotEmpty && _starts.length == _released.length) {
      _clear();
    }
    // Cap tracked pointers at two so accidental palm or edge touches do not
    // turn a valid 1- or 2-finger gesture into an ignored 3-finger touch.
    if (_starts.length >= 2) return;
    _starts[event.pointer] = event.localPosition;
    _ends[event.pointer] = event.localPosition;
    if (_starts.length > _maximumFingers) {
      _maximumFingers = _starts.length;
    }
  }

  void _onMove(PointerMoveEvent event) {
    if (!_starts.containsKey(event.pointer)) return;
    _ends[event.pointer] = event.localPosition;
    if (!_settled) {
      _checkGesture(isFinal: false);
    }
  }

  void _onUp(PointerUpEvent event) {
    if (!_starts.containsKey(event.pointer)) return;
    _ends[event.pointer] = event.localPosition;
    _released.add(event.pointer);

    final allReleased = _released.length >= _starts.length;
    // **التقييم عند الرفع احتياطٌ للخطفة السريعة** التي تنتهي قبل بلوغ عتبة
    // الحسم — وإلا ضاعت الإيماءة الأفقية القصيرة التي رُفع الإصبع بعد ٦-١٥px.
    if (!_settled) {
      _checkGesture(isFinal: allReleased);
    }

    if (allReleased) {
      _clear();
    }
  }

  /// يُقيّم الإيماءة على **الإزاحة المتراكمة من نقطة البداية** — لا من الحدث
  /// السابق. فالقياس من الحدث السابق يُلغي معنى المسافة: كل حدث صغير يُقاس
  /// وحده فيبدو غير كافٍ أبداً. والتراكم هو ما يمثّل **قصد اللاعب**: أين ذهب
  /// إصبعُه فعلاً.
  void _checkGesture({required bool isFinal}) {
    if (_settled || _longPressActive) return;
    final fingers = _maximumFingers;
    if (fingers != 1 && fingers != 2) return;

    final starts = Map<int, Offset>.from(_starts);
    final ends = Map<int, Offset>.from(_ends);
    if (starts.isEmpty) return;

    double sumDx = 0;
    double sumDy = 0;
    var count = 0;
    for (final pointer in starts.keys) {
      final start = starts[pointer]!;
      final end = ends[pointer] ?? start;
      sumDx += (end.dx - start.dx);
      sumDy += (end.dy - start.dy);
      count++;
    }
    if (count == 0) return;

    // **والإزاحة تُجمع على الأصابع ثم تُقسم على عددها — وهذا مقصود.**
    //
    // فالقسمة تطلب أن تتحرّك الأصابع **معاً** في الاتجاه نفسه، وهو معنى
    // «السحب بإصبعين»: إصبعٌ يقفز وحده ليس إيماءةً بإصبعين، وتحرّك إصبع واحد
    // ٣ بكسل والآخر ثابتاً يُعطي ١٫٥ — دون العتبة — فلا يُنفَّذ. وهو سلوك
    // محروس في `game_panel_test.dart` («إصبع واحد يتحرّك وحده لا يُنفّذ»).
    //
    // **وما كان عطلاً ليس القسمة بل الثابت الصغير جداً:** عند ٢ بكسل كانت
    // العتبة في مدى الارتجاف، فتُقفل اللمسة على ضجيج. وقد صارت ٥ بكسل (وليس
    // ٤) **لأن القسمة مضاعِفة المسافة بالإصبعين**: إصبعان يتحرّكان معاً
    // يحتاجان ٥ بكسل لكل إصبع كما بإصبع واحد. فلو كان القسمُ عطلاً لجاءت
    // الأرقام لاحقاً: ٢ بكسل بإصبعين = ٤ مجموعاً، ومعه صار الفرق واضحاً.
    final decision = evaluateDarkIslandGesture(
      dx: sumDx / count,
      dy: sumDy / count,
      alreadySent: _sentDirection,
      isFinal: isFinal,
    );

    if (decision.settle) _settled = true;
    final direction = decision.direction;
    if (direction != null) {
      _sentDirection = direction;
      widget.onGesture(direction, fingers);
    }
  }

  void _clear() {
    _starts.clear();
    _ends.clear();
    _released.clear();
    _maximumFingers = 0;
    _sentDirection = null;
    _settled = false;
    _longPressActive = false;
  }
}

