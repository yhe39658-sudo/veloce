package com.yhe39658.veloce

import android.content.ComponentName
import android.content.Intent
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Bundle
import android.os.Looper
import android.app.DownloadManager
import android.database.Cursor
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.Environment
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale
import java.io.File
import java.security.MessageDigest
import org.json.JSONArray

class MainActivity : FlutterActivity() {

    private var updateVerifiedDownloadId: Long = -1L
    private var hybridLocationListener: LocationListener? = null

    companion object {
        const val CHANNEL = "com.yhe39658.veloce/timer_service"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        TimerService.methodChannel = channel

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "startService" -> {
                    val intent = Intent(this, TimerService::class.java).apply {
                        action = TimerService.ACTION_START
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(intent)
                    } else {
                        startService(intent)
                    }
                    result.success(null)
                }
                "stopService" -> {
                    val intent = Intent(this, TimerService::class.java).apply {
                        action = TimerService.ACTION_STOP
                    }
                    startService(intent)
                    result.success(null)
                }
                "updateNotification" -> {
                    val time = call.argument<String>("time") ?: ""
                    val intent = Intent(this, TimerService::class.java).apply {
                        action = TimerService.ACTION_UPDATE
                        putExtra("time", time)
                    }
                    startService(intent)
                    result.success(null)
                }
                "startCountdown" -> {
                    val duration = call.argument<Int>("duration") ?: 60
                    val mode = call.argument<String>("mode") ?: "simple"
                    val intent = Intent(this, TimerService::class.java).apply {
                        action = TimerService.ACTION_START
                        putExtra(TimerService.EXTRA_DURATION, duration)
                        putExtra(TimerService.EXTRA_MODE, mode)
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(intent)
                    } else {
                        startService(intent)
                    }
                    result.success(null)
                }
                "stopCountdown" -> {
                    val intent = Intent(this, TimerService::class.java).apply {
                        action = TimerService.ACTION_STOP
                    }
                    startService(intent)
                    result.success(null)
                }
                "getRemainingTime" -> {
                    val state = TimerService.instance?.getTimerState()
                        ?: mapOf("remaining" to 0, "completed" to false, "mode" to "none")
                    result.success(state)
                }
                "isIgnoringBatteryOptimizations" -> {
                    val pm = getSystemService(POWER_SERVICE) as PowerManager
                    val isIgnoring = pm.isIgnoringBatteryOptimizations(packageName)
                    result.success(isIgnoring)
                }
                "requestIgnoreBatteryOptimizations" -> {
                    try {
                        val intent = Intent(
                            Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                            Uri.parse("package:$packageName")
                        )
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        // Fallback: open app battery settings page
                        try {
                            val intent = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                            startActivity(intent)
                            result.success(true)
                        } catch (e2: Exception) {
                            result.success(false)
                        }
                    }
                }
                "getOemManufacturer" -> {
                    val brand = Build.BRAND.lowercase(Locale.ROOT)
                    val oem = when {
                        brand.contains("huawei") || brand.contains("honor") -> "huawei"
                        brand.contains("xiaomi") || brand.contains("redmi") || brand.contains("poco") -> "xiaomi"
                        brand.contains("oppo") || brand.contains("realme") -> "oppo"
                        brand.contains("vivo") || brand.contains("iqoo") -> "vivo"
                        brand.contains("meizu") -> "meizu"
                        brand.contains("samsung") -> "samsung"
                        brand.contains("oneplus") -> "oneplus"
                        else -> null
                    }
                    result.success(oem)
                }
                "isOemAutoStartAvailable" -> {
                    val isAvailable = try {
                        getOemAutoStartIntents().any { intent ->
                            packageManager.resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY) != null
                        }
                    } catch (e: Exception) {
                        android.util.Log.d("MainActivity", "isOemAutoStartAvailable failed: ${e.message}")
                        false
                    }
                    result.success(isAvailable)
                }
                "requestOemAutoStart" -> {
                    val opened = try {
                        val intents = getOemAutoStartIntents()
                        var success = false
                        for (intent in intents) {
                            if (packageManager.resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY) != null) {
                                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                startActivity(intent)
                                success = true
                                break
                            }
                        }
                        if (!success) {
                            // Fallback: open app details settings page
                            val fallbackIntent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                data = Uri.parse("package:$packageName")
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(fallbackIntent)
                            success = true
                        }
                        success
                    } catch (e: Exception) {
                        android.util.Log.d("MainActivity", "requestOemAutoStart failed: ${e.message}")
                        false
                    }
                    result.success(opened)
                }
                "openUrl" -> {
                    val url = call.argument<String>("url")
                    val opened = try {
                        val allowed = url != null && (
                            url.startsWith("https://github.com/") ||
                            url.startsWith("mailto:")
                        )
                        if (!allowed) {
                            false
                        } else {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            true
                        }
                    } catch (e: Exception) {
                        android.util.Log.d("MainActivity", "openUrl failed: ${e.message}")
                        false
                    }
                    result.success(opened)
                }
                "startRestEndAlarm" -> {
                    try {
                        RestEndAlarmAudio.start(this)
                        result.success(true)
                    } catch (e: Exception) {
                        android.util.Log.d("MainActivity", "startRestEndAlarm failed: ${e.message}")
                        result.success(false)
                    }
                }
                "stopRestEndAlarm" -> {
                    stopRestEndAlarm()
                    result.success(true)
                }
                "scheduleRestEndAlarm" -> {
                    val seconds = call.argument<Int>("seconds") ?: 0
                    result.success(RestAlarmScheduler.schedule(this, seconds))
                }
                "cancelRestEndAlarmSchedule" -> {
                    RestAlarmScheduler.cancel(this)
                    result.success(true)
                }
                "startUpdateDownload" -> {
                    val urls = call.argument<List<String>>("urls") ?: emptyList()
                    val fileName = call.argument<String>("fileName") ?: "Veloce-update.apk"
                    val version = call.argument<String>("version") ?: ""
                    val sha256 = call.argument<String>("sha256")
                    result.success(startUpdateDownload(urls, fileName, version, sha256))
                }
                "getUpdateDownloadStatus" -> {
                    result.success(getUpdateDownloadStatus())
                }
                "cancelUpdateDownload" -> {
                    cancelUpdateDownload()
                    result.success(true)
                }
                "installUpdateApk" -> {
                    val filePath = call.argument<String>("filePath")
                    result.success(installUpdateApk(filePath))
                }
                "getLastKnownLocation" -> {
                    result.success(getBestLastKnownLocation())
                }
                "startHybridLocationUpdates" -> {
                    startHybridLocationUpdates()
                    result.success(true)
                }
                "stopHybridLocationUpdates" -> {
                    stopHybridLocationUpdates()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun stopRestEndAlarm() {
        RestAlarmScheduler.stopAndClear(this)
    }

    override fun onDestroy() {
        // Activity 销毁不等于休息结束：只停当前前台音频，不能取消系统已注册的闹钟。
        RestEndAlarmAudio.stop()
        super.onDestroy()
    }

    // ---------- App 内更新：DownloadManager 后台下载 + 系统安装 ----------

    private fun updatePrefs() =
        getSharedPreferences("veloce_update_download", MODE_PRIVATE)

    private fun clearUpdateDownloadState() {
        updatePrefs().edit().clear().apply()
        updateVerifiedDownloadId = -1L
    }

    private fun deleteUpdateFile(fileName: String?) {
        if (fileName.isNullOrBlank()) return
        try {
            val dir = getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS)
            val file = File(dir, fileName)
            if (file.exists()) file.delete()
        } catch (_: Exception) {
        }
    }

    private fun enqueueUpdateDownload(
        url: String,
        fileName: String,
        version: String,
    ): Long {
        val manager = getSystemService(DownloadManager::class.java)
        val request = DownloadManager.Request(Uri.parse(url)).apply {
            setTitle("Veloce v$version")
            setDescription("Downloading app update")
            setMimeType("application/vnd.android.package-archive")
            setAllowedOverMetered(true)
            setAllowedOverRoaming(false)
            setNotificationVisibility(DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED)
            setDestinationInExternalFilesDir(
                this@MainActivity,
                Environment.DIRECTORY_DOWNLOADS,
                fileName
            )
        }
        val id = manager.enqueue(request)
        updatePrefs().edit()
            .putLong("id", id)
            .putString("urls", JSONArray(updatePrefs().getString("urls", "[]")).toString())
            .apply()
        return id
    }

    private fun startUpdateDownload(
        urls: List<String>,
        fileName: String,
        version: String,
        sha256: String?,
    ): Map<String, Any?> {
        val safeUrls = urls.filter { it.startsWith("https://") }
        if (safeUrls.isEmpty()) {
            return mapOf("status" to "failed", "error" to "no download url")
        }
        val safeName = fileName.replace(Regex("[/\\\\]"), "_")
        val currentId = updatePrefs().getLong("id", -1L)
        if (currentId != -1L) {
            val current = getUpdateDownloadStatus()
            if (current["status"] == "downloading" || current["status"] == "success") {
                return current
            }
            try {
                getSystemService(DownloadManager::class.java).remove(currentId)
            } catch (_: Exception) {
            }
            deleteUpdateFile(updatePrefs().getString("fileName", safeName))
        }
        updatePrefs().edit()
            .clear()
            .putString("urls", JSONArray(safeUrls).toString())
            .putInt("urlIndex", 0)
            .putString("fileName", safeName)
            .putString("version", version)
            .putString("sha256", sha256 ?: "")
            .apply()
        val id = enqueueUpdateDownload(safeUrls[0], safeName, version)
        updatePrefs().edit().putLong("id", id).apply()
        updateVerifiedDownloadId = -1L
        return getUpdateDownloadStatus()
    }

    private fun getUpdateDownloadStatus(): Map<String, Any?> {
        val prefs = updatePrefs()
        val id = prefs.getLong("id", -1L)
        if (id == -1L) return mapOf("status" to "idle")
        val version = prefs.getString("version", "")
        val fileName = prefs.getString("fileName", null)
        val manager = getSystemService(DownloadManager::class.java)
        var cursor: Cursor? = null
        try {
            cursor = manager.query(DownloadManager.Query().setFilterById(id))
            if (cursor == null || !cursor.moveToFirst()) {
                return mapOf("status" to "failed", "error" to "download missing", "version" to version)
            }
            val status = cursor.getInt(cursor.getColumnIndexOrThrow(DownloadManager.COLUMN_STATUS))
            val downloaded = cursor.getLong(cursor.getColumnIndexOrThrow(DownloadManager.COLUMN_BYTES_DOWNLOADED_SO_FAR))
            var total = cursor.getLong(cursor.getColumnIndexOrThrow(DownloadManager.COLUMN_TOTAL_SIZE_BYTES))
            if (total <= 0) total = -1L
            val progress = if (total > 0) ((downloaded * 100L) / total).toInt().coerceIn(0, 100) else -1
            if (status == DownloadManager.STATUS_SUCCESSFUL) {
                val uri = cursor.getString(cursor.getColumnIndexOrThrow(DownloadManager.COLUMN_LOCAL_URI))
                val path = Uri.parse(uri).path
                val expected = prefs.getString("sha256", "") ?: ""
                if (updateVerifiedDownloadId != id) {
                    if (expected.isNotEmpty() && path != null) {
                        val actual = fileSha256(File(path))
                        if (actual == null || !actual.equals(expected, ignoreCase = true)) {
                            deleteUpdateFile(fileName)
                            manager.remove(id)
                            clearUpdateDownloadState()
                            return mapOf("status" to "failed", "error" to "checksum mismatch", "version" to version)
                        }
                    }
                    updateVerifiedDownloadId = id
                }
                return mapOf(
                    "status" to "success",
                    "progress" to 100,
                    "downloadedBytes" to downloaded,
                    "totalBytes" to if (total > 0) total else downloaded,
                    "filePath" to path,
                    "version" to version,
                )
            }
            if (status == DownloadManager.STATUS_FAILED) {
                val urls = parseUrls(prefs.getString("urls", "[]"))
                val nextIndex = prefs.getInt("urlIndex", 0) + 1
                if (nextIndex < urls.size) {
                    deleteUpdateFile(fileName)
                    try {
                        manager.remove(id)
                    } catch (_: Exception) {
                    }
                    prefs.edit().putInt("urlIndex", nextIndex).apply()
                    val nextId = enqueueUpdateDownload(urls[nextIndex], fileName ?: "Veloce-update.apk", version ?: "")
                    prefs.edit().putLong("id", nextId).apply()
                    updateVerifiedDownloadId = -1L
                    return mapOf(
                        "status" to "downloading",
                        "progress" to 0,
                        "downloadedBytes" to 0,
                        "totalBytes" to -1,
                        "version" to version,
                        "mirror" to nextIndex,
                    )
                }
                val reason = cursor.getInt(cursor.getColumnIndexOrThrow(DownloadManager.COLUMN_REASON))
                return mapOf(
                    "status" to "failed",
                    "error" to "download failed ($reason)",
                    "version" to version,
                )
            }
            return mapOf(
                "status" to if (status == DownloadManager.STATUS_PAUSED || status == DownloadManager.STATUS_RUNNING || status == DownloadManager.STATUS_PENDING) "downloading" else "idle",
                "progress" to progress,
                "downloadedBytes" to downloaded,
                "totalBytes" to if (total > 0) total else -1,
                "version" to version,
            )
        } catch (e: Exception) {
            return mapOf("status" to "failed", "error" to "${e.message}", "version" to version)
        } finally {
            cursor?.close()
        }
    }

    private fun parseUrls(raw: String?): List<String> {
        if (raw.isNullOrBlank()) return emptyList()
        return try {
            val arr = JSONArray(raw)
            (0 until arr.length()).map { arr.getString(it) }.filter { it.startsWith("https://") }
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun cancelUpdateDownload() {
        val id = updatePrefs().getLong("id", -1L)
        if (id != -1L) {
            try {
                getSystemService(DownloadManager::class.java).remove(id)
            } catch (_: Exception) {
            }
        }
        deleteUpdateFile(updatePrefs().getString("fileName", null))
        clearUpdateDownloadState()
    }

    private fun installUpdateApk(filePath: String?): String {
        if (filePath.isNullOrBlank()) return "failed"
        val file = File(filePath)
        if (!file.exists() || file.length() <= 0L) return "failed"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            !packageManager.canRequestPackageInstalls()
        ) {
            try {
                val intent = Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:$packageName")
                ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(intent)
            } catch (_: Exception) {
            }
            return "permission_required"
        }
        return try {
            val uri = FileProvider.getUriForFile(this, "${packageName}.fileprovider", file)
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            startActivity(intent)
            "started"
        } catch (_: Exception) {
            "failed"
        }
    }

    private fun fileSha256(file: File): String? {
        if (!file.exists()) return null
        return try {
            val digest = MessageDigest.getInstance("SHA-256")
            file.inputStream().use { input ->
                val buffer = ByteArray(64 * 1024)
                while (true) {
                    val read = input.read(buffer)
                    if (read <= 0) break
                    digest.update(buffer, 0, read)
                }
            }
            digest.digest().joinToString("") { "%02x".format(it) }
        } catch (_: Exception) {
            null
        }
    }

    // ---------- 无 GMS 设备的系统融合定位兜底：Wi-Fi/基站 + GPS + 最后已知位置 ----------

    private fun locationToMap(location: Location): Map<String, Any?> = mapOf(
        "latitude" to location.latitude,
        "longitude" to location.longitude,
        "accuracy" to if (location.hasAccuracy()) location.accuracy.toDouble() else null,
        "timestamp" to location.time,
        "speed" to if (location.hasSpeed()) location.speed.toDouble() else null,
        "heading" to if (location.hasBearing()) location.bearing.toDouble() else null,
    )

    private fun getBestLastKnownLocation(): Map<String, Any?>? {
        return try {
            val manager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
            var best: Location? = null
            for (provider in manager.allProviders) {
                try {
                    val loc = manager.getLastKnownLocation(provider) ?: continue
                    if (loc.latitude == 0.0 && loc.longitude == 0.0) continue
                    val bestLoc = best
                    val locAcc = if (loc.hasAccuracy()) loc.accuracy else 9999f
                    val bestAcc = if (bestLoc == null || !bestLoc.hasAccuracy()) 9999f else bestLoc.accuracy
                    // 10 分钟内的点优先；同等新鲜度下取精度更好的。
                    val freshBoostLoc = if (System.currentTimeMillis() - loc.time < 600_000L) 0 else 5000
                    val freshBoostBest = if (bestLoc != null && System.currentTimeMillis() - bestLoc.time < 600_000L) 0 else 5000
                    if (best == null || (locAcc + freshBoostLoc) < (bestAcc + freshBoostBest)) {
                        best = loc
                    }
                } catch (_: SecurityException) {
                } catch (_: Exception) {
                }
            }
            best?.let { locationToMap(it) }
        } catch (_: Exception) {
            null
        }
    }

    private fun startHybridLocationUpdates() {
        if (hybridLocationListener != null) return
        try {
            val manager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
            val listener = object : LocationListener {
                override fun onLocationChanged(location: Location) {
                    TimerService.methodChannel?.invokeMethod(
                        "onHybridLocation",
                        locationToMap(location)
                    )
                }

                override fun onProviderEnabled(provider: String) {}
                override fun onProviderDisabled(provider: String) {}

                @Deprecated("Deprecated in Java")
                override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
            }
            for (provider in listOf(
                LocationManager.GPS_PROVIDER,
                LocationManager.NETWORK_PROVIDER
            )) {
                try {
                    if (manager.isProviderEnabled(provider)) {
                        manager.requestLocationUpdates(
                            provider,
                            1000L,
                            0f,
                            listener,
                            Looper.getMainLooper()
                        )
                    }
                } catch (_: Exception) {
                }
            }
            hybridLocationListener = listener
            // 立即发一次网络/GPS 最后已知位置，室内也能先出大致位置。
            getBestLastKnownLocation()?.let {
                TimerService.methodChannel?.invokeMethod("onHybridLocation", it)
            }
        } catch (_: Exception) {
        }
    }

    private fun stopHybridLocationUpdates() {
        val listener = hybridLocationListener ?: return
        hybridLocationListener = null
        try {
            val manager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
            manager.removeUpdates(listener)
        } catch (_: Exception) {
        }
    }

    private fun getOemAutoStartIntents(): List<Intent> {
        val brand = Build.BRAND.lowercase(Locale.ROOT)
        val intents = mutableListOf<Intent>()

        // Each OEM's intent list is ordered: power-saving / battery pages FIRST
        // (those actually keep the timer alive in background), auto-start LAST
        // (fallback). requestOemAutoStart() opens the first resolvable one.
        //
        // VERIFICATION STATUS legend (in the per-OEM comments below):
        //   [VERIFIED]   confirmed working on a real device
        //   [OFFICIAL]   path confirmed by OEM official docs, Activity name from community
        //   [UNVERIFIED] Activity name from community reverse-engineering, not tested
        //   [RESTRICTED] known to reject third-party startActivity on new OS versions
        when {
            brand.contains("huawei") || brand.contains("honor") -> {
                // HarmonyOS / EMUI. "App launch management" is the ONE page that
                // holds auto-start + "allow background activity" toggles together.
                // Official doc: consumer.huawei.com/cn/support/content/zh-cn00428704
                // [OFFICIAL] app launch management (the critical page)
                intents.add(Intent().setComponent(ComponentName("com.huawei.systemmanager",
                    "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity")))
                // [UNVERIFIED] older EMUI "protected apps"
                intents.add(Intent().setComponent(ComponentName("com.huawei.systemmanager",
                    "com.huawei.systemmanager.optimize.process.ProtectActivity")))
                // [UNVERIFIED] power optimization
                intents.add(Intent().setComponent(ComponentName("com.huawei.systemmanager",
                    "com.huawei.systemmanager.power.ui.HwPowerManagerActivity")))
            }
            brand.contains("xiaomi") || brand.contains("redmi") || brand.contains("poco") -> {
                // MIUI / HyperOS. The "power strategy = unrestricted" setting is
                // what keeps apps alive; auto-start alone is NOT enough.
                // Official doc: dev.mi.com Powerkeeper (confirms the strategy, not the Activity name)
                // [UNVERIFIED] power-saver / hidden-mode container (the critical one)
                intents.add(Intent().setComponent(ComponentName("com.miui.powerkeeper",
                    "com.miui.powerkeeper.ui.HiddenAppsContainerManagementActivity")))
                // [UNVERIFIED] per-app power config entry
                intents.add(Intent().setComponent(ComponentName("com.miui.powerkeeper",
                    "com.miui.powerkeeper.ui.PowercfgEnterActivity")))
                // [UNVERIFIED] auto-start management (fallback only).
                // NOTE: on Android 13+ startActivity may throw SecurityException
                // even when resolveActivity succeeds; the outer try-catch handles it.
                intents.add(Intent().setComponent(ComponentName("com.miui.securitycenter",
                    "com.miui.permcenter.autostart.AutoStartManagementActivity")))
            }
            brand.contains("oppo") || brand.contains("realme") -> {
                // ColorOS. Safe-center package name varies across versions:
                //   com.coloros.safecenter (newer) / com.color.safecenter / com.oppo.safe
                // [UNVERIFIED] safe-center startup list (newer ColorOS)
                intents.add(Intent().setComponent(ComponentName("com.coloros.safecenter",
                    "com.coloros.safecenter.permission.startup.StartupAppListActivity")))
                intents.add(Intent().setComponent(ComponentName("com.coloros.safecenter",
                    "com.coloros.safecenter.startupapp.StartupAppListActivity")))
                // [UNVERIFIED] power-usage model
                intents.add(Intent().setComponent(ComponentName("com.coloros.safecenter",
                    "com.coloros.safecenter.powerusage.PowerUsageModelActivity")))
                // [UNVERIFIED] older ColorOS safe-center
                intents.add(Intent().setComponent(ComponentName("com.oppo.safe",
                    "com.oppo.safe.permission.startup.StartupAppListActivity")))
                // [RESTRICTED] newer ColorOS rejects direct startActivity for these
                // components even when declared; resolveActivity may still pass.
                // If all above fail, requestOemAutoStart falls back to app-details page.
            }
            brand.contains("vivo") || brand.contains("iqoo") -> {
                // OriginOS / Funtouch OS. "Background high power usage" allow-list
                // is the critical setting for background survival.
                // [VERIFIED on OriginOS 6, iQOO 12, Android 16] background high-power
                // usage page — opens without privileged permission.
                intents.add(Intent().setComponent(ComponentName("com.iqoo.powersaving",
                    "com.iqoo.powersaving.BackgroundHighUsageActivity")))
                // [UNVERIFIED] older Funtouch OS high-power allow-list
                intents.add(Intent().setComponent(ComponentName("com.iqoo.secure",
                    "com.iqoo.secure.ui.phoneoptimize.AddWhiteListActivity")))
                // [VERIFIED on OriginOS 6] auto-start management (opens, but is the
                // wrong page — fallback only, NOT what users should configure).
                intents.add(Intent().setComponent(ComponentName("com.vivo.permissionmanager",
                    "com.vivo.permissionmanager.activity.BgStartUpManagerActivity")))
                intents.add(Intent().setComponent(ComponentName("com.iqoo.secure",
                    "com.iqoo.secure.ui.phoneoptimize.BgStartUpManager")))
            }
            brand.contains("meizu") -> {
                // Flyme. "Smart background" is the keep-alive entry.
                // [UNVERIFIED] smart background
                intents.add(Intent().setComponent(ComponentName("com.meizu.safe",
                    "com.meizu.safe.permission.SmartBGActivity")))
                // [UNVERIFIED] app security
                intents.add(Intent().setComponent(ComponentName("com.meizu.safe",
                    "com.meizu.safe.security.AppSecActivity")))
            }
            brand.contains("samsung") -> {
                // One UI. Device-care battery page; package/activity names vary
                // a lot across One UI versions.
                // [UNVERIFIED] device-care battery
                intents.add(Intent().setComponent(ComponentName("com.samsung.android.lool",
                    "com.samsung.android.sm.ui.battery.BatteryActivity")))
                // [UNVERIFIED] checkable app list
                intents.add(Intent().setComponent(ComponentName("com.samsung.android.lool",
                    "com.samsung.android.sm.battery.ui.usage.CheckableAppListActivity")))
            }
            brand.contains("oneplus") -> {
                // OxygenOS. Chain-launch merges auto-start + battery.
                // [UNVERIFIED] chain launch list
                intents.add(Intent().setComponent(ComponentName("com.oneplus.security",
                    "com.oneplus.security.chainlaunch.view.ChainLaunchAppListActivity")))
                // [UNVERIFIED] alternate chain launch activity
                intents.add(Intent().setComponent(ComponentName("com.oneplus.security",
                    "com.oneplus.security.chainlaunch.view.ChainLaunchAppListActivity2")))
            }
        }
        return intents
    }
}
