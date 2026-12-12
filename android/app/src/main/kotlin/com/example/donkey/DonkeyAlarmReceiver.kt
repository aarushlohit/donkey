package com.example.donkey

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.core.content.ContextCompat

class DonkeyAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        if (action != "com.example.donkey.ALARM_TRIGGER") {
            return
        }
        val taskId = intent.getStringExtra("taskId") ?: "alarm_task"
        val title = intent.getStringExtra("title") ?: "DONKEY Reminder"
        val message = intent.getStringExtra("message") ?: "Time to complete your task! 🐴💙"

        // 1. Acquire temporary wake lock to ensure CPU is awake
        val powerManager = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        val wakeLock = powerManager.newWakeLock(
            PowerManager.PARTIAL_WAKE_LOCK or
            PowerManager.ACQUIRE_CAUSES_WAKEUP or
            PowerManager.ON_AFTER_RELEASE,
            "donkey:alarm_wakelock"
        )
        wakeLock.acquire(15000)

        // 2. Start Foreground Alarm Service (Sound & Vibration)
        val serviceIntent = Intent(context, AlarmForegroundService::class.java).apply {
            putExtra("taskId", taskId)
            putExtra("title", title)
            putExtra("message", message)
        }
        ContextCompat.startForegroundService(context, serviceIntent)

        // 3. Directly Launch/Overlap MainActivity on top of open apps (YouTube, etc.) or LockScreen
        try {
            val activityIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP or
                        Intent.FLAG_ACTIVITY_REORDER_TO_FRONT
                putExtra("taskId", taskId)
                putExtra("title", title)
                putExtra("message", message)
                putExtra("isAlarm", true)
            }
            context.startActivity(activityIntent)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
}
