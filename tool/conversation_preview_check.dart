// ignore_for_file: avoid_print
//
// مرآة تشغيلية لعقد «سطرَي المعاينة» و«اختفاء المحادثة عند فراغها».
//
// التشغيل: bash tool/run_flutter_script.sh tool/conversation_preview_check.dart
//
// **ولماذا هذا الملف موجود بدل `test/`:** `flutter test` لا يعمل في هذه البيئة
// (سببان محدَّدان موثّقان في `tool/run_flutter_script.sh`)، فيُشغَّل السكربت
// مباشرةً على `flutter_tester`.
//
// **ولماذا على المستودع الحقيقي لا على نموذج مزيّف:** لأن العطل الذي جاء يحرسه
// هو «ميزة نصف موصولة»: `sendDirectMessage` يكتب `recentMessages` على الوثيقة،
// والنموذج `previewLines` يقرؤه، والقائمة تعرضه — والناقص سطر واحد في
// `_conversationFrom` لا يراه أي فحص على النموذج وحده. فالمسار المُقاس هنا
// كامل: إرسال ⇒ مستودع ⇒ `watchConversations` ⇒ سطور المعاينة.
//
// **والعقود المحروسة:**
//
//   ١. **سطران لا سطر**، مرتّبان من الأحدث، وكل سطر بجهته (منك / من الطرف).
//      «منك» تُشتق عند العرض من `senderId` ولا تُخزَّن — فتخزينها يكون صحيحاً
//      لطرف وخاطئاً للآخر.
//   ٢. **الحدّ اثنان**: رسالة ثالثة تُخرج الأقدم.
//   ٣. **السقوط الآمن** لمحادثة سبقت الحقل: سطر واحد من `lastMessage`.
//   ٤. **`copyWith` يحمل المعاينة** — وهي الآلية التي يعتمد عليها دمج
//      المحادثات المكرّرة (`_deduplicateConversations`).
//   ٥. **الوثيقة تُحذف عند فراغها**، وتبقى إن بقي نوع آخر — وهو عقد الـWorker
//      نفسه، فاختباره على البديل يمنع أن يخالف البديلُ الإنتاج.
//
// **وحدّ هذا الملف:** لا يرى الـWorker (لا شبكة هنا)، ولا يبلغ دالّة الدمج
// الخاصة `_deduplicateConversations` (الخصوصية على مستوى المكتبة في Dart).
// فالثاني محروس بالأول (عقد `copyWith`) وبسطر واحد مقروء، لا بفحص تشغيلي.

import 'dart:async';
import 'dart:io';

import 'package:gameplanet/src/features/social/data/social_repository.dart';
import 'package:gameplanet/src/shared/models/app_user.dart';
import 'package:gameplanet/src/shared/models/direct_message.dart';

AppUser _user(String id, String name) => AppUser(
  id: id,
  email: '$id@example.com',
  displayName: name,
  handle: id,
  gender: Gender.preferNotToSay,
  bio: '',
  presence: Presence.online,
);

final _me = _user('u-me', 'أنا');
final _peer = _user('u-peer', 'وليد');

int _failures = 0;

Future<void> _check(String name, FutureOr<void> Function() body) async {
  try {
    await body();
    print('  ✔ $name');
  } catch (error) {
    _failures += 1;
    print('  ✘ $name\n      $error');
  }
}

Future<InMemorySocialRepository> _friends() async {
  final repository = InMemorySocialRepository();
  await repository.sendFriendRequest(requester: _me, recipient: _peer);
  await repository.acceptFriendRequest(
    requestId: socialConversationId(_me.id, _peer.id),
    recipientId: _peer.id,
  );
  return repository;
}

