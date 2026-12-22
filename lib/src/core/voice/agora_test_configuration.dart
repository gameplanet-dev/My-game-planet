/// إعداد مؤقت لاختبار Agora على هاتفين فقط.
///
/// App ID معرّف عام للمشروع، أما الرمز فيمرر عند التشغيل عبر
/// --dart-define=AGORA_TEST_TOKEN ولا يُحفظ في المستودع أو APK النهائي.
abstract final class AgoraTestConfiguration {
  static const appId = String.fromEnvironment('AGORA_APP_ID');
  static const channelId = String.fromEnvironment(
    'AGORA_TEST_CHANNEL',
    defaultValue: 'gp_gameplanet_audio_test',
  );
  static const token = String.fromEnvironment('AGORA_TEST_TOKEN');
  static const uid = int.fromEnvironment('AGORA_TEST_UID', defaultValue: 0);

  static bool get isConfigured => token.trim().isNotEmpty;
}
