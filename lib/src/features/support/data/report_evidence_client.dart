import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/support/report_evidence_logic.dart';
import '../../../core/voice/voice_storage_service.dart';

/// نتيجة رفع مقطع دليل واحد.
class ReportEvidenceUpload {
  const ReportEvidenceUpload({
    required this.evidenceId,
    required this.url,
  });

  /// معرّف الدليل في المخزن — يُحفظ في التذكرة (لا في الوصف).
  final String evidenceId;

  /// رابط القراءة. **للمشرف وحده:** الخادم يردّه 403 لغير المشرف.
  final String url;
}

/// ما يحتاجه مستودع التذاكر من مخزن الأدلة: الحذف وحده.
///
/// **ولماذا واجهة ضيّقة لا العميل كله:** المستودع لا يرفع ولا يقرأ — يحذف.
/// ولو أخذ `ReportEvidenceClient` كاملاً لاحتاج كل اختبار للمستودع شبكةً
/// حقيقية أو عميلاً مزيّفاً بكل أساليبه. بهذه الواجهة يكفي في الاختبار كائن
/// واحد بأسطورة واحدة.
abstract interface class ReportEvidenceDeleter {
  /// يحذف مقطعاً واحداً. يُعيد `true` إن صار غير موجود (حُذف الآن أو كان
  /// محذوفاً أصلاً) و`false` إن تعذّر.
  Future<bool> deleteEvidence(String evidenceId);
}

/// عميل رفع أدلة البلاغ.
///
/// **المشكلة التي يحلّها:** رسالة صوتية في محادثة يعيش ملفها على الخادم ٧ أيام
/// فقط (`TTL_MS` في `voice_messages.js`). فلو أرفقنا رابطها في تذكرة لَصار
/// الدليل ميتاً بعد أسبوع، والإدارة تفتح التذكرة فلا تجد ما تسمعه — وذلك
/// أسوأ من عدم الإرفاق، لأن المُبلِّغ ظنّ أنه أرفق.
///
/// **فالحل نسخة لا رابط:** نُنزّل المقطع (أو نأخذه من الجهاز إن وُجد) ثم
/// نرفعه إلى مخزن الأدلة المستقل، فنعيش النسخة ما بقيت التذكرة.
///
/// **ولا نرفع من الجهاز مباشرة بلا المرور بـ`getOrDownloadVoice`:** الرسالة
/// قد تكون وردت من الطرف الآخر ولم تُنزَّل بعد، فالملف المحلي غير موجود أصلاً.
class ReportEvidenceClient implements ReportEvidenceDeleter {
  ReportEvidenceClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String uploadEndpoint = String.fromEnvironment(
    'REPORT_EVIDENCE_ENDPOINT',
    defaultValue:
        'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/report-evidence/upload',
  );

  static const String _publicBase =
      'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/report-evidence';

  /// يغلق عميل HTTP الذي يملكه هذا الكائن.
  ///
  /// **ولماذا دالّة صريحة لا `autoDispose`:** المزوّد يُنشئ العميل عند أول
  /// طلب ويبقى حيّاً، والعميل يُمسك اتصالات مفتوحة. وبلا هذا الإغلاق تبقى
  /// الاتصالات معلّقة بعد انتهاء عمر المزوّد — تسريب صامت لا يُرى إلا في
  /// عدّاد الاتصالات. والمستدعي هو من يملكه، فيُغلقه هو (`ref.onDispose`).
  void dispose() => _client.close();

  /// يرفع مقاطع الأدلة الصوتية واحداً واحداً ويُعيد ما نجح.
  ///
  /// **ولماذا لا نُفشل الكل عند فشل واحد:** قد يكون المقطع تالفاً أو ضاع من
  /// الخادم بعد ٧ أيام وبقي على جهاز المرسل فقط. فإسقاط البلاغ كله بسبب مقطع
  /// واحد يمنع المُبلِّغ من الإبلاغ أصلاً. نرفع ما أمكن ونُبيّن ما فشل.
  Future<List<ReportEvidenceUpload>> uploadAll({
    required String ticketId,
    required List<ReportEvidenceClipRequest> clips,
  }) async {
    var token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null || token.isEmpty) {
      throw StateError('يجب تسجيل الدخول لرفع دليل البلاغ.');
    }

    final uploaded = <ReportEvidenceUpload>[];
    for (final clip in clips) {
      final localPath = await VoiceStorageService.getOrDownloadVoice(
        messageId: clip.messageId,
        audioUrl: clip.sourceUrl,
      );
      if (localPath == null) {
        // المقطع لم يُنزَّل ولم يوجد محلياً — نتجاوزه ونتابع الباقي.
        continue;
      }
      final file = File(localPath);
      if (!await file.exists()) continue;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) continue;

