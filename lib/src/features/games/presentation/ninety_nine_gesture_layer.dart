import 'package:material_ui/material_ui.dart';

/// تقبل الإيماءة بإصبع واحد عند عدم تشغيل قارئ الشاشة وبإصبعين عند تشغيله.
/// قارئ الشاشة يلتقط غالباً السحب بإصبع واحد لنقل التركيز، فتصل السحبة الثنائية
/// لهذه الطبقة كبديل متاح من دون تعطيل التنقل القياسي في النظام.
class NinetyNineGestureLayer extends StatefulWidget {
  const NinetyNineGestureLayer({
    super.key,
    required this.active,
    required this.onGesture,
    required this.child,
  });

  final bool active;
  final ValueChanged<String> onGesture;
  final Widget child;

  @override
  State<NinetyNineGestureLayer> createState() => _NinetyNineGestureLayerState();
}

class _NinetyNineGestureLayerState extends State<NinetyNineGestureLayer> {
  static const _minimumSingleFingerDistance = 18.0;
  static const _minimumTwoFingerDistance = 12.0;
  final _starts = <int, Offset>{};
  final _ends = <int, Offset>{};
  final _releasedPointers = <int>{};
  var _maximumPointerCount = 0;

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: widget.active ? _onDown : null,
    onPointerMove: widget.active ? _onMove : null,
    onPointerUp: widget.active ? _onUp : null,
    onPointerCancel: widget.active ? _onCancel : null,
    child: widget.child,
  );

  void _onDown(PointerDownEvent event) {
    if (_releasedPointers.isNotEmpty) _clear();
    _starts[event.pointer] = event.localPosition;
    _ends[event.pointer] = event.localPosition;
    _maximumPointerCount = _starts.length > _maximumPointerCount
        ? _starts.length
        : _maximumPointerCount;
  }

  void _onMove(PointerMoveEvent event) {
    if (_starts.containsKey(event.pointer)) {
      _ends[event.pointer] = event.localPosition;
    }
  }

  void _onUp(PointerUpEvent event) {
    if (!_starts.containsKey(event.pointer)) return;
    _ends[event.pointer] = event.localPosition;
    _releasedPointers.add(event.pointer);
    // لا نحذف أول إصبع عند رفعه؛ قارئ الشاشة قد يرفع إصبعاً قبل الآخر، ويجب
    // حساب متوسط مساريهما معاً لا مسار الإصبع الثاني فقط.
    if (_releasedPointers.length < _starts.length) return;
    final starts = Map<int, Offset>.from(_starts);
    final ends = Map<int, Offset>.from(_ends);
    final pointerCount = _maximumPointerCount;
    _clear();
    if (pointerCount < 1 || pointerCount > 2 || starts.isEmpty) {
      return;
    }
    final deltas = starts.keys
        .map(
          (pointer) => (ends[pointer] ?? starts[pointer]!) - starts[pointer]!,
        )
        .toList(growable: false);
    final minimumDistance = pointerCount == 2
        ? _minimumTwoFingerDistance
        : _minimumSingleFingerDistance;
    final moved = deltas
        .where((delta) => delta.distance >= minimumDistance)
        .toList(growable: false);
    if (moved.isEmpty) return;

    // في TalkBack قد يتحرك أحد الإصبعين مسافة أقصر أو يرفع قبل الآخر. لذلك لا
    // نرفض الإيماءة بسبب متوسط ضعيف؛ نأخذ الاتجاه المشترك للحركات المؤهلة، أو
    // أقوى مسار عندما يمرر النظام حركة إصبع واحد فقط من السحب الثنائي.
    final horizontal = moved
        .where((delta) => delta.dx.abs() > delta.dy.abs() * 1.05)
        .toList(growable: false);
    final vertical = moved
        .where((delta) => delta.dy.abs() >= delta.dx.abs() * 0.95)
        .toList(growable: false);
    final strongest = moved.reduce(
      (current, candidate) =>
          candidate.distance > current.distance ? candidate : current,
    );
    String gesture;
    if (horizontal.isNotEmpty) {
      final dx = horizontal.fold<double>(0, (sum, delta) => sum + delta.dx);
      gesture = (dx == 0 ? strongest.dx : dx) > 0 ? 'right' : 'left';
    } else if (vertical.isNotEmpty) {
      final dy = vertical.fold<double>(0, (sum, delta) => sum + delta.dy);
      gesture = (dy == 0 ? strongest.dy : dy) < 0 ? 'up' : 'down';
    } else {
      gesture = strongest.dy < 0 ? 'up' : 'down';
    }
    if (gesture == 'up' || gesture == 'left' || gesture == 'right') {
      widget.onGesture(gesture);
    }
  }

  void _onCancel(PointerCancelEvent event) => _clear();

  void _clear() {
    _starts.clear();
    _ends.clear();
    _releasedPointers.clear();
    _maximumPointerCount = 0;
  }
}
