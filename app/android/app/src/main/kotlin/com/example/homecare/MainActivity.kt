package com.example.homecare

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build

class MainActivity : io.flutter.embedding.android.FlutterActivity() {
    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        createNotificationChannel()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "homecare_location",
                "位置共享服务",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "homecare 后台位置共享通知"
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }
}
