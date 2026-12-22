import 'package:audio_session/audio_session.dart';

import '../audio/system_audio_service.dart';

/// مصدر المقاطعة الصوتية أثناء وجود اللاعب داخل الدردشة الصوتية للغرفة.
enum VoiceCallInterruptionSource {
  privateCall,
  externalCall,
}

/// هل الحدث الصوتي القادم من نظام التشغيل يستوجب الخروج التام من صوت الغرفة؟
///
/// يتجاهل [AudioInterruptionType.duck] عمداً حتى لا تقطع تنبيهات النظام
/// أو قارئ الشاشة (TalkBack) اتصال الغرفة؛ بينما تقطع مكالمات الهاتف،
/// WhatsApp، Telegram وأي مقاطعة [AudioInterruptionType.pause] الاتصال
/// بالكامل لحماية الخصوصية ومنع اختلاط الأصوات.
bool shouldSuspendRoomVoiceForAudioInterruption(
  AudioInterruptionEvent event, {
  required bool isInRoomVoice,
  required bool isPrivateCallActive,
}) {
  if (!isInRoomVoice || isPrivateCallActive) return false;
  if (!event.begin) return false;
  return event.type == AudioInterruptionType.pause;
}

/// هل تشير حالة AudioManager في أندرويد (بدون READ_PHONE_STATE) إلى مكالمة خارجية نشطة؟
bool shouldSuspendRoomVoiceForNativeCallState(
  CallAudioState callAudioState, {
  required bool isInRoomVoice,
  required bool isPrivateCallActive,
}) {
  if (!isInRoomVoice || isPrivateCallActive) return false;
  return callAudioState.inCallMode;
}

/// هل انتهت المكالمة الخارجية ويمكن إعادة اللاعب إلى صوت الغرفة مكتوم الميكروفون؟
bool shouldResumeRoomVoiceFromExternalCall({
  AudioInterruptionEvent? interruption,
  CallAudioState? callAudioState,
  required bool isSuspendedForExternalCall,
  required bool isPrivateCallActive,
}) {
  if (!isSuspendedForExternalCall || isPrivateCallActive) return false;
  if (interruption != null && !interruption.begin) {
    return true;
  }
  if (callAudioState != null) {
    final busyWithExternalCall =
        callAudioState.inCallMode ||
        (callAudioState.inCommunicationMode &&
            callAudioState.hasCommunicationCapture);
    return !busyWithExternalCall;
  }
  return false;
}
