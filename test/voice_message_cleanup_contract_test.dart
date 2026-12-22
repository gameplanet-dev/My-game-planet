import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/voice/voice_message_client.dart';

/// عقد **تنظيف مقاطع الرسائل الصوتية** — ما يبقى بعد رسالة لم تُرسل،
/// وما يبقى على الجهاز بعد حذف المحادثة.
///
/// **ثلاثة أعطال في مسار واحد:**
///
///  1. **حذف صوت محادثة يمحو صوت كل المحادثات.** `deleteVoiceMessages`
///     كانت تنادي `deleteAllLocalVoices()` — يحذف مجلد المقاطع كله: محادثة
///     أخرى، ومقطعاً جارٍ تشغيله، وتسجيلات لم تُرسل بعد.
///  2. **حذف المحادثة يترك مقاطعها على الجهاز.** الخادم يمسح الوثائق
///     والمقاطع، والجهاز يحتفظ بنسخها إلى الأبد — فالمحادثة المحذوفة تبقى
///     قابلة للسماع من مخزن التطبيق.
///  3. **الرسالة المرفوضة تترك مقطعها.** الرفع يسبق معاملة Firestore لأن
///     المعاملة تحتاج رابطاً جاهزاً. فإن رفضت المعاملة (لا صداقة، حظر،
///     تعارض) لم توجد رسالة تشير إلى المقطع، وبقي على الخادم سبعة أيام
///     يُقرأ بلا مصادقة، وعلى الجهاز بلا حدّ.
///
/// **والقراءة تُطبّع `\r\n`** لأن `readAsStringSync` لا يطبّع أسطر ويندوز.
String readSource(String relativePath) =>
    File(relativePath).readAsStringSync().replaceAll('\r\n', '\n');

/// جسم دالّة داخل [source]: من توقيعها إلى أول `@override` بعدها.
///
/// **ولماذا لا `indexOf` وحدها:** التوقيع موجود مرّتين على الأقل — في
/// الواجهة المجرّدة، وفي تنفيذ `FirestoreSocialRepository`، وفي
/// `InMemorySocialRepository`. والبحث الأول يعيد **التصريح** لا التنفيذ،
/// فيمرّ الفحص على فراغ.
String methodBody(String source, String signature) {
  final start = source.indexOf(signature);
  if (start < 0) return '';
  final end = source.indexOf('@override', start);
  return source.substring(start, end < 0 ? source.length : end);
}