      final payload = jsonEncode({
        'id': clip.evidenceId,
        'ticketId': ticketId,
        'messageId': clip.messageId,
        'authorId': clip.authorId,
        'authoredByMe': clip.authoredByMe,
        'sentAt': clip.sentAtIso,
        'durationMs': clip.durationMs,
        'mimeType': 'audio/m4a',
        'audioBase64': base64Encode(bytes),
      });

      try {
        var response = await _client
            .post(
              Uri.parse(uploadEndpoint),
              headers: {
                'Content-Type': 'application/json; charset=utf-8',
                'Authorization': 'Bearer $token',
              },
              body: payload,
            )
            .timeout(const Duration(seconds: 45));

        // **التوكن يُجدَّد مرة واحدة عند 401.**
        //
        // كان هذا الطلب يقرأ التوكن مرة واحدة قبل الحلقة. ومن يختار عدة
        // مقاطع ثم يقضي دقيقة في الاختيار يجد التوكن انتهى عند المقطع
        // الثاني — فتُرمى استجابته `continue` **بصمت**، ويُرسل البلاغ إلى
        // الإدارة ناقصاً بلا أن يعرف أحد. والدليل الناقص أسوأ من غيابه، لأن
        // المشرف يقرأ التذكرة ويحكم على وقائع لم يسمعها.
        //
        // والتجديد مرة واحدة لا في كل تكرار: `getIdToken(true)` نداء شبكة
        // كامل، وتكراره عند كل فشل يحوّل بلاغاً واحداً إلى عاصفة طلبات.
        if (response.statusCode == 401) {
          final refreshed = await FirebaseAuth.instance.currentUser
              ?.getIdToken(true);
          if (refreshed != null && refreshed.isNotEmpty && refreshed != token) {
            token = refreshed;
            response = await _client
                .post(
                  Uri.parse(uploadEndpoint),
                  headers: {
                    'Content-Type': 'application/json; charset=utf-8',
                    'Authorization': 'Bearer $token',
                  },
                  body: payload,
                )
                .timeout(const Duration(seconds: 45));
          }
        }

        if (response.statusCode != 200) continue;
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['ok'] != true) continue;
        uploaded.add(
          ReportEvidenceUpload(
            evidenceId: clip.evidenceId,
            url: '$_publicBase/${clip.evidenceId}.m4a',
          ),
        );
      } catch (_) {
        // شبكة أو مهلة — نتابع المقطع التالي، فبعض الدليل خير من لا دليل.
        continue;
      }
    }
    return uploaded;
  }

  /// يحذف مقطع دليل من المخزن.
  ///
  /// **ولماذا صار للحذف طريق الآن:** المخزن يعرف `DELETE` منذ كُتب، والموجّه
  /// لم يكن يمرّره — فبقي كل مقطع مرفوعاً أبداً حتى بعد حذف تذكرته. والتعليق
  /// في المخزن يقول «التخلص منه مسؤولية حذف التذكرة»، وحذف التذكرة لم يكن
  /// يملك طريقاً إلى هنا. فتراكمت مقاطع بلاغات ملغاة بلا حدّ.
  ///
  /// **والنتيجة ثلاثية لا ثنائية:** `true` (لم يبق له وجود)، و`false` (تعذّر
  /// — شبكة أو رفض). والفصل مقصود لأن المستدعي يقرّر: عند حذف تذكرة نُكمل
  /// حتى لو فشل مقطع، لأن فشل تنظيف مقطع لا يجوز أن يمنع المستخدم من حذف
  /// بياناته.
  @override
  Future<bool> deleteEvidence(String evidenceId) async {
    final id = evidenceId.trim();
    if (id.isEmpty) return true;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    String? token = await user.getIdToken();
    if (token == null || token.isEmpty) {
      token = await user.getIdToken(true);
    }
    if (token == null || token.isEmpty) return false;
    try {
      final response = await _client
          .delete(
            Uri.parse('$_publicBase/$id.m4a'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 20));
      // `404` تعني «لا شيء لتحذفه» — وهي نجاح من منظور التنظيف. والخادم
      // يعيد `200` للحذف المتكرّر أصلاً، لكن نحتاط لنسخة خادم أقدم.
      if (response.statusCode == 200 || response.statusCode == 404) return true;
      return false;
    } catch (_) {
      return false;
    }
  }
}

/// وصف مقطع واحد يحتاج الرفع ينتجه **المنطق الخالص** (`reportEvidenceClips`)
/// ولا يُعاد تعريفه هنا: لو تعدّد التعريف لانحرف أحدهما عن الآخر بصمت.
final reportEvidenceClientProvider = Provider<ReportEvidenceClient>((ref) {
  final client = ReportEvidenceClient();
  // **الإغلاق مسؤولية من أنشأه.** كان المزوّد يعيد عميلاً بلا مالك يُغلقه،
  // فيبقى `http.Client` حيّاً بلا مستخدم إلى نهاية عمر التطبيق.
  ref.onDispose(client.dispose);
  return client;
});
