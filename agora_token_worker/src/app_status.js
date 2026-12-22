// الاحتياطي يُستعمل فقط إن غاب المتغيّر من wrangler.toml أو كان غير صالح.
// وأُبقي متطابقاً مع الإصدار المنشور: قيمة أقدم تعني أن الخادم يعرض على
// التطبيق «تحديث» إلى نسخة هي أصل التطبيق نفسه.
//
// **ويُحدَّث مع `pubspec.yaml` و`app_status_client.dart` في التغيير نفسه:**
// الثلاثة أرقام يجب أن تتطابق، وإلا عرض الخادم على تطبيق 1.0.5 تحديثاً إلى
// 1.0.4 — أي «حدّث» بلا شيء يُحدَّث، ولا يزول التنبيه أبداً. وهو أسوأ من
// تنبيه كاذب مرة واحدة: يبقى على الشاشة إلى أن يُصلَح الخادم.
const DEFAULT_VERSION = '1.0.6';

export function appStatusFor(env, appVersion, override = {}) {
  const minimumSupportedVersion = normalizeVersion(
    override.minimumSupportedVersion ||
      env.GAMEPLAN_MIN_SUPPORTED_VERSION || '1.0.0',
  );
  const envLatest = normalizeVersion(env.GAMEPLAN_LATEST_VERSION || DEFAULT_VERSION);
  const candidateLatest = override.latestVersion
    ? normalizeVersion(override.latestVersion)
    : envLatest;
  const latestVersion = compareVersions(candidateLatest, envLatest) >= 0
    ? candidateLatest
    : envLatest;
  const updateUrl = typeof (override.updateUrl || env.GAMEPLAN_UPDATE_URL) === 'string'
    ? (override.updateUrl || env.GAMEPLAN_UPDATE_URL).trim()
    : '';
  const maintenance = override.maintenance === true || ['1', 'true', 'on', 'maintenance']
    .includes(String(env.GAMEPLAN_MAINTENANCE_MODE || '').toLowerCase());
  const maintenanceMessage = override.maintenanceMessage ||
    env.GAMEPLAN_MAINTENANCE_MESSAGE ||
    'الخادم تحت الصيانة. يرجى الخروج من التطبيق والمحاولة بعد اكتمال التحديث.';
  const updateMessage = override.updateMessage ||
    env.GAMEPLAN_UPDATE_MESSAGE ||
    'يوجد تحديث جديد. حدّث التطبيق إلى آخر إصدار لاستخدام GamePlanet.';
  const normalizedAppVersion = normalizeVersion(appVersion || DEFAULT_VERSION);
  const updateRequired = compareVersions(
    normalizedAppVersion,
    minimumSupportedVersion,
  ) < 0;

  if (maintenance) {
    return {
      status: 'maintenance',
      message: maintenanceMessage,
      updateUrl,
      minimumSupportedVersion,
      latestVersion,
    };
  }
  if (updateRequired) {
    return {
      status: 'updateRequired',
      message: updateMessage,
      updateUrl,
      minimumSupportedVersion,
      latestVersion,
    };
  }
  return {
    status: 'online',
    updateUrl,
    minimumSupportedVersion,
    latestVersion,
  };
}

function normalizeVersion(value) {
  const match = String(value).trim().match(/^(\d+)\.(\d+)\.(\d+)/);
  return match ? `${Number(match[1])}.${Number(match[2])}.${Number(match[3])}` : DEFAULT_VERSION;
}

function compareVersions(left, right) {
  const a = normalizeVersion(left).split('.').map(Number);
  const b = normalizeVersion(right).split('.').map(Number);
  for (let index = 0; index < 3; index += 1) {
    if (a[index] !== b[index]) return a[index] - b[index];
  }
  return 0;
}
