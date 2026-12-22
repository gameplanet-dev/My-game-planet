// عقد **أصوات النتيجة في لعبة ٩٩**: من يسمع ماذا.
//
// **العطل الذي وُلد هذا الملف من أجله:** كان فرع `eliminated` يُشغّل
// `gameLoss` لكل من في الغرفة بلا شرط. فالفائز كان يسمع صوت خسارة خصمه،
// ثم يسمع صوت فوزه بعد أجزاء من الثانية — صوتان متناقضان في اللحظة نفسها.
//
// **ولماذا فحص نصّ المصدر لا سلوكاً؟** المعالج `_handleNinetyNineEvent` دالّة
// خاصة داخل `part of` على حالة شاشة الغرفة: لا تُستدعى إلا ببناء الشاشة كاملة
// (Firestore + Agora + سوكِت حيّ). فالعقد يُثبَّت على موضع الشرط في الشيفرة،
// وهو نمط الحرّاس الموجود في المشروع (`prelaunch_round4_contract_test` وغيره).
//
// **وما لا يُثبِته:** أن الجهاز الفعلي يُخرج الصوت. ذلك فحص بشري على جهازين.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _panelPath =
    'lib/src/features/rooms/presentation/room_detail/room_detail_ninety_nine.dart';

String _read(String path) => File(path).readAsStringSync();

/// يستخرج جسم `case '<name>':` حتى بداية الحالة التالية.
///
/// **ولا يُستعمل `substring` على نصّ ثابت بعده** لأن ترتيب الحالات قد يتغيّر
/// بلا أن يتغيّر المعنى، فيصير الحارس يكذب على شيفرة سليمة.
String _caseBlock(String source, String name) {
  final start = source.indexOf("case '$name':");
  if (start < 0) return '';
  final next = source.indexOf('\n      case ', start + 1);
  final end = next < 0 ? source.length : next;
  return source.substring(start, end);
}

void main() {
  final source = _read(_panelPath);

  group('٩٩ — صوت الخسارة شخصي', () {
    test('صوت الخسارة في `eliminated` مشروط بهوية المُقصى', () {
      final block = _caseBlock(source, 'eliminated');
      expect(block, isNotEmpty, reason: 'لا حالة `eliminated` — تغيّر اسم الحدث؟');

      final gate = block.indexOf('eliminatedIds.contains(currentUserId)');
      final loss = block.indexOf('AppSound.gameLoss');

      expect(gate, isNonNegative, reason: 'لا شرط على هوية المُقصى');
      expect(loss, isNonNegative, reason: 'صوت الخسارة اختفى من الإقصاء');
      expect(
        gate,
        lessThan(loss),
        reason:
            'صوت الخسارة يُشغَّل قبل شرط الهوية ⇒ يسمعه الفائز والمشاهد أيضاً',
      );
      expect(
        loss,
        block.lastIndexOf('AppSound.gameLoss'),
        reason: 'صوت الخسارة يُشغَّل مرّتين في الحالة نفسها',
      );
    });

    test('صوت الجزاء لا يُكرَّر في `eliminated`', () {
      final block = _caseBlock(source, 'eliminated');
      expect(
        block.contains('ninetyNinePenalty66Or99'),
        isFalse,
        reason:
            'حدث `cardPlayed` يحمل `outcome` فيُشغِّل جزاءه أصلاً قبل الإقصاء '
            'مباشرةً؛ فإعادته هنا تُسمع النغمة مرّتين',
      );
    });

    test('الحالة لا تُشغّل تسلسلاً عاماً يسمعه كل من في الغرفة', () {
      final block = _caseBlock(source, 'eliminated');
      expect(
        block.contains('playNinetyNineSequence'),
        isFalse,
        reason: 'التسلسل غير المشروط هو ما جعل الصوت يصل إلى غير المعنيّ',
      );
    });
  });

  group('٩٩ — صوت الفوز للفريق الفائز وحده', () {
    test('صوت الفوز في `finished` مشروط بعضوية الفريق الفائز', () {
      final block = _caseBlock(source, 'finished');
      expect(block, isNotEmpty, reason: 'لا حالة `finished`');

      final gate = block.indexOf('userTeam?.id == winnerTeamId');
      final win = block.indexOf('AppSound.gameWin');

      expect(gate, isNonNegative, reason: 'لا شرط على هوية الفريق');
      expect(win, isNonNegative, reason: 'صوت الفوز اختفى');
      expect(gate, lessThan(win), reason: 'صوت الفوز قبل شرط الهوية');
    });

    test('الخسارة لا تُشغَّل عند النهاية', () {
      final block = _caseBlock(source, 'finished');
      expect(
        block.contains('AppSound.gameLoss'),
        isFalse,
        reason:
            'كل خاسر مرّ بـ`eliminated` وسمع خسارته هناك؛ وإعادتها هنا '
            'تُسمعها مرّتين — وفي الوضع الفردي متعدّد اللاعبين يُقصى اللاعب '
            'والمباراة مستمرّة، فلا يصحّ تأخير الصوت إلى النهاية',
      );
    });
  });

  group('٩٩ — الخادم يرسل هوية المُقصى', () {
    test('حدث `eliminated` يحمل `eliminatedPlayerIds`', () {
      final server = _read('agora_token_worker/src/ninety_nine_match.js');
      expect(
        server.contains('eliminatedPlayerIds'),
        isTrue,
        reason:
            'العميل يشترط هوية المُقصى؛ فلو لم يرسلها الخادم لصمت صوت '
            'الخسارة عند كل إقصاء',
      );
    });

    test('حدث `finished` يحمل `winnerTeamId`', () {
      final server = _read('agora_token_worker/src/ninety_nine_match.js');
      expect(
        server.contains("broadcast('finished', { winnerTeamId"),
        isTrue,
        reason: 'بلا هوية الفريق الفائز لا يمكن حصر صوت الفوز',
      );
    });
  });
}