void main() {
  final repository = readSource(
    'lib/src/features/social/data/social_repository.dart',
  );
  // التنفيذ الحقيقي وحده — لا الواجهة ولا النسخة الاختبارية.
  final firestoreStart = repository.indexOf('class FirestoreSocialRepository');
  final inMemoryStart = repository.indexOf('class InMemorySocialRepository');
  final firestore = repository.substring(firestoreStart, inMemoryStart);
  final chatScreen = readSource(
    'lib/src/features/messages/presentation/direct_chat_screen.dart',
  );
  final workerIndex =
      '${readSource('agora_token_worker/src/index.js')}\n'
      '${readSource('agora_token_worker/src/http_helpers.js')}\n'
      '${readSource('agora_token_worker/src/maintenance_assets.js')}';
  final workerVoice = readSource('agora_token_worker/src/voice_messages.js');

  group('حذف الصوت — المحادثة وحدها لا كل الجهاز', () {
    test('لا حذف شامل لمقاطع الجهاز', () {
      expect(
        repository.contains('VoiceStorageService.deleteAllLocalVoices()'),
        isFalse,
        reason:
            'حذف صوت محادثة واحدة كان يمحو مقاطع المحادثات الأخرى '
            'والتسجيلات غير المرسلة',
      );
    });

    test('deleteVoiceMessages يحذف مقاطع محادثته', () {
      final body = methodBody(firestore, 'Future<void> deleteVoiceMessages(');
      expect(body.contains('_collectLocalVoiceIdsIn(conversationId)'), isTrue);
      expect(body.contains('_deleteLocalVoices(localVoiceIds)'), isTrue);
    });

    test('deleteConversation يحذف مقاطع محادثته أيضاً', () {
      final body = methodBody(firestore, 'Future<void> deleteConversation(');
      expect(body.contains('_collectLocalVoiceIdsIn(conversationId)'), isTrue);
      expect(
        body.contains('_deleteLocalVoices(localVoiceIds)'),
        isTrue,
        reason:
            'الخادم يمسح والمقطع يبقى على الجهاز — محادثة محذوفة تُسمع',
      );
    });

    test('المعرّفات تُجمع قبل نداء الخادم لا بعده', () {
      // ── الترتيب هو الإصلاح نفسه ──────────────────────────────────────
      //
      // الخادم يحذف وثائق الرسائل (وفي المحادثة يحذف وثيقتها الأب). فإن
      // جاء الاستعلام بعده عاد بلا شيء، فتصير القائمة فارغة دائماً —
      // ويبدو الكود سليماً والاختبار السابق يمرّ لأنه لا يفحص الترتيب.
      for (final signature in [
        'Future<void> deleteVoiceMessages(',
        'Future<void> deleteConversation(',
      ]) {
        final body = methodBody(firestore, signature);
        final collectIndex = body.indexOf('_collectLocalVoiceIdsIn(conversationId)');
        final serverIndex = body.indexOf('SocialModerationClient().execute(');
        expect(collectIndex, greaterThan(-1), reason: 'لا جمع للمعرّفات في $signature');
        expect(serverIndex, greaterThan(-1));
        expect(
          collectIndex,
          lessThan(serverIndex),
          reason:
              'الجمع بعد الحذف الخادمي يعيد صفر وثيقة، فلا يُحذف ملف محلي '
              'واحد — وهو العطل نفسه الذي جاء الإصلاح ليمنعه',
        );
      }
    });

    test('الاستعلام يغطّي الصوت بنوعه وبرابطه', () {
      // شرط الرسالة الصوتية في النموذج (`DirectMessage.isVoice`) هو
      // `type == 'voice'` **أو** وجود `audioUrl`، لأن الرسائل القديمة كُتبت
      // قبل إضافة `type`. والاعتماد على أحدهما يترك النصف الآخر.
      expect(firestore.contains("collection.where('type', isEqualTo: 'voice')"), isTrue);
      expect(firestore.contains("collection.where('audioUrl', isGreaterThan: '')"), isTrue);
    });

    test('الحذف بعد نجاح الخادم لا قبله', () {
      final body = methodBody(firestore, 'Future<void> deleteVoiceMessages(');
      final serverIndex = body.indexOf('SocialModerationAction.deleteVoiceMessages');
      final localIndex = body.indexOf('_deleteLocalVoices(localVoiceIds)');
      expect(serverIndex, greaterThan(-1));
      expect(
        localIndex,
        greaterThan(serverIndex),
        reason:
            'حذف المقطع المحلي قبل نجاح الخادم يعني رسالة باقية بلا صوت '
            'إن فشل الطلب',
      );
    });
  });

  group('الإرسال — الرسالة الفاشلة لا تترك مقطعاً', () {
    test('فشل المعاملة يحذف المقطع المحلي والبعيد ثم يعيد الرمي', () {
      final body = methodBody(firestore, 'Future<void> sendVoiceMessage(');
      expect(
        body.contains('await VoiceStorageService.deleteLocalVoice(messageReference.id);'),
        isTrue,
        reason: 'بقي التسجيل في مجلد التطبيق بعد رسالة لم تُكتب',
      );
      expect(
        body.contains('await voiceClient.delete(messageId: messageReference.id);'),
        isTrue,
        reason: 'بقي المقطع على الخادم سبعة أيام بلا رسالة تشير إليه',
      );
      expect(body.contains('rethrow;'), isTrue, reason: 'يجب ألّا يُبتلع سبب الفشل');
    });

    test('العميل يُغلق في النهاية لا بعد الرفع', () {
      // كان `whenComplete(dispose)` يُغلق العميل بمجرّد انتهاء الرفع، فتصير
      // محاولة الحذف عند فشل المعاملة على عميل مغلق — أي لا تحذف شيئاً.
      expect(repository.contains('.whenComplete(voiceClient.dispose)'), isFalse);
      expect(repository.contains('voiceClient.dispose();'), isTrue);
      final body = methodBody(firestore, 'Future<void> sendVoiceMessage(');
      final deleteIndex = body.indexOf('await voiceClient.delete(');
      final disposeIndex = body.indexOf('voiceClient.dispose();');
      expect(disposeIndex, greaterThan(deleteIndex));
    });

    test('شاشة المحادثة تُعلن سبب الرفض لا نصّاً عامّاً', () {
      // **والقصّ على الدالة لا على الملف:** `on StateError catch (error)`
      // موجودة في `_send` (الرسائل النصية) قبل هذا الإصلاح — ففحص الملف
      // كله يمرّ حتى لو أُزيلت من مسار الصوت، وهذا هو بالضبط العطل الذي
      // يُفترض أن يمنعه هذا الاختبار.
      final start = chatScreen.indexOf('Future<void> _stopAndSendVoiceRecording(');
      expect(start, greaterThan(-1), reason: 'تغيّر اسم الدالة أو موقعها');
      final end = chatScreen.indexOf('Widget build(BuildContext context)', start);
      final body = chatScreen.substring(start, end < 0 ? chatScreen.length : end);
      expect(
        body.contains('on StateError catch (error)'),
        isTrue,
        reason:
            '`catch (_)` يمحو «لا يمكن المراسلة قبل قبول الصداقة» و«لا '
            'يمكنك إرسال رسالة إلى هذا المستخدم» ويقول «تعذر إرسال الرسالة»',
      );
      expect(
        body.contains('AppStrings.of(context).errorText(error.message)'),
        isTrue,
      );
    });
  });

  group('الخادم — الحذف للمرسل وحده', () {
    test('مسار حذف المقطع موجود ومصادَق عليه', () {
      expect(
        workerIndex.contains("request.method === 'DELETE'") &&
            workerIndex.contains("'/v1/voice-messages/'"),
        isTrue,
        reason: 'بلا هذا المسار لا يستطيع العميل سحب مقطع رسالة فاشلة',
      );
      expect(workerIndex.contains("'X-Requester-Id': firebaseUser.uid"), isTrue);
    });

    test('المرسل يُكتب من الرمز لا من جسم الطلب', () {
      expect(workerIndex.contains('withVoiceSender(request, firebaseUser.uid)'), isTrue);
      expect(workerIndex.contains('payload.senderId = uid;'), isTrue);
    });

    test('الكائن يرفض الحذف من غير المرسل', () {
      expect(workerVoice.contains("X-Requester-Id"), isTrue);
      expect(workerVoice.contains("stored.senderId !== requesterId"), isTrue);
      expect(workerVoice.contains("json({ error: 'forbidden' }, 403)"), isTrue);
    });

    test('النداء الداخلي (حذف الحساب) لا يُمنع', () {
      // حذف الحساب ينادي الكائن بلا ترويسة هوية — ولا يصل إليه من الخارج
      // لأن الكائن لا يُوجَّه إليه إلا عبر Worker.
      expect(workerVoice.contains("if (requesterId) {"), isTrue);
    });
  });

  group('عنوان الحذف مشتقّ من عنوان الرفع', () {
    test('يُزيل لاحقة /upload ويضع المعرّف', () {
      expect(
        VoiceMessageClient.deleteUrlFor(
          'https://example.test/v1/voice-messages/upload',
          'abc',
        ),
        'https://example.test/v1/voice-messages/abc',
      );
    });

    test('عنوان بلا لاحقة يبقى كما هو', () {
      expect(
        VoiceMessageClient.deleteUrlFor(
          'https://example.test/v1/voice-messages',
          'abc',
        ),
        'https://example.test/v1/voice-messages/abc',
      );
    });

    test('العنوان الافتراضي في العميل يشتقّ عنواناً صحيحاً', () {
      expect(
        VoiceMessageClient.deleteUrlFor(VoiceMessageClient.endpoint, 'm-1'),
        endsWith('/v1/voice-messages/m-1'),
      );
    });
  });
}
