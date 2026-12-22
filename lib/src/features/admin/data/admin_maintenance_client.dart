import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/device/device_id_service.dart';
import '../../auth/data/firebase_auth_service.dart';

final adminMaintenanceClientProvider = Provider<AdminMaintenanceClient>((ref) {
  return AdminMaintenanceClient(ref);
});

/// بثّ حالة الصيانة من `system/maintenance` — يُراقب انتهاءها فور إعلانها.
///
/// **ولماذا هنا:** شاشة قفل النظام كانت تفتح هذا الاشتراك بنفسها عبر
/// `FirebaseFirestore.instance`، وهي شاشة **يصلها المستخدم وهو محجوب عن
/// التطبيق** — فقراءة Firestore فيها بلا طبقة وسيطة تعني أن أي تغيير في
/// مسار الوثيقة أو قواعدها يشترط تعديل الشاشة التي لا يستطيع المستخدم
/// تجاوزها. وموضع المالك الشرعي لـ`system/maintenance` هو هذا الملف، فهو
/// من يكتبها.
///
/// **ويعيد `bool` لا الوثيقة:** الشاشة تسأل سؤالاً واحداً — «هل انتهت
/// الصيانة؟» — فلا معنى لتسريب `DocumentSnapshot` إليها.
final maintenanceActiveProvider = StreamProvider<bool>((ref) {
  return FirebaseFirestore.instance
      .collection('system')
      .doc('maintenance')
      .snapshots()
      .map((snapshot) {
    final data = snapshot.data();
    if (data == null) return false;
    return data['maintenance'] == true;
  }).handleError((_) => false);
});

class AdminMaintenanceClient {
  AdminMaintenanceClient(this._ref);

  final Ref _ref;

  static const _endpoint = String.fromEnvironment(
    'ADMIN_MAINTENANCE_ENDPOINT',
    defaultValue: 'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/admin/maintenance',
  );

  /// يقرأ رمز الهوية من مالكه الشرعي — لا من `FirebaseAuth` مباشرة.
  Future<String> _requireToken() async {
    final token = await _ref
        .read(firebaseAuthServiceProvider)
        .currentIdToken(forceRefresh: true);
    if (token == null || token.isEmpty) throw Exception('No token');
    return token;
  }

  Future<Map<String, dynamic>> getConfig() async {
    final token = await _requireToken();
    final fingerprint = await DeviceIdService().getDeviceFingerprint();
    final response = await http.get(
      Uri.parse(_endpoint),
      headers: {
        'Authorization': 'Bearer $token',
        'X-Device-Fingerprint': fingerprint,
      },
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to get maintenance config');
    }
    final dynamic data = jsonDecode(response.body);
    if (data is Map<String, dynamic>) {
      final config = data['config'];
      if (config is Map<String, dynamic>) return config;
    }
    return {};
  }

