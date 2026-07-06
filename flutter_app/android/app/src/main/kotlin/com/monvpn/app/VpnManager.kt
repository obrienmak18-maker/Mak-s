package com.monvpn.app

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.VpnService
import android.os.Build
import android.util.Log

class VpnManager(private val context: Context) {
    private var vpnService: MonVpnService? = null
    private var tunnel: Any? = null

    companion object {
        private const val TAG = "VpnManager"
        const val VPN_REQUEST_CODE = 0x0F

        private var instance: VpnManager? = null

        fun getInstance(context: Context): VpnManager {
            return instance ?: VpnManager(context.applicationContext).also {
                instance = it
            }
        }
    }

    fun hasVpnPermission(): Boolean {
        val intent = VpnService.prepare(context)
        return intent == null
    }

    fun requestVpnPermission(): Boolean {
        if (hasVpnPermission()) return true

        val intent = VpnService.prepare(context)
        if (intent != null) {
            val activity = context as? MainActivity
            activity?.startActivityForResult(intent, VPN_REQUEST_CODE)
        }
        return false
    }

    fun connectWireGuard(
        serverAddress: String,
        serverPort: Int,
        privateKey: String,
        publicKey: String,
        dns: String,
        callback: (Boolean) -> Unit
    ) {
        Log.d(TAG, "Connecting to WireGuard: $serverAddress:$serverPort")

        // Start VPN service
        val intent = Intent(context, MonVpnService::class.java).apply {
            action = MonVpnService.ACTION_CONNECT
            putExtra(MonVpnService.EXTRA_SERVER_ADDRESS, serverAddress)
            putExtra(MonVpnService.EXTRA_SERVER_PORT, serverPort)
            putExtra(MonVpnService.EXTRA_PRIVATE_KEY, privateKey)
            putExtra(MonVpnService.EXTRA_PUBLIC_KEY, publicKey)
            putExtra(MonVpnService.EXTRA_DNS, dns)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(intent)
        } else {
            context.startService(intent)
        }

        callback(true)
    }

    fun connectOpenVPN(config: String, username: String, password: String, callback: (Boolean) -> Unit) {
        Log.d(TAG, "Connecting to OpenVPN")

        val intent = Intent(context, MonVpnService::class.java).apply {
            action = MonVpnService.ACTION_CONNECT
            putExtra(MonVpnService.EXTRA_CONFIG, config)
            putExtra(MonVpnService.EXTRA_USERNAME, username)
            putExtra(MonVpnService.EXTRA_PASSWORD, password)
            putExtra(MonVpnService.EXTRA_PROTOCOL, "openvpn")
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(intent)
        } else {
            context.startService(intent)
        }

        callback(true)
    }

    fun disconnect() {
        Log.d(TAG, "Disconnecting VPN")

        val intent = Intent(context, MonVpnService::class.java).apply {
            action = MonVpnService.ACTION_DISCONNECT
        }
        context.startService(intent)
    }

    fun getCurrentState(): Map<String, Any?> {
        return mapOf(
            "status" to (vpnService?.getState()?.name ?: "disconnected"),
            "connectedServer" to vpnService?.getConnectedServer(),
            "connectionDuration" to vpnService?.getConnectionDuration(),
            "bytesIn" to vpnService?.getBytesIn(),
            "bytesOut" to vpnService?.getBytesOut()
        )
    }

    fun isConnected(): Boolean {
        return vpnService?.isConnected() ?: false
    }

    fun enableKillSwitch(enabled: Boolean) {
        val intent = Intent(context, MonVpnService::class.java).apply {
            action = MonVpnService.ACTION_KILL_SWITCH
            putExtra(MonVpnService.EXTRA_KILL_SWITCH_ENABLED, enabled)
        }
        context.startService(intent)
    }
}
