package com.yhe39658.veloce

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.os.SystemClock
import android.os.VibrationEffect
import android.os.Vibrator
import androidx.core.app.NotificationCompat

/**
 * 休息结束的持续闹铃音频（走 STREAM_ALARM 最大音量 + 振动）。
 * 前台 Dart 确认/跳过和后台 AlarmReceiver 触发都走同一个对象，避免双份声音。
 */
object RestEndAlarmAudio {
    private var player: MediaPlayer? = null
    private var vibrator: Vibrator? = null

    @Synchronized
    fun start(context: Context) {
        stop()
        try {
            val app = context.applicationContext
            val audio = app.getSystemService(Context.AUDIO_SERVICE) as AudioManager
            audio.setStreamVolume(
                AudioManager.STREAM_ALARM,
                audio.getStreamMaxVolume(AudioManager.STREAM_ALARM),
                0
            )
            val uri: Uri? = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            if (uri != null) {
                val p = MediaPlayer()
                p.setAudioStreamType(AudioManager.STREAM_ALARM)
                p.isLooping = true
                p.setDataSource(app, uri)
                p.prepare()
                p.start()
                player = p
            }
            val v = app.getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                v.vibrate(VibrationEffect.createWaveform(longArrayOf(0, 600, 500), 0))
            } else {
                @Suppress("DEPRECATION")
                v.vibrate(longArrayOf(0, 600, 500), 0)
            }
            vibrator = v
        } catch (e: Exception) {
            android.util.Log.d("VeloceRestAlarm", "start audio failed: ${e.message}")
        }
    }

    @Synchronized
    fun stop() {
        try {
            player?.stop()
        } catch (_: Exception) {
        }
        try {
            player?.release()
        } catch (_: Exception) {
        }
        player = null
        try {
            vibrator?.cancel()
        } catch (_: Exception) {
        }
        vibrator = null
    }
}

object RestAlarmScheduler {
    const val CHANNEL_ID = "rest_end_alarm_v1"
    const val NOTIFICATION_ID = 4202
    private const val REQUEST_CODE = 4200
    private const val ACTION_REST_END = "com.yhe39658.veloce.REST_END_ALARM"

    fun ensureChannel(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(NotificationManager::class.java)
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return
        val soundUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        val channel = NotificationChannel(
            CHANNEL_ID,
            context.getString(R.string.notif_channel_rest_end_name),
            NotificationManager.IMPORTANCE_HIGH
        ).apply {
            description = context.getString(R.string.notif_channel_rest_end_desc)
            enableVibration(true)
            vibrationPattern = longArrayOf(0, 600, 500, 600)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            if (soundUri != null) setSound(soundUri, attrs)
        }
        manager.createNotificationChannel(channel)
    }

    private fun pendingIntent(context: Context): PendingIntent {
        val intent = Intent(context, RestEndAlarmReceiver::class.java).apply {
            action = ACTION_REST_END
        }
        return PendingIntent.getBroadcast(
            context,
            REQUEST_CODE,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    /** 精确闹钟（Doze 下允许触发）；没有精确闹钟权限时退回不精确贪睡模式。 */
    fun schedule(context: Context, seconds: Int): String {
        ensureChannel(context)
        val app = context.applicationContext
        val manager = app.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val triggerAt = SystemClock.elapsedRealtime() + seconds.coerceAtLeast(1) * 1000L
        val pi = pendingIntent(app)
        val canExact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            manager.canScheduleExactAlarms()
        return try {
            if (canExact) {
                manager.setExactAndAllowWhileIdle(
                    AlarmManager.ELAPSED_REALTIME_WAKEUP,
                    triggerAt,
                    pi
                )
                "exact"
            } else {
                manager.setAndAllowWhileIdle(
                    AlarmManager.ELAPSED_REALTIME_WAKEUP,
                    triggerAt,
                    pi
                )
                "inexact"
            }
        } catch (e: SecurityException) {
            manager.setAndAllowWhileIdle(
                AlarmManager.ELAPSED_REALTIME_WAKEUP,
                triggerAt,
                pi
            )
            "inexact"
        }
    }

    fun cancel(context: Context) {
        val app = context.applicationContext
        val manager = app.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pi = pendingIntent(app)
        manager.cancel(pi)
        pi.cancel()
    }

    fun stopAndClear(context: Context) {
        cancel(context)
        RestEndAlarmAudio.stop()
        val nm = context.applicationContext.getSystemService(NotificationManager::class.java)
        nm.cancel(NOTIFICATION_ID)
        nm.cancel(TimerService.COMPLETION_NOTIFICATION_ID)
    }
}

class RestEndAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val app = context.applicationContext
        val pm = app.getSystemService(Context.POWER_SERVICE) as PowerManager
        val wakeLock = pm.newWakeLock(
            PowerManager.PARTIAL_WAKE_LOCK,
            "veloce:rest_end_alarm"
        )
        try {
            wakeLock.acquire(15000)
            RestAlarmScheduler.ensureChannel(app)
            RestEndAlarmAudio.start(app)
            val launch = app.packageManager.getLaunchIntentForPackage(app.packageName)?.apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            } ?: Intent()
            val contentIntent = PendingIntent.getActivity(
                app,
                4201,
                launch,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val soundUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            val attrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            val builder = NotificationCompat.Builder(app, RestAlarmScheduler.CHANNEL_ID)
                .setSmallIcon(R.drawable.ic_launcher)
                .setContentTitle(app.getString(R.string.notif_rest_done_title))
                .setContentText(app.getString(R.string.notif_rest_done_text))
                .setPriority(NotificationCompat.PRIORITY_MAX)
                .setCategory(NotificationCompat.CATEGORY_ALARM)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                .setVibrate(longArrayOf(0, 600, 500, 600))
                .setAutoCancel(true)
                .setContentIntent(contentIntent)
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O && soundUri != null) {
                builder.setSound(soundUri)
            }
            val manager = app.getSystemService(NotificationManager::class.java)
            manager.notify(RestAlarmScheduler.NOTIFICATION_ID, builder.build())
        } catch (e: Exception) {
            android.util.Log.d("VeloceRestAlarm", "receiver failed: ${e.message}")
        } finally {
            try {
                if (wakeLock.isHeld) wakeLock.release()
            } catch (_: Exception) {
            }
        }
    }
}