  Future<void> updateConfig({
    required bool maintenance,
    required String minimumSupportedVersion,
    required String latestVersion,
    required String updateUrl,
    required String maintenanceMessage,
    required String updateMessage,
    bool broadcastNotice = false,
  }) async {
    final token = await _requireToken();
    final fingerprint = await DeviceIdService().getDeviceFingerprint();

    // Direct Firestore update for instant real-time sync across all connected devices
    //
    // **لا نُسقط خطأ هذه الكتابة.** كان هنا `catch (_) {}` يبتلع كل سبب فشل،
    // فكان المشرف يرى «لا يريد التفعيل» بلا أي تفسير — بينما الحقيقة أن
    // الكتابة رُفضت (قواعد، اتصال، أو صلاحية). وكتابة Firestore لا تُرفض
    // برمز HTTP بل بـ`FirebaseException`، فالابتلاع يعني فقدان السبب الوحيد
    // الذي كان يمكن قراءته. نُسجّل السبب ونُكمل: المسار الثاني (الخادم) قد
    // ينجح، فإن نجح فهو المُلزِم لأن الخادم هو من يزامن إلى Firestore.
    String? firestoreError;
    try {
      final isMessageEmpty = maintenanceMessage.trim().isEmpty;
      final payload = <String, dynamic>{
        'maintenance': maintenance,
        'minimumSupportedVersion': minimumSupportedVersion.trim(),
        'latestVersion': latestVersion.trim(),
        'updateUrl': updateUrl.trim(),
        'maintenanceMessage': maintenanceMessage.trim(),
        'updateMessage': updateMessage.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (isMessageEmpty) {
        payload['broadcastAlert'] = FieldValue.delete();
      }
      await FirebaseFirestore.instance.doc('system/maintenance').set(
        payload,
        SetOptions(merge: true),
      );
    } on FirebaseException catch (error) {
      firestoreError = '${error.code}: ${error.message ?? ''}';
    } catch (error) {
      firestoreError = error.toString();
    }

    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'X-Device-Fingerprint': fingerprint,
      },
      body: jsonEncode({
        'maintenance': maintenance,
        'minimumSupportedVersion': minimumSupportedVersion,
        'latestVersion': latestVersion,
        'updateUrl': updateUrl,
        'maintenanceMessage': maintenanceMessage,
        'updateMessage': updateMessage,
        'broadcastNotice': broadcastNotice,
      }),
    );
    if (response.statusCode != 200) {
      // جسم الردّ يحمل السبب الحقيقي. و`401` هنا **لا يعني أنك لست مسؤولاً
      // دائماً**: فحص الصلاحية يقع بعد استدعاء الدوّار، فإن نفدت حصته فشل
      // الطلب قبل الفحص فيُعاد 401 مضلِّلاً. نعرض النصّ لنمنع هذا اللبس.
      final serverReason = _describeServerFailure(response);
      throw Exception(
        'تعذّر حفظ إعدادات الصيانة (رمز ${response.statusCode}): $serverReason'
        '${firestoreError == null ? '' : ' — وكتابة Firestore المباشرة فشلت أيضاً ($firestoreError)'}',
      );
    }
  }

  /// يستخرج سبب الفشل من جسم ردّ الخادم بدل إسقاطه.
  static String _describeServerFailure(http.Response response) {
    try {
      final dynamic body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) {
        final error = body['error'];
        if (error is String && error.isNotEmpty) {
          return switch (error) {
            'unauthorized' =>
              'رُفض الطلب. إن كان حسابك مسؤولاً فالسبب الأرجح نفاد حصة الخادم '
                  'اليومية — تُصفَّر الساعة 01:00 بتوقيتك ثم يعمل.',
            'maintenance_control_not_configured' =>
              'مركز الصيانة غير مربوط بالخادم.',
            'maintenance_control_failed' =>
              'فشل الخادم في كتابة الإعدادات. أعد المحاولة بعد قليل.',
            _ => error,
          };
        }
      }
    } catch (_) {
      // جسم غير قابل للقراءة — نُكمل بالرمز وحده
    }
    return response.body.isEmpty ? 'بلا تفصيل من الخادم' : response.body;
  }

  Future<void> broadcastNotice({
    required String message,
    String? title,
  }) async {
    final token = await _requireToken();
    final fingerprint = await DeviceIdService().getDeviceFingerprint();

    // Direct Firestore write for instant real-time broadcast across all active screens
    //
    // **خطأ الكتابة لا يُبتلع** — نفس درس `updateConfig` أعلاه: الابتلاع يجعل
    // الفشل يبدو «لم يحدث شيء» بدل «رُفض لسبب كذا».
    String? firestoreError;
    try {
      final alertId = DateTime.now().millisecondsSinceEpoch.toString();
      final broadcastTitle = title?.trim().isNotEmpty == true
          ? title!.trim()
          : 'تنبيه صيانة — GamePlanet';
      await FirebaseFirestore.instance.doc('system/maintenance').set({
        'broadcastAlert': {
          'id': alertId,
          'title': broadcastTitle,
          'message': message.trim(),
          'createdAt': DateTime.now().toIso8601String(),
        },
        'maintenanceMessage': message.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      firestoreError = '${error.code}: ${error.message ?? ''}';
    } catch (error) {
      firestoreError = error.toString();
    }

    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'X-Device-Fingerprint': fingerprint,
      },
      body: jsonEncode({
        'action': 'broadcast_notice',
        'noticeMessage': message.trim(),
        'noticeTitle': title?.trim(),
      }),
    );
    if (response.statusCode != 200) {
      throw Exception(
        'تعذّر إرسال التنبيه (رمز ${response.statusCode}): '
        '${_describeServerFailure(response)}'
        '${firestoreError == null ? '' : ' — وكتابة Firestore المباشرة فشلت أيضاً ($firestoreError)'}',
      );
    }
  }
}
