// ignore_for_file: avoid_print
// مرآة تشغيلية لعقد الصوت المكاني وتوزيع المتحدثين.
//
// التشغيل: dart run tool/spatial_audio_contract_check.dart

class SpatialAudioLayoutMock {
  static const List<double> slots = <double>[-0.8, 0.8, -0.4, 0.4, 0.0];
  static const double defaultGain = 100.0;
  static const double minPan = -1.0;
  static const double maxPan = 1.0;

  static bool isValidPan(double pan) => pan >= minPan && pan <= maxPan;

  final Map<int, double> _positions = <int, double>{};

  Map<int, double> get positions => Map<int, double>.unmodifiable(_positions);
  int get assignedCount => _positions.length;
  bool get isFull => _positions.length >= slots.length;

  double? positionFor(int uid) => _positions[uid];

  double? assign(int uid) {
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

  void release(int uid) {
    _positions.remove(uid);
  }

  void clear() {
    _positions.clear();
  }
}

int failures = 0;
int checks = 0;

void check(String label, bool ok, [String? detail]) {
  checks++;
  if (ok) {
    print('  [OK  ] $label');
  } else {
    failures++;
    print('  [FAIL] $label${detail == null ? '' : '  → $detail'}');
  }
}

void main() {
  print('=' * 66);
  print('  عقد الصوت المكاني — مرآة تشغيلية');
  print('=' * 66);
  print("");

  print('── 1. مواضع التوزيع ──');
  check(
    'المواضع الخمسة مرتبة [-0.8, 0.8, -0.4, 0.4, 0.0]',
    SpatialAudioLayoutMock.slots.length == 5 &&
        SpatialAudioLayoutMock.slots[0] == -0.8 &&
        SpatialAudioLayoutMock.slots[1] == 0.8 &&
        SpatialAudioLayoutMock.slots[2] == -0.4 &&
        SpatialAudioLayoutMock.slots[3] == 0.4 &&
        SpatialAudioLayoutMock.slots[4] == 0.0,
  );
  check('فحص صلاحية pan', SpatialAudioLayoutMock.isValidPan(-0.8) && !SpatialAudioLayoutMock.isValidPan(1.5));

  print("");
  print('── 2. الإسناد والثبات ──');
  final layout = SpatialAudioLayoutMock();
  final p1 = layout.assign(1);
  final p2 = layout.assign(2);
  check('إسناد أول متحدثين يأخذ -0.8 و 0.8', p1 == -0.8 && p2 == 0.8);
  final p1Again = layout.assign(1);
  check('الإسناد ثابت idempotent', p1Again == p1 && layout.assignedCount == 2);

  print("");
  print('── 3. السعة والامتلاء ──');
  layout.assign(3);
  layout.assign(4);
  layout.assign(5);
  check('امتلاء السعة عند 5 متحدثين', layout.isFull && layout.assignedCount == 5);
  final p6 = layout.assign(6);
  check('المتحدث السادس يعيد null (يبقى بالمنتصف)', p6 == null);

  print("");
  print('── 4. التحرير والتفريغ ──');
  layout.release(1);
  check('تحرير متحدث ينقص العدد ويتيح الموضع', layout.assignedCount == 4 && layout.assign(7) == -0.8);
  layout.clear();
  check('تفريغ الجدول يمسح كل المواضع', layout.assignedCount == 0 && layout.positions.isEmpty);

  print("");
  print('=' * 66);
  print('  النتيجة: $checks فحصاً · $failures فشل');
  print('=' * 66);
  if (failures > 0) throw StateError('$failures checks failed');
}
