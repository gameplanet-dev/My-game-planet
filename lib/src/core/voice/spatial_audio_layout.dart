import 'dart:math' as math;

/// توزيع مواضع أصوات المتحدثين في بيئة ثلاثية الأبعاد (3D Spatial Audio).
///
/// تم بناء "نظام المائدة المستديرة" لـ 30 مقعداً حول اللاعب الذي يجلس في المركز.
class SpatialAudioLayout {
  SpatialAudioLayout();

  /// أقصى عدد للمقاعد الافتراضية في الغرفة
  static const int maxSeats = 30;

  /// نصف القطر (المسافة بين المتحدث واللاعب المركزي بالأمتار)
  static const double radius = 2.0;

  /// المواضع المتاحة (كإحداثيات 3D: [x, y, z])
  /// - المحور X: يمين/يسار
  /// - المحور Y: أعلى/أسفل (دائماً 0 لأنهم يجلسون في نفس المستوى)
  /// - المحور Z: أمام/خلف
  static final List<List<double>> slots = List.generate(maxSeats, (index) {
    // الزاوية بالراديان (دائرة كاملة 360 درجة مقسمة على عدد المقاعد)
    final double angle = (index * 2 * math.pi) / maxSeats;
    
    // حساب الإحداثيات الدائرية
    // x = يمين ويسار
    // z = الأمام والخلف
    final double x = radius * math.sin(angle);
    final double y = 0.0;
    final double z = radius * math.cos(angle);
    
    return [x, y, z];
  });

  final Map<int, List<double>> _positions = <int, List<double>>{};

  /// المواضع المُسنَدة حالياً.
  Map<int, List<double>> get positions => Map<int, List<double>>.unmodifiable(_positions);

  int get assignedCount => _positions.length;
  bool get isFull => _positions.length >= slots.length;

  List<double>? positionFor(int uid) => _positions[uid];

  /// يُسند مقعداً 3D للمتحدث.
  List<double>? assign(int uid) {
    final existing = _positions[uid];
    if (existing != null) return existing;
    for (final slot in slots) {
      if (!_positions.containsValue(slot)) {
        _positions[uid] = slot;
        return slot;
      }
    }
    return null;
  }

  /// يُحرّر موضع المتحدث عند مغادرته.
  void release(int uid) {
    _positions.remove(uid);
  }

  void clear() {
    _positions.clear();
  }
}
