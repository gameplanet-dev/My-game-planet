import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/strings/goalball_start_settings.dart';
import 'package:gameplanet/src/shared/models/goalball_match.dart';

int? parseArabicOrWesternInt(String raw) {
  if (raw.trim().isEmpty) return null;
  const arabicIndic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  var s = raw.trim();
  for (int i = 0; i < 10; i++) {
    s = s.replaceAll(arabicIndic[i], '$i');
    s = s.replaceAll(persian[i], '$i');
  }
  return int.tryParse(s);
}

String? validateFreeGoalsDuration(String raw) {
  final parsed = parseArabicOrWesternInt(raw);
  if (parsed != null && parsed > 30) {
    return 'الحد الأقصى هو ثلاثين دقيقة';
  }
  return null;
}

void main() {
  group('Goalball Free Goals Duration Tests', () {
    test('تحويل الأرقام العربية والهندية والغربية إلى أعداد صحيحة', () {
      expect(parseArabicOrWesternInt('30'), equals(30));
      expect(parseArabicOrWesternInt('٣٠'), equals(30));
      expect(parseArabicOrWesternInt('۳۰'), equals(30));
      expect(parseArabicOrWesternInt('35'), equals(35));
      expect(parseArabicOrWesternInt('٣٥'), equals(35));
      expect(parseArabicOrWesternInt('۳۵'), equals(35));
      expect(parseArabicOrWesternInt(''), isNull);
      expect(parseArabicOrWesternInt('abc'), isNull);
    });

    test('التحقق من أن إدخال أكبر من 30 يرجع خطأ الحد الأقصى هو ثلاثين دقيقة', () {
      expect(validateFreeGoalsDuration('35'), equals('الحد الأقصى هو ثلاثين دقيقة'));
      expect(validateFreeGoalsDuration('٣٥'), equals('الحد الأقصى هو ثلاثين دقيقة'));
      expect(validateFreeGoalsDuration('31'), equals('الحد الأقصى هو ثلاثين دقيقة'));
      expect(validateFreeGoalsDuration('٣١'), equals('الحد الأقصى هو ثلاثين دقيقة'));
      expect(validateFreeGoalsDuration('30'), isNull);
      expect(validateFreeGoalsDuration('٣٠'), isNull);
      expect(validateFreeGoalsDuration('15'), isNull);
      expect(validateFreeGoalsDuration('١'), isNull);
    });

    test('GoalballMatch يحفظ ويفسر مدة 30 دقيقة بدقة مع نمط freeGoals', () {
      final now = DateTime.now();
      final endsAt = now.millisecondsSinceEpoch + 30 * 60 * 1000;
      final match = GoalballMatch.fromData(
        roomId: 'room_1',
        data: {
          'status': 'running',
          'gameMode': 'freeGoals',
          'durationMinutes': 30,
          'endsAt': endsAt,
          'playerOneId': 'p1',
          'playerTwoId': 'p2',
          'ballHolderId': 'p1',
          'playerOneScore': 0,
          'playerTwoScore': 0,
        },
        createdAt: now.toUtc(),
      );

      expect(match.isFreeGoals, isTrue);
      expect(match.durationMinutes, equals(30));
      expect(match.endsAt, equals(endsAt));
      expect(match.remainingMinutes(now), equals(30));
    });

    test('GoalballMatch يقيد المدد التي تتجاوز 30 دقيقة إلى 30 كحد أقصى', () {
      final match = GoalballMatch.fromData(
        roomId: 'room_2',
        data: {
          'status': 'running',
          'gameMode': 'freeGoals',
          'durationMinutes': 60,
          'endsAt': DateTime.now().millisecondsSinceEpoch + 60 * 60 * 1000,
          'playerOneId': 'p1',
          'playerTwoId': 'p2',
        },
        createdAt: DateTime.now().toUtc(),
      );

      expect(match.durationMinutes, equals(30));
    });

    test('نصوص الحد الأقصى 30 دقيقة مترجمة في كل لغات المشروع', () {
      expect(
        englishGoalballStartSettings['الحد الأقصى هو ثلاثين دقيقة'],
        equals('The maximum is 30 minutes'),
      );
      expect(
        frenchGoalballStartSettings['الحد الأقصى هو ثلاثين دقيقة'],
        equals('Le maximum est de 30 minutes'),
      );
      expect(
        spanishGoalballStartSettings['الحد الأقصى هو ثلاثين دقيقة'],
        equals('El máximo es de 30 minutos'),
      );

      expect(
        englishGoalballStartSettings['مدة الأهداف الحرة من 1 إلى 30 دقيقة.'],
        equals('Free-goals duration must be between 1 and 30 minutes.'),
      );
      expect(
        frenchGoalballStartSettings['مدة الأهداف الحرة من 1 إلى 30 دقيقة.'],
        equals('La durée des buts libres doit être comprise entre 1 et 30 minutes.'),
      );
      expect(
        spanishGoalballStartSettings['مدة الأهداف الحرة من 1 إلى 30 دقيقة.'],
        equals('La duración de los goles libres debe estar entre 1 y 30 minutos.'),
      );
    });
  });
}
