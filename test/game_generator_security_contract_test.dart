// عقد «الدفعة الثامنة» — منظومة توليد الألعاب تُلحق بالمعمارية الأمنية.
//
// **لماذا ملفٌّ ثانٍ:** الدفعة السابعة أغلقت ثغرات التطبيق والخادم القائمين.
// وهذه تُغلق **مصدر** الألعاب القادمة: قالبٌ يولّد لعبة بلا فحص صلاحية ولا
// إشعار طرد يعني أن كل لعبة جديدة ترث الثغرة نفسها من يوم ولادتها. وإصلاح
// القالب مرة واحدة أغلى أثراً من إصلاح عشر ألعاب.
//
// **وطريقة الفحص:** تُقرأ الشيفرة المنفَّذة وحدها بعد حذف سطور التعليق. الشرح
// في هذه الملفات يذكر الشيفرة المحذوفة بالحرف («كان `'token': token` هنا»)،
// ففحصٌ خام يجد العطل **في التعليق** فيظنّه قائماً.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _template = 'tool/create_game_package_template.mjs';
const _importer = 'tool/import_game_package.mjs';
const _uninstaller = 'tool/game_import/uninstall_game.mjs';
const _registry = 'agora_token_worker/src/imported_games/imported_games_registry.js';
const _presence = 'agora_token_worker/src/room_presence.js';
const _prompt = 'tool/game_import/GAME_PACKAGE_PROMPT.md';

String _read(String path) {
  final file = File(path);
  if (!file.existsSync()) {
    fail('ملف مفقود: $path');
  }
  return file.readAsStringSync();
}

/// يحذف سطور التعليق الكاملة (`//` و`#`) — الشيفرة المنفَّذة وحدها تُفحص.
String _code(String source) => source
    .split('\n')
    .where((line) => !line.trimLeft().startsWith('//'))
    .where((line) => !line.trimLeft().startsWith('#'))
    .join('\n');

/// المقطع بين علامتين — لتقييد الفحص بقالب واحد دون سواه.
String _between(String source, String from, String to) {
  final start = source.indexOf(from);
  expect(start, greaterThanOrEqualTo(0), reason: 'لم يُعثر على البداية: $from');
  final end = source.indexOf(to, start + from.length);
  expect(end, greaterThan(start), reason: 'لم يُعثر على النهاية: $to');
  return source.substring(start, end);
}

