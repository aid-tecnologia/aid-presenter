package com.aidtecnologia.aid_presenter

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.os.IBinder

/**
 * Foreground service da prova de conceito: mantém o processo do HOST vivo
 * enquanto o servidor WebSocket local está ativo.
 */
class LocalServerService : Service() {

    override fun onCreate() {
        super.onCreate()
        createChannel()
        startForeground(NOTIFICATION_ID, buildNotification())
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int = START_STICKY

    override fun onBind(intent: Intent?): IBinder? = null

    private fun createChannel() {
        val manager = getSystemService(NotificationManager::class.java)
        val channel = NotificationChannel(
            CHANNEL_ID,
            "Servidor local",
            NotificationManager.IMPORTANCE_LOW,
        )
        channel.description = "Mantém a sessão HOST ativa durante a apresentação"
        manager.createNotificationChannel(channel)
    }

    private fun buildNotification(): Notification =
        Notification.Builder(this, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle("AID Presenter")
            .setContentText("Servidor local ativo")
            .setOngoing(true)
            .build()

    companion object {
        private const val CHANNEL_ID = "aid_presenter_local_server"
        private const val NOTIFICATION_ID = 1001
    }
}
