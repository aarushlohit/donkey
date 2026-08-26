package com.example.donkey

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Process

object UsageStatsHelper {

    fun hasUsagePermission(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.LOLLIPOP) return true
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                context.packageName
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                context.packageName
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    fun getForegroundAppName(context: Context): String {
        if (!hasUsagePermission(context)) {
            return "Active on phone"
        }

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP_MR1) {
                val usageStatsManager = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
                val endTime = System.currentTimeMillis()
                val startTime = endTime - (1000 * 60 * 5) // Last 5 minutes

                val usageEvents = usageStatsManager.queryEvents(startTime, endTime)
                val event = UsageEvents.Event()
                var lastForegroundPackage: String? = null

                while (usageEvents.hasNextEvent()) {
                    usageEvents.getNextEvent(event)
                    if (event.eventType == UsageEvents.Event.ACTIVITY_RESUMED ||
                        event.eventType == UsageEvents.Event.MOVE_TO_FOREGROUND) {
                        if (event.packageName != context.packageName) {
                            lastForegroundPackage = event.packageName
                        }
                    }
                }

                if (lastForegroundPackage != null) {
                    return resolveAppTitle(context, lastForegroundPackage)
                }
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }

        return "Active on phone"
    }

    private fun resolveAppTitle(context: Context, packageName: String): String {
        // Handle common prominent apps with clean human readable names
        when {
            packageName.contains("youtube") -> return "YouTube"
            packageName.contains("instagram") -> return "Instagram"
            packageName.contains("whatsapp") -> return "WhatsApp"
            packageName.contains("chrome") -> return "Chrome"
            packageName.contains("netflix") -> return "Netflix"
            packageName.contains("spotify") -> return "Spotify"
            packageName.contains("twitter") || packageName.contains("x.android") -> return "X (Twitter)"
            packageName.contains("snapchat") -> return "Snapchat"
            packageName.contains("tiktok") -> return "TikTok"
            packageName.contains("reddit") -> return "Reddit"
            packageName.contains("telegram") -> return "Telegram"
            packageName.contains("discord") -> return "Discord"
            packageName.contains("game") || packageName.contains("pubg") || packageName.contains("freefire") -> return "Playing a Game"
        }

        // Try getting app name from PackageManager
        return try {
            val pm = context.packageManager
            val appInfo = pm.getApplicationInfo(packageName, 0)
            pm.getApplicationLabel(appInfo).toString()
        } catch (e: Exception) {
            "Active on phone"
        }
    }
}
