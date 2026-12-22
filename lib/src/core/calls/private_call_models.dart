import 'package:cloud_firestore/cloud_firestore.dart';

/// حالة المكالمة الصوتية الخاصة في واجهة التطبيق ومحرك الحالة.
enum PrivateCallPhase {
  idle,
  outgoingRinging,
  incomingRinging,
  connecting,
  connected,
  ended,
  failed,
}

/// حالة المكالمة المخزنة في وثيقة `voiceCalls/{callId}` على Firestore.
enum PrivateCallStatus {
  ringing,
  accepted,
  rejected,
  ended,
  missed,
  busy,
  canceled,
}

/// المفاتيح العربية المعتمدة لأفضل خمس رسائل سريعة عند رفض المكالمة.
/// تُمرَّر عبر `AppStrings.of(context).text(...)` فتُترجم تلقائياً في اللغات الأربع.
const List<String> kDefaultCallQuickReplies = <String>[
  'أنا لست متاحاً الآن',
  'سأتصل بك لاحقاً',
  'أنا داخل مباراة الآن',
  'أرسل لي رسالة صوتية أو نصية',
  'أنا في مكان لا أستطيع الكلام فيه الآن',
];

class PrivateCallRecord {
  const PrivateCallRecord({
    required this.callId,
    required this.callerId,
    required this.calleeId,
    required this.callerDisplayName,
    required this.calleeDisplayName,
    required this.status,
    required this.offerSdp,
    this.answerSdp,
    this.endReason,
  });

  final String callId;
  final String callerId;
  final String calleeId;
  final String callerDisplayName;
  final String calleeDisplayName;
  final PrivateCallStatus status;
  final String offerSdp;
  final String? answerSdp;
  final String? endReason;

  factory PrivateCallRecord.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawStatus = data['status'] as String?;
    return PrivateCallRecord(
      callId: doc.id,
      callerId: (data['callerId'] as String?) ?? '',
      calleeId: (data['calleeId'] as String?) ?? '',
      callerDisplayName: (data['callerDisplayName'] as String?) ?? 'مستخدم',
      calleeDisplayName: (data['calleeDisplayName'] as String?) ?? 'مستخدم',
      status: PrivateCallStatus.values.firstWhere(
        (s) => s.name == rawStatus,
        orElse: () => PrivateCallStatus.ended,
      ),
      offerSdp: (data['offerSdp'] as String?) ?? '',
      answerSdp: data['answerSdp'] as String?,
      endReason: data['endReason'] as String?,
    );
  }
}

class PrivateCallState {
  const PrivateCallState({
    this.phase = PrivateCallPhase.idle,
    this.callId,
    this.peerId,
    this.peerDisplayName,
    this.isIncoming = false,
    this.isMinimized = false,
    this.isMicrophoneMuted = false,
    this.isSpeakerphoneOn = false,
    this.isReplySheetRequested = false,
    this.elapsedSeconds = 0,
    this.statusMessage,
  });

  const PrivateCallState.idle() : this();

  final PrivateCallPhase phase;
  final String? callId;
  final String? peerId;
  final String? peerDisplayName;
  final bool isIncoming;
  final bool isMinimized;
  final bool isMicrophoneMuted;
  final bool isSpeakerphoneOn;
  final bool isReplySheetRequested;
  final int elapsedSeconds;
  final String? statusMessage;

  bool get isBusy =>
      phase == PrivateCallPhase.outgoingRinging ||
      phase == PrivateCallPhase.incomingRinging ||
      phase == PrivateCallPhase.connecting ||
      phase == PrivateCallPhase.connected;

  String get formattedDuration {
    final total = elapsedSeconds < 0 ? 0 : elapsedSeconds;
    final hours = total ~/ 3600;
    final minutes = (total % 3600) ~/ 60;
    final seconds = total % 60;
    String twoDigits(int v) => v.toString().padLeft(2, '0');
    if (hours > 0) {
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
    return '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }

  PrivateCallState copyWith({
    PrivateCallPhase? phase,
    String? callId,
    String? peerId,
    String? peerDisplayName,
    bool? isIncoming,
    bool? isMinimized,
    bool? isMicrophoneMuted,
    bool? isSpeakerphoneOn,
    bool? isReplySheetRequested,
    int? elapsedSeconds,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return PrivateCallState(
      phase: phase ?? this.phase,
      callId: callId ?? this.callId,
      peerId: peerId ?? this.peerId,
      peerDisplayName: peerDisplayName ?? this.peerDisplayName,
      isIncoming: isIncoming ?? this.isIncoming,
      isMinimized: isMinimized ?? this.isMinimized,
      isMicrophoneMuted: isMicrophoneMuted ?? this.isMicrophoneMuted,
      isSpeakerphoneOn: isSpeakerphoneOn ?? this.isSpeakerphoneOn,
      isReplySheetRequested:
          isReplySheetRequested ?? this.isReplySheetRequested,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
    );
  }
}
