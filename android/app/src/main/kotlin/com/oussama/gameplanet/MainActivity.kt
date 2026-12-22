package com.oussama.gameplanet

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.BroadcastReceiver
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.database.ContentObserver
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.AudioRecordingConfiguration
import android.media.MediaRecorder
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.provider.Settings
import android.view.WindowManager
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executor
import kotlin.math.roundToInt

class MainActivity : FlutterActivity() {
    private companion object {
        const val SCREEN_AWAKE_CHANNEL = "gameplanet/screen_awake"
        const val ANDROID_LOG_CHANNEL = "gameplanet/android_log"
        const val SYSTEM_AUDIO_CHANNEL = "gameplanet/system_audio"
        const val VOICE_DOWNLOAD_CHANNEL = "gameplanet/voice_download"
        const val MESSAGES_NOTIFICATION_CHANNEL = "gameplanet_messages"
        const val MAINTENANCE_NOTIFICATION_CHANNEL = "gameplanet_maintenance"
        const val LEGACY_CALLS_NOTIFICATION_CHANNEL = "gameplanet_calls"
        const val CALLS_NOTIFICATION_CHANNEL = "gameplanet_calls_v2"
    }

    private var systemAudioChannel: MethodChannel? = null
    private var volumeObserver: ContentObserver? = null
    private var volumeReceiver: BroadcastReceiver? = null
    private var audioModeChangedListener: Any? = null
    private var audioRecordingCallback: AudioManager.AudioRecordingCallback? = null
    private var monitoredAudioManager: AudioManager? = null
    private var lastReportedVolume: Int = -1
    private var lastReportedCallAudioStateKey: String = ""

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val notificationManager = getSystemService(NotificationManager::class.java)
            val notificationAttributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            val defaultSoundUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)

            // Recreate channel if sound was previously unconfigured or null
            val existingChannel = notificationManager.getNotificationChannel(MESSAGES_NOTIFICATION_CHANNEL)
            if (existingChannel != null && existingChannel.sound == null) {
                notificationManager.deleteNotificationChannel(MESSAGES_NOTIFICATION_CHANNEL)
            }

            val channel = NotificationChannel(
                MESSAGES_NOTIFICATION_CHANNEL,
                getString(R.string.gameplanet_messages_channel_name),
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = getString(R.string.gameplanet_messages_channel_description)
                setSound(defaultSoundUri, notificationAttributes)
                enableVibration(true)
                enableLights(true)
            }
            val maintenanceSoundId = resources.getIdentifier(
                "maintenance_started",
                "raw",
                packageName,
            )
            val maintenanceSound = if (maintenanceSoundId != 0) {
                Uri.parse("android.resource://$packageName/$maintenanceSoundId")
            } else {
                null
            }
            val maintenanceAttributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            val maintenanceChannel = NotificationChannel(
                MAINTENANCE_NOTIFICATION_CHANNEL,
                getString(R.string.gameplanet_maintenance_channel_name),
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = getString(R.string.gameplanet_maintenance_channel_description)
                setSound(maintenanceSound, maintenanceAttributes)
            }
            notificationManager.createNotificationChannel(channel)
            notificationManager.createNotificationChannel(maintenanceChannel)

            val ringtoneSoundId = resources.getIdentifier(
                "call_ringtone",
                "raw",
                packageName,
            )
            val callSound = if (ringtoneSoundId != 0) {
                Uri.parse("android.resource://$packageName/$ringtoneSoundId")
            } else {
                RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
            }
            val callAttributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION_RINGTONE)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            // حذف القناة القديمة لكي يعتمد أندرويد 11-16 نغمة الرنين المحدّثة على القناة الجديدة.
            notificationManager.deleteNotificationChannel(LEGACY_CALLS_NOTIFICATION_CHANNEL)
            val callsChannel = NotificationChannel(
                CALLS_NOTIFICATION_CHANNEL,
                getString(R.string.gameplanet_calls_channel_name),
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = getString(R.string.gameplanet_calls_channel_description)
                setSound(callSound, callAttributes)
                enableVibration(true)
                enableLights(true)
            }
            notificationManager.createNotificationChannel(callsChannel)
        }
    }

    private fun getMediaVolumePercent(audioManager: AudioManager): Int {
        return try {
            val current = audioManager.getStreamVolume(AudioManager.STREAM_MUSIC)
            val max = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
            val min = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                audioManager.getStreamMinVolume(AudioManager.STREAM_MUSIC)
            } else {
                0
            }
            if (max > min) {
                (((current - min).toDouble() / (max - min).toDouble()) * 100.0).roundToInt().coerceIn(0, 100)
            } else {
                0
            }
        } catch (e: Exception) {
            Log.e("GamePlanetAudio", "getMediaVolumePercent error: ${e.message}")
            80
        }
    }

    private fun setMediaVolumePercent(audioManager: AudioManager, percent: Int, showUI: Boolean): Int {
        val clampedPercent = percent.coerceIn(0, 100)
        return try {
            val max = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
            val min = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                audioManager.getStreamMinVolume(AudioManager.STREAM_MUSIC)
            } else {
                0
            }
            val index = if (max > min) {
                min + (((clampedPercent.toDouble() / 100.0) * (max - min)).roundToInt())
            } else {
                clampedPercent
            }.coerceIn(min, max)

            val flags = if (showUI) AudioManager.FLAG_SHOW_UI else 0
            audioManager.setStreamVolume(AudioManager.STREAM_MUSIC, index, flags)
            lastReportedVolume = clampedPercent
            clampedPercent
        } catch (e: Exception) {
            Log.e("GamePlanetAudio", "setMediaVolumePercent error: ${e.message}")
            clampedPercent
        }
    }

    private fun setupVolumeObserver(audioManager: AudioManager?) {
        if (audioManager == null) return
        val mainHandler = Handler(Looper.getMainLooper())

        val notifyChange = {
            val currentPercent = getMediaVolumePercent(audioManager)
            if (currentPercent != lastReportedVolume) {
                lastReportedVolume = currentPercent
                mainHandler.post {
                    systemAudioChannel?.invokeMethod("onVolumeChanged", currentPercent)
                }
            }
        }

        try {
            volumeObserver = object : ContentObserver(mainHandler) {
                override fun onChange(selfChange: Boolean) {
                    super.onChange(selfChange)
                    notifyChange()
                }
            }
            contentResolver.registerContentObserver(
                Settings.System.CONTENT_URI,
                true,
                volumeObserver!!
            )
        } catch (e: Exception) {
            Log.w("GamePlanetAudio", "Could not register ContentObserver: ${e.message}")
        }

        try {
            volumeReceiver = object : BroadcastReceiver() {
                override fun onReceive(context: Context?, intent: Intent?) {
                    if (intent?.action == "android.media.VOLUME_CHANGED_ACTION") {
                        val streamType = intent.getIntExtra("android.media.EXTRA_VOLUME_STREAM_TYPE", -1)
                        if (streamType == AudioManager.STREAM_MUSIC || streamType == -1) {
                            notifyChange()
                        }
                    }
                }
            }
            val filter = IntentFilter("android.media.VOLUME_CHANGED_ACTION")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                registerReceiver(volumeReceiver, filter, Context.RECEIVER_EXPORTED)
            } else {
                registerReceiver(volumeReceiver, filter)
            }
        } catch (e: Exception) {
            Log.w("GamePlanetAudio", "Could not register volume BroadcastReceiver: ${e.message}")
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SCREEN_AWAKE_CHANNEL,
        ).setMethodCallHandler { call, result ->
            if (call.method != "setScreenAwake") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val enabled = call.argument<Boolean>("enabled") ?: false
            if (enabled) {
                window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            } else {
                window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            }
            result.success(null)
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            ANDROID_LOG_CHANNEL,
        ).setMethodCallHandler { call, result ->
            if (call.method != "joinDiagnostic") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val event = call.argument<String>("event") ?: "unknown"
            val operation = call.argument<String>("operation") ?: "unknown"
            val roomId = call.argument<String>("roomId") ?: "unknown"
            val roomType = call.argument<String>("roomType") ?: "unknown"
            val privacy = call.argument<String>("privacy") ?: "unknown"
            val outcome = call.argument<String>("outcome")
            val errorType = call.argument<String>("errorType")
            val error = call.argument<String>("error")
            val stack = call.argument<String>("stack")
            Log.e(
                "GamePlanetJoin",
                "event=$event operation=$operation roomId=$roomId roomType=$roomType privacy=$privacy outcome=$outcome errorType=$errorType error=$error stack=$stack",
            )
            result.success(null)
        }

        val audioManager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager
        val audioChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SYSTEM_AUDIO_CHANNEL,
        )
        systemAudioChannel = audioChannel

        audioChannel.setMethodCallHandler { call, result ->
            if (audioManager == null) {
                result.error("AUDIO_UNAVAILABLE", "AudioManager not available", null)
                return@setMethodCallHandler
            }
            when (call.method) {
                "getMediaVolume" -> {
                    val percent = getMediaVolumePercent(audioManager)
                    result.success(percent)
                }
                "setMediaVolume" -> {
                    val volume = call.argument<Int>("volume") ?: 80
                    val showUI = call.argument<Boolean>("showUI") ?: false
                    val actual = setMediaVolumePercent(audioManager, volume, showUI)
                    result.success(actual)
                }
                "getCallAudioState" -> {
                    result.success(buildCallAudioState(audioManager))
                }
                else -> result.notImplemented()
            }
        }

        setupVolumeObserver(audioManager)
        setupCallAudioMonitor(audioManager)
        setupVoiceDownloadChannel(flutterEngine)
    }

    private fun setupVoiceDownloadChannel(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            VOICE_DOWNLOAD_CHANNEL,
        ).setMethodCallHandler { call, result ->
            if (call.method != "saveVoiceToDownloads") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val sourcePath = call.argument<String>("sourcePath")?.trim().orEmpty()
            val fileName = call.argument<String>("fileName")?.trim().orEmpty()
            if (sourcePath.isEmpty() || fileName.isEmpty()) {
                result.error("INVALID_ARGS", "Missing sourcePath or fileName", null)
                return@setMethodCallHandler
            }
            Thread {
                try {
                    val savedLabel = saveVoiceFileToDownloads(File(sourcePath), fileName)
                    Handler(Looper.getMainLooper()).post {
                        if (savedLabel != null) {
                            result.success(savedLabel)
                        } else {
                            result.error("SAVE_FAILED", "Could not save voice file", null)
                        }
                    }
                } catch (e: Exception) {
                    Handler(Looper.getMainLooper()).post {
                        result.error("SAVE_FAILED", e.message, null)
                    }
                }
            }.start()
        }
    }

    private fun saveVoiceFileToDownloads(sourceFile: File, rawFileName: String): String? {
        if (!sourceFile.exists() || sourceFile.length() <= 0L) return null
        val safeName = rawFileName.replace(Regex("[^A-Za-z0-9._-]"), "_")
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val resolver = applicationContext.contentResolver
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, safeName)
                put(MediaStore.MediaColumns.MIME_TYPE, "audio/mp4")
                put(
                    MediaStore.MediaColumns.RELATIVE_PATH,
                    "${Environment.DIRECTORY_DOWNLOADS}/GamePlanet",
                )
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
            val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                ?: return null
            return try {
                resolver.openOutputStream(uri)?.use { out ->
                    sourceFile.inputStream().use { input ->
                        input.copyTo(out)
                    }
                } ?: run {
                    resolver.delete(uri, null, null)
                    return null
                }
                val doneValues = ContentValues().apply {
                    put(MediaStore.MediaColumns.IS_PENDING, 0)
                }
                resolver.update(uri, doneValues, null, null)
                "${Environment.DIRECTORY_DOWNLOADS}/GamePlanet/$safeName"
            } catch (e: Exception) {
                try {
                    resolver.delete(uri, null, null)
                } catch (_: Exception) {}
                throw e
            }
        }
        @Suppress("DEPRECATION")
        val targetBase = try {
            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        } catch (_: Exception) {
            applicationContext.getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS)
        } ?: return null
        val targetDir = File(targetBase, "GamePlanet")
        if (!targetDir.exists()) targetDir.mkdirs()
        val destFile = File(targetDir, safeName)
        sourceFile.inputStream().use { input ->
            destFile.outputStream().use { output ->
                input.copyTo(output)
            }
        }
        return destFile.absolutePath
    }

    override fun onDestroy() {
        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        volumeObserver?.let {
            try {
                contentResolver.unregisterContentObserver(it)
            } catch (_: Exception) {}
            volumeObserver = null
        }
        volumeReceiver?.let {
            try {
                unregisterReceiver(it)
            } catch (_: Exception) {}
            volumeReceiver = null
        }
        systemAudioChannel = null
        unregisterCallAudioMonitor()
        super.onDestroy()
    }

    private fun buildCallAudioState(audioManager: AudioManager): Map<String, Any> {
        val mode = audioManager.mode
        val inCallMode = mode == AudioManager.MODE_IN_CALL
        val inCommunicationMode = mode == AudioManager.MODE_IN_COMMUNICATION
        var hasCommCapture = false
        var activeRecordingCount = 0
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            try {
                val configs = audioManager.activeRecordingConfigurations
                activeRecordingCount = configs.size
                hasCommCapture = configs.any { config ->
                    config.clientAudioSource == MediaRecorder.AudioSource.VOICE_COMMUNICATION
                }
            } catch (_: Exception) {}
        }
        return mapOf(
            "audioMode" to mode,
            "inCallMode" to inCallMode,
            "inCommunicationMode" to inCommunicationMode,
            "hasCommunicationCapture" to hasCommCapture,
            "activeRecordingCount" to activeRecordingCount,
        )
    }

    private fun setupCallAudioMonitor(audioManager: AudioManager?) {
        if (audioManager == null) return
        monitoredAudioManager = audioManager
        val mainHandler = Handler(Looper.getMainLooper())
        val mainExecutor = Executor { command -> mainHandler.post(command) }

        val emitState = {
            val payload = buildCallAudioState(audioManager)
            val key = "${payload["audioMode"]}:${payload["hasCommunicationCapture"]}:${payload["activeRecordingCount"]}"
            if (key != lastReportedCallAudioStateKey) {
                lastReportedCallAudioStateKey = key
                mainHandler.post {
                    systemAudioChannel?.invokeMethod("onCallAudioStateChanged", payload)
                }
            }
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            try {
                val listener = AudioManager.OnModeChangedListener { _ ->
                    emitState()
                }
                audioManager.addOnModeChangedListener(mainExecutor, listener)
                audioModeChangedListener = listener
            } catch (e: Exception) {
                Log.w("GamePlanetAudio", "Could not register OnModeChangedListener: ${e.message}")
            }
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            try {
                val callback = object : AudioManager.AudioRecordingCallback() {
                    override fun onRecordingConfigChanged(configs: MutableList<AudioRecordingConfiguration>?) {
                        super.onRecordingConfigChanged(configs)
                        emitState()
                    }
                }
                audioManager.registerAudioRecordingCallback(callback, mainHandler)
                audioRecordingCallback = callback
            } catch (e: Exception) {
                Log.w("GamePlanetAudio", "Could not register AudioRecordingCallback: ${e.message}")
            }
        }
    }

    private fun unregisterCallAudioMonitor() {
        val audioManager = monitoredAudioManager ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val listener = audioModeChangedListener as? AudioManager.OnModeChangedListener
            if (listener != null) {
                try {
                    audioManager.removeOnModeChangedListener(listener)
                } catch (_: Exception) {}
            }
            audioModeChangedListener = null
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            audioRecordingCallback?.let { callback ->
                try {
                    audioManager.unregisterAudioRecordingCallback(callback)
                } catch (_: Exception) {}
            }
            audioRecordingCallback = null
        }
        monitoredAudioManager = null
    }
}