void main() {
  group('قالب worker/match.js', () {
    late String matchTemplate;

    setUpAll(() {
      final source = _code(_read(_template));
      matchTemplate = _between(source, 'function match(className)', 'function route(');
    });

    test('يستورد فحص الصلاحية اللحظي من وحدة الصلاحيات المشتركة', () {
      expect(
        matchTemplate,
        contains("import { refreshGamePermissions } from '../../game_permissions.js';"),
        reason:
            'بلا هذا الاستيراد تُقرأ الصلاحية من ترويسة الاتصال مرة واحدة، '
            'فسحبها لا يسري على اتصال مفتوح أبداً',
      );
    });

    test('يقرأ الصلاحية قبل كل أمر إداري لا عند فتح الاتصال', () {
      expect(matchTemplate, contains('static adminCommands = new Set(['));
      for (final command in [
        'start_game',
        'pause_game',
        'resume_game',
        'add_bot',
        'remove_bot',
        'ban_bot',
        'unban_bot',
        'remove_player',
        'replace_player',
        'set_spectator',
        'transfer_ownership',
      ]) {
        expect(
          matchTemplate,
          contains("'$command',"),
          reason: 'الأمر $command يجب أن يُعيد قراءة الصلاحية قبل تنفيذه',
        );
      }
      expect(
        matchTemplate,
        contains('await refreshGamePermissions(this.env, {'),
        reason: 'الاستدعاء نفسه هو الشرط — إعلان القائمة وحده لا يفحص شيئاً',
      );
      expect(
        matchTemplate,
        contains('session.isOwner = refreshed.isOwner === true;'),
        reason:
            'النتيجة الحية تُكتب في الجلسة بالمنح وبالسحب معاً — '
            'الكتابة عند المنح وحده تُبقي true بعد السحب',
      );
    });

    test('أوامر التشكيل تُرفض لغير المالك برمز owner_only', () {
      // كل أمر تشكيل يجب أن يحمل شرط المالك نفسه؛ ووجود الشرط في أمر واحد
      // لا يكفي — البوتات والاستبدال والإزالة ثلاثة أبواب للعطل نفسه.
      final ownerOnlyBlocks = RegExp(
        r"case '(?:add_bot|remove_bot|ban_bot|unban_bot|replace_player)'[\s\S]{0,220}?!isOwner",
      ).allMatches(matchTemplate).length;
      expect(
        ownerOnlyBlocks,
        5,
        reason:
            'خمسة أوامر تشكيل يجب أن تُفحص بـisOwner (وجدنا $ownerOnlyBlocks)؛ '
            'canManageGame يكفي لأوامر التشغيل وحدها',
      );
      expect(matchTemplate, contains("message: 'owner_only'"));
    });

    test('يعالج إشعار الطرد الداخلي قبل فحص Upgrade', () {
      final fetchBody = _between(matchTemplate, 'async fetch(request)', 'send(socket, data)');
      final internalAt = fetchBody.indexOf("'x-gameplanet-internal'");
      final upgradeAt = fetchBody.indexOf("get('Upgrade')");
      expect(internalAt, greaterThanOrEqualTo(0), reason: 'الإشعار الداخلي غير معالج');
      expect(upgradeAt, greaterThanOrEqualTo(0));
      expect(
        internalAt,
        lessThan(upgradeAt),
        reason:
            'الطلب الداخلي ليس مقبساً: فحص Upgrade قبله يردّه بـ426 '
            'فلا يُخرج العضو المنقطع من المباراة',
      );
      expect(fetchBody, contains("'/member-removed'"));
      expect(fetchBody, contains("headers.get('x-gameplanet-user-id')"));
    });

    test('يُغلق مقبس المطرود برمز 4001 لا بإغلاق عادي', () {
      expect(
        matchTemplate,
        contains("close(4001, 'removed_from_room')"),
        reason:
            'العميل يعيد الاتصال بعد 1000، فيعود المطرود إلى مقعده — '
            'والرمز 4001 هو ما يجعله يتوقف',
      );
    });
    test('حظر البوت يبث bot_room_banned وفك حظره يبث bot_room_unbanned', () {
      final banBody = _between(matchTemplate, "case 'ban_bot':", 'break;');
      expect(
        banBody,
        contains("'bot_room_banned'"),
        reason: 'حظر البوت يجب أن يبث bot_room_banned ليُشغَّل صوت الحظر المميز لا صوت الطرد',
      );
      expect(
        banBody,
        isNot(contains("'bot_removed'")),
        reason: 'بث bot_removed عند الحظر يجعل الحزمة المولَّدة تشغّل صوت الطرد بدل الحظر',
      );
      final unbanBody = _between(matchTemplate, "case 'unban_bot':", 'break;');
      expect(
        unbanBody,
        contains("'bot_room_unbanned'"),
        reason: 'فك حظر البوت يجب أن يطابق ما يقرؤه room_actions.dart',
      );
    });
  });

  group('قالب flutter/game_live_client.dart', () {
    late String clientTemplate;

    setUpAll(() {
      final source = _code(_read(_template));
      clientTemplate = _between(
        source,
        'Future<void> connect({bool spectator = false}) async {',
        'Future<void> _attemptReconnect',
      );
    });

    test('رمز المصادقة لا يُرسل في رابط WebSocket', () {
      expect(
        clientTemplate,
        isNot(contains("'token': token")),
        reason: 'الروابط تُسجَّل في سجلات الوسطاء، فالرمز فيها تسرّب',
      );
      expect(
        clientTemplate,
        contains("'Authorization': 'Bearer"),
        reason: 'الرمز يُرسل في الترويسة — وهي الطريقة الوحيدة التي يقرأها الخادم',
      );
    });

    test('الإغلاق الحاسم 4001 و1008 يوقف إعادة الاتصال', () {
      expect(clientTemplate, contains('final closeCode = channel.closeCode;'));
      expect(
        clientTemplate,
        contains('if (closeCode == 4001 || closeCode == 1008)'),
        reason: 'بلا هذا الفحص يعيد العميل الاتصال بعد الطرد فيُبطل الطرد',
      );
      expect(clientTemplate, contains('_permanentlyClosed = true;'));
      expect(
        clientTemplate,
        contains('if (_closed || _permanentlyClosed) return;'),
        reason: 'الراية بلا حارس في جدولة المحاولة لا تمنع شيئاً',
      );
    });

    test('الفتح الصريح يُلغي حكم الطرد — العودة متفرجاً ممكنة', () {
      // الفحص على جسم `connect` كاملاً: التصفير في أوّله قبل بناء الرابط،
      // فمقطعٌ يبدأ من `queryParams` لا يراه.
      final connectBody = _between(
        clientTemplate,
        'Future<void> connect({bool spectator = false}) async {',
        'final queryParams',
      );
      expect(
        connectBody,
        contains('_permanentlyClosed = false;'),
        reason:
            'لو لم تُلغَ في connect() لبقي المطرود ممنوعاً من مشاهدة '
            'المباراة إلى الأبد حتى بعد إعادة تشغيل التطبيق',
      );
    });
  });

  group('قالب room_actions.dart', () {
    test('زر إضافة البوت للمالك وحده', () {
      final source = _code(_read(_template));
      final body = _between(source, 'Future<void> showGameAddBot({', 'await showModalBottomSheet');
      expect(
        body,
        contains('if (!room.isOwner(currentUserId)) return;'),
        reason:
            'الخادم يرفض بـowner_only، فإظهار الزر لمدير المباريات '
            'يُنتج نافذة تُفتح ثم يُرفض أمرها',
      );
      expect(body, isNot(contains('hasGameManagementPermission')));
    });

    test('نوافذ القوائم السفلية غير قابلة للإغلاق بالنقر الخارجي', () {
      final source = _code(_read(_template));
      for (final fn in ['showGameHowToPlay', 'showGameStartGame', 'showGameAddBot']) {
        final body = _between(source, 'Future<void> $fn({', 'builder: (dialogContext)');
        expect(
          body,
          contains('isDismissible: false,'),
          reason: '$fn يجب أن يحتوي isDismissible: false لمنع قارئ الشاشة من نطق تمويه ورفضه',
        );
      }
    });
  });

  group('قالب flutter/game_panel.dart', () {
    test('نافذة نتيجة المباراة غير قابلة للإغلاق بالنقر الخارجي', () {
      final source = _code(_read(_template));
      final body = _between(source, 'Future<void> _showMatchResult({', 'builder: (dialogContext)');
      expect(
        body,
        contains('barrierDismissible: false,'),
        reason: '_showMatchResult يجب أن يحتوي barrierDismissible: false لمنع نطق تمويه ورفضه',
      );
    });
  });

  group('بوابة الجودة', () {
    test('تحرس إتاحة النوافذ المنبثقة من زر الرفض الوهمي', () {
      final source = _code(_read('tool/game_import/quality_gate.mjs'));
      expect(
        source,
        contains('modalBarrierAccessibilityProblems'),
        reason: 'بوابة الجودة يجب أن تفحص barrierDismissible و isDismissible',
      );
    });
  });

  group('مستورد الحزم', () {
    late String importer;

    setUpAll(() {
      importer = _code(_read(_importer));
    });

    test('يستعمل دوال الإزالة في وضع التحديث', () {
      // **الفحص على مواضع النداء لا على الاستيراد.** وجود الاسم في قائمة
      // الاستيراد لا يُثبت أنه يُنادى: دالّة مستوردة غير مستعملة تُمرّر
      // الاختبار وتترك العطل في مكانه.
      for (final call in [
        'removeFlutterRegistration(flutterRegistry, id)',
        'removeFlutterImports(',
        'removeCatalogEntry(gameDefinition, id)',
        'removeWorkerRegistration(workerRegistry, id)',
      ]) {
        expect(
          importer,
          contains(call),
          reason:
              'التحديث إزالةٌ ثم إدراج؛ وبلا $call يبقى السجل يصف '
              'الحزمة القديمة فلا يصل خطّاف جديد',
        );
      }
    });

    test('لا يُسقط كتابة السجلات في وضع التحديث', () {
      expect(
        importer,
        isNot(contains('arguments_.update ? flutterRegistry :')),
        reason: 'هذا الشرط هو العطل نفسه: نسخ الملفات وترك السجل قديماً',
      );
      expect(
        importer,
        isNot(contains('arguments_.update ? [] : [')),
        reason: 'قائمة الكتابة كانت تُفرَّغ في التحديث فلا يُكتب أي سجل',
      );
      expect(importer, contains('[flutterRegistryPath, updatedFlutterRegistry],'));
      expect(importer, contains('[gameDefinitionPath, updatedGameDefinition],'));
      expect(importer, contains('[workerRegistryPath, updatedWorkerRegistry],'));
    });

    test('يكتب سطر ربط نوع الغرفة بالـbinding عند الاستيراد', () {
      expect(importer, contains("workerBindings: '// GAME_IMPORT:BINDINGS',"));
      expect(
        importer,
        contains('marker.workerBindings'),
        reason:
            'بلا هذا السطر لا يعرف room_presence كائن اللعبة الجديدة، '
            'فيبقى مقعد المنقطع مشغولاً في مباراة جارية',
      );
      expect(importer, contains(r"// GAME_IMPORT:${id}`"));
    });
  });

  group('سجل الألعاب المستوردة', () {
    test('يُصدّر دالة حلّ الربط وخريطته', () {
      // العلامة سطر تعليق كامل، و`_code` يحذف سطور التعليق — فتُقرأ من الأصل.
      final raw = _read(_registry);
      final source = _code(raw);
      expect(source, contains('export const IMPORTED_GAME_BINDINGS = {'));
      expect(source, contains('export function resolveImportedGameBinding(env, roomType)'));
      expect(
        raw,
        contains('// GAME_IMPORT:BINDINGS'),
        reason: 'العلامة هي موضع الإدراج للمستورد، وغيابها يوقف الاستيراد',
      );
    });

    test('كل سطر ربط موسوم بمعرّف لاعبه — وإلا لم يُحذف معه', () {
      final source = _code(_read(_registry));
      final lines = source
          .split('\n')
          .where((line) => line.contains("_MATCH',"))
          .toList();
      expect(lines, isNotEmpty);
      for (final line in lines) {
        expect(
          line,
          contains('// GAME_IMPORT:'),
          reason: 'سطر بلا وسم يبقى بعد إزالة اللعبة ويشير إلى binding محذوف: $line',
        );
      }
    });
  });

  group('حضور الغرفة', () {
    test('الخريطة الثابتة تُستكمل بحلّ من السجل', () {
      final source = _code(_read(_presence));
      expect(
        source,
        contains("import { resolveImportedGameBinding } from './imported_games/imported_games_registry.js';"),
      );
      final body = _between(source, 'async notifyGameServerMemberRemoved(', 'async deleteRoomData');
      expect(
        body,
        contains('resolveImportedGameBinding(this.env, type)'),
        reason:
            'الاحتياط هو الإصلاح: الألعاب الخمس الأساسية وحدها في الخريطة، '
            'فكل لعبة مستوردة كانت خارج نظام الطرد',
      );
    });
  });

  group('مزيل الحزم', () {
    test('يحذف سطر ربط النوع بالـbinding', () {
      final source = _code(_read(_uninstaller));
      expect(
        source,
        contains(r'`GAME_IMPORT:${id}`'),
        reason: 'بلا هذا الوسم يبقى سطر الربط بعد الإزالة',
      );
    });

    test('حدود القسم تُحسب بحدوده لا برقم ثابت', () {
      final source = _code(_read(_uninstaller));
      expect(
        source,
        isNot(contains('lines.slice(i, i + 6)')),
        reason:
            'نافذة الستة أسطر تبتلع القسم التالي (ثلاثة أسطر)، '
            'فتحذف إزالةُ لعبةٍ binding وmigration اللعبة السابقة',
      );
      expect(source, contains('lines.slice(i, end)'));
    });
  });

  group('الوثائق', () {
    test('المطالبة المعتمدة تفرض الحرّاس الثلاثة', () {
      final text = _read(_prompt);
      for (final needle in [
        'refreshGamePermissions',
        'X-GamePlanet-Internal: room-presence',
        '4001',
        'owner_only',
      ]) {
        expect(text, contains(needle), reason: 'المطالبة لا تذكر $needle');
      }
    });

    test('المطالبات النصية القديمة تحيل إلى الملف المعتمد', () {
      for (final legacy in [
        'gameplanet games promt.txt',
        'tool/game_import/مطالبة_موحدة_لكل_ألعاب_GamePlanet.txt',
        'tool/game_import/المطالبة_الموحدة_المحسنة_GamePlanet_v2.txt',
      ]) {
        final text = _read(legacy);
        expect(
          text,
          contains('tool/game_import/GAME_PACKAGE_PROMPT.md'),
          reason: '$legacy يجب أن يُحيل إلى المطالبة المعتمدة لا أن ينافسها',
        );
        expect(text.length, lessThan(2000), reason: '$legacy ما زال نسخة كاملة');
      }
    });
  });
}
