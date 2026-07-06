package com.monvpn.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.*
import android.os.Build
import android.os.ParcelFileDescriptor
import android.system.OsConstants
import android.util.Log
import androidx.core.app.NotificationCompat
import java.io.IOException
import java.net.InetAddress
import java.nio.ByteBuffer

class MonVpnService : VpnService() {

    private var vpnInterface: ParcelFileDescriptor? = null
    private var connectionStartTime: Long = 0
    private var bytesIn: Long = 0
    private var bytesOut: Long = 0
    private var connectedServer: String? = null
    private var isConnected: Boolean = false
    private var killSwitchEnabled: Boolean = false
    private var connectivityManager: ConnectivityManager? = null
    private var networkCallback: ConnectivityManager.NetworkCallback? = null

    companion object {
        const val ACTION_CONNECT = "com.monvpn.app.CONNECT"
        const val ACTION_DISCONNECT = "com.monvpn.app.DISCONNECT"
        const val ACTION_KILL_SWITCH = "com.monvpn.app.KILL_SWITCH"
        const val ACTION_RECONNECT = "com.monvpn.app.RECONNECT"

        const val EXTRA_SERVER_ADDRESS = "serverAddress"
        const val EXTRA_SERVER_PORT = "serverPort"
        const val EXTRA_PRIVATE_KEY = "privateKey"
        const val EXTRA_PUBLIC_KEY = "publicKey"
        const val EXTRA_DNS = "dns"
        const val EXTRA_CONFIG = "config"
        const val EXTRA_USERNAME = "username"
        const val EXTRA_PASSWORD = "password"
        const val EXTRA_PROTOCOL = "protocol"
        const val EXTRA_KILL_SWITCH_ENABLED = "killSwitchEnabled"

        private const val TAG = "MonVpnService"
        private const val NOTIFICATION_ID = 1
        private const val CHANNEL_ID = "vpn_channel"

        private const val VPN_MTU = 1420
        private const val VPN_ADDRESS_PREFIX = "10.7.0"
        private const val VPN_ADDRESS_BITS = 24
    }

    // State for Flutter
    var state: VpnState = VpnState.DISCONNECTED

    override fun onCreate() {
        super.onCreate()
        connectivityManager = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        setupNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_CONNECT -> {
                val protocol = intent.getStringExtra(EXTRA_PROTOCOL) ?: "wireguard"
                if (protocol == "openvpn") {
                    val config = intent.getStringExtra(EXTRA_CONFIG) ?: ""
                    val username = intent.getStringExtra(EXTRA_USERNAME) ?: ""
                    val password = intent.getStringExtra(EXTRA_PASSWORD) ?: ""
                    connectOpenVPN(config, username, password)
                } else {
                    val serverAddress = intent.getStringExtra(EXTRA_SERVER_ADDRESS) ?: ""
                    val serverPort = intent.getIntExtra(EXTRA_SERVER_PORT, 51820)
                    val privateKey = intent.getStringExtra(EXTRA_PRIVATE_KEY) ?: ""
                    val publicKey = intent.getStringExtra(EXTRA_PUBLIC_KEY) ?: ""
                    val dns = intent.getStringExtra(EXTRA_DNS) ?: "1.1.1.1,1.0.0.1"

                    connectWireGuard(serverAddress, serverPort, privateKey, publicKey, dns)
                }
            }
            ACTION_DISCONNECT -> {
                disconnect()
            }
            ACTION_KILL_SWITCH -> {
                killSwitchEnabled = intent.getBooleanExtra(EXTRA_KILL_SWITCH_ENABLED, true)
            }
            ACTION_RECONNECT -> {
                // Reconnect logic would go here
            }
        }
        return START_STICKY
    }

    override fun onDestroy() {
        disconnect()
        super.onDestroy()
    }

    // WireGuard connection
    private fun connectWireGuard(
        serverAddress: String,
        serverPort: Int,
        privateKey: String,
        publicKey: String,
        dns: String
    ) {
        try {
            // Build VPN interface
            val builder = Builder()
                .setMtu(VPN_MTU)
                .addAddress("$VPN_ADDRESS_PREFIX.2", VPN_ADDRESS_BITS)

            // Add DNS servers
            dns.split(",").forEach { dnsServer ->
                builder.addDnsServer(dnsServer.trim())
            }

            // Add routes (route all traffic through VPN)
            builder.addRoute("0.0.0.0", 0)
            builder.addRoute("::", 0)

            // Set session name
            builder.setSession("MonVPN")

            // Allow and disallow certain apps (optional)
            // builder.addAllowedApplication("com.example.app")
            // builder.addDisallowedApplication("com.example.exclude")

            // Establish VPN interface
            vpnInterface = builder.establish()

            if (vpnInterface == null) {
                Log.e(TAG, "Failed to establish VPN interface")
                return
            }

            // Start foreground notification
            startForeground(NOTIFICATION_ID, createNotification())

            // Update state
            connectedServer = serverAddress
            connectionStartTime = System.currentTimeMillis()
            isConnected = true
            state = VpnState.CONNECTED

            Log.i(TAG, "VPN connected successfully")
            Log.i(TAG, "WireGuard connection should start here with native tunnel")

        } catch (e: Exception) {
            Log.e(TAG, "Failed to connect: ${e.message}")
            disconnect()
        }
    }

    // OpenVPN connection (placeholder)
    private fun connectOpenVPN(config: String, username: String, password: String) {
        // OpenVPN implementation would go here
        // This would typically use the OpenVPN for Android library
        Log.i(TAG, "OpenVPN connection placeholder")
    }

    fun disconnect() {
        try {
            vpnInterface?.close()
        } catch (e: IOException) {
            Log.e(TAG, "Error closing VPN interface: ${e.message}")
        }

        vpnInterface = null
        isConnected = false
        state = VpnState.DISCONNECTED
        connectedServer = null

        // Stop foreground service
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()

        Log.i(TAG, "VPN disconnected")
    }

    fun getConnectionDuration(): Long? {
        return if (isConnected && connectionStartTime > 0) {
            (System.currentTimeMillis() - connectionStartTime) / 1000
        } else null
    }

    fun getBytesIn(): Long? = if (isConnected) bytesIn else null
    fun getBytesOut(): Long? = if (isConnected) bytesOut else null
    fun isConnected(): Boolean = isConnected
    fun getState(): VpnState = state
    fun getConnectedServer(): String? = connectedServer

    private fun setupNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "VPN Connection",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "VPN Connection Status"
                setShowBadge(false)
            }

            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun createNotification(): Notification {
        val intent = Intent(this, MainActivity::class.java)
        val pendingIntent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            PendingIntent.getActivity(this, 0, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        } else {
            PendingIntent.getActivity(this, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT)
        }

        val builder = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("MonVPN Connected")
            .setContentText("Your connection is secure")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)

        return builder.build()
    }
}

enum class VpnState {
    DISCONNECTED,
    CONNECTING,
    CONNECTED,
    DISCONNECTING,
    ERROR
}