Future<void> main() async {
  print('');
  print('عقد سطرَي المعاينة في قائمة الرسائل الخاصة');

  final repository = await _friends();
  await repository.sendDirectMessage(
    sender: _peer,
    recipient: _me,
    body: 'كيف حالك؟',
  );
  await repository.sendDirectMessage(sender: _me, recipient: _peer, body: 'بخير');

  var conversations = await repository.watchConversations(_me.id).first;

  await _check('المحادثة تظهر لطرفيها', () {
    if (conversations.length != 1) {
      throw StateError('عدد المحادثات ${conversations.length} لا 1');
    }
  });

  await _check('سطران لا سطر — من الأحدث، وكل سطر بجهته', () {
    final lines = conversations.single.previewLines;
    if (lines.length != 2) {
      throw StateError('عدد السطور ${lines.length} لا 2 — المعاينة غير موصولة');
    }
    if (lines[0].body != 'بخير' || !lines[0].isMine(_me.id)) {
      throw StateError('الأحدث «${lines[0].body}» وجهتها ${lines[0].isMine(_me.id)}');
    }
    if (lines[1].body != 'كيف حالك؟' || lines[1].isMine(_me.id)) {
      throw StateError('الأقدم «${lines[1].body}» وجهتها ${lines[1].isMine(_me.id)}');
    }
  });

  await repository.sendDirectMessage(
    sender: _peer,
    recipient: _me,
    body: 'رسالة ثالثة',
  );
  conversations = await repository.watchConversations(_me.id).first;

  await _check('الحدّ اثنان: الرسالة الثالثة تُخرج الأقدم', () {
    final lines = conversations.single.previewLines;
    if (lines.length != 2) {
      throw StateError('عدد السطور ${lines.length} لا 2');
    }
    if (lines[0].body != 'رسالة ثالثة' || lines[1].body != 'بخير') {
      throw StateError('السطور: ${lines.map((line) => line.body).toList()}');
    }
    if (lines.any((line) => line.body == 'كيف حالك؟')) {
      throw StateError('«كيف حالك؟» ما زالت معروضة مع أن الحدّ اثنان');
    }
  });

  await _check('محادثة سبقت الحقل ⇒ سطر واحد من lastMessage', () {
    // توافق خلفي لا نظري: محادثات أُنشئت قبل إضافة `recentMessages` لا تحمله،
    // والسقوط إلى سطر واحد يجب أن يبقى — وإلا اختفت معاينتها كلياً.
    final legacy = DirectConversation.fromData(
      id: 'x',
      data: {'lastMessage': 'رسالة قديمة'},
      peer: _peer,
    );
    final lines = legacy.previewLines;
    if (lines.length != 1 || lines[0].body != 'رسالة قديمة') {
      throw StateError('السطور: ${lines.map((line) => line.body).toList()}');
    }
  });

  await _check('copyWith يحمل المعاينة (آلية دمج المحادثات المكرّرة)', () {
    // `_deduplicateConversations` يبني النسخة المدموجة بـ`copyWith` ليمرّ كل
    // حقل لم يُذكر. فلو أسقط `copyWith` هذا الحقل لعاد العطل من بابه.
    final merged = conversations.single.copyWith(unreadCount: 7);
    if (merged.recentMessages.length != 2) {
      throw StateError('المعاينة ضاعت في copyWith');
    }
    if (merged.lastMessage != conversations.single.lastMessage) {
      throw StateError('lastMessage ضاعت في copyWith');
    }
  });

  await _check('لا تكرار: محادثة واحدة رغم رسائل متعددة', () {
    if (conversations.length != 1) {
      throw StateError('عدد المحادثات ${conversations.length}');
    }
  });

  // ── عقد الحذف: الوثيقة تبقى إن بقي نوع، وتُحذف إن أُفرغت ─────────────────
  final mixed = await _friends();
  await mixed.sendDirectMessage(sender: _me, recipient: _peer, body: 'كتابية');
  await mixed.sendVoiceMessage(
    sender: _me,
    recipient: _peer,
    audioBytes: const [1, 2, 3],
    durationMs: 1200,
  );
  final id = socialConversationId(_me.id, _peer.id);

  await mixed.deleteTextMessages(
    conversationId: id,
    userId: _me.id,
    otherUserId: _peer.id,
  );
  var remaining = await mixed.watchConversations(_me.id).first;

  await _check('حذف الكتابية والصوتية باقية ⇒ الطرف يبقى، والمعاينة لا تعرض محذوفاً', () {
    if (remaining.isEmpty) {
      throw StateError('حُذفت المحادثة وفيها رسالة صوتية');
    }
    final lines = remaining.single.previewLines;
    // **وهذا هو العطل الثاني:** حذف الرسائل لا يُحدّث `recentMessages`، فتبقى
    // القائمة تعرض «كتابية» كآخر ما قيل وهي محذوفة. والحذف «نجح».
    if (lines.any((line) => line.body == 'كتابية')) {
      throw StateError('المعاينة تعرض رسالة محذوفة: ${lines.map((l) => l.body).toList()}');
    }
    if (lines.length != 1 || !lines.single.body.contains('صوتية')) {
      throw StateError('الباقي: ${lines.map((line) => line.body).toList()}');
    }
  });

  await _check('المعاينة تُبقي أحدث اثنتين من الباقي، من الأحدث', () async {
    final many = await _friends();
    await many.sendDirectMessage(sender: _peer, recipient: _me, body: 'كتابية');
    await many.sendVoiceMessage(
      sender: _peer,
      recipient: _me,
      audioBytes: const [1],
      durationMs: 900,
    );
    await many.sendVoiceMessage(
      sender: _me,
      recipient: _peer,
      audioBytes: const [2],
      durationMs: 950,
    );
    await many.deleteTextMessages(
      conversationId: id,
      userId: _me.id,
      otherUserId: _peer.id,
    );
    final list = await many.watchConversations(_me.id).first;
    final lines = list.single.previewLines;
    if (lines.length != 2) {
      throw StateError('عدد السطور ${lines.length} لا 2');
    }
    if (lines.any((line) => line.body == 'كتابية')) {
      throw StateError('المعاينة تعرض المحذوفة: ${lines.map((l) => l.body).toList()}');
    }
    if (!lines[0].isMine(_me.id) || lines[1].isMine(_me.id)) {
      throw StateError('ترتيب الجهات معكوس: ${lines.map((l) => l.isMine(_me.id)).toList()}');
    }
  });

  await mixed.deleteVoiceMessages(
    conversationId: id,
    userId: _me.id,
    otherUserId: _peer.id,
  );
  remaining = await mixed.watchConversations(_me.id).first;

  await _check('حذف النوع الأخير ⇒ الطرف يختفي من القائمة', () {
    // **عطل المستخدم المُبلَّغ عنه:** «أحذف الكل، أخرج، أعود فأجده هناك».
    if (remaining.isNotEmpty) {
      throw StateError('المحادثة ما زالت معروضة بعد حذف كل رسائلها');
    }
  });

  await _check('الإرسال بعد الحذف يُعيد المحادثة (الحذف ليس نهائياً)', () async {
    // الحذف يمسح الوثيقة لا الصداقة؛ فإرسال جديد يجب أن يُعيدها — وإلا صار
    // الحذف حظراً صامتاً.
    await mixed.sendDirectMessage(
      sender: _peer,
      recipient: _me,
      body: 'من جديد',
    );
    final list = await mixed.watchConversations(_me.id).first;
    if (list.length != 1 || list.single.previewLines.single.body != 'من جديد') {
      throw StateError('لم تُعَد المحادثة بعد الإرسال');
    }
  });

  print('');
  if (_failures == 0) {
    print('✔ عقد المعاينة والحذف: سطران بجهتيهما، والطرف يختفي عند فراغ المحادثة');
  } else {
    print('✘ فشل $_failures فحصاً في عقد المعاينة والحذف');
  }
  exit(_failures == 0 ? 0 : 1);
}
