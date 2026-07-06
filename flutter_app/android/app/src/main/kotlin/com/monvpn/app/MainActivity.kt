package com.monvpn.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.monvpn.app/vpn"
    private lateinit var vpnManager: VpnManager

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        vpnManager = VpnManager(this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "connectWireGuard" -> {
                    val serverAddress = call.argument<String>("serverAddress")!!
                    val serverPort = call.argument<Int>("serverPort")!!
                    val privateKey = call.argument<String>("privateKey")!!
                    val publicKey = call.argument<String>("publicKey")!!
                    val dns = call.argument<String>("dns")!!

                    vpnManager.connectWireGuard(
                        serverAddress = serverAddress,
                        serverPort = serverPort,
                        privateKey = privateKey,
                        publicKey = publicKey,
                        dns = dns
                    ) { success ->
                        result.success(success)
                    }
                }
                "connectOpenVPN" -> {
                    val config = call.argument<String>("config")!!
                    val username = call.argument<String>("username")!!
                    val password = call.argument<String>("password")!!

                    vpnManager.connectOpenVPN(config, username, password) { success ->
                        result.success(success)
                    }
                }
                "disconnect" -> {
                    vpnManager.disconnect()
                    result.success(true)
                }
                "getCurrentState" -> {
                    val state = vpnManager.getCurrentState()
                    result.success(state)
                }
                "isConnected" -> {
                    result.success(vpnManager.isConnected())
                }
                "hasVpnPermission" -> {
                    result.success(vpnManager.hasVpnPermission())
                }
                "requestVpnPermission" -> {
                    vpnManager.requestVpnPermission()
                    result.success(true)
                }
                "enableKillSwitch" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: true
                    vpnManager.enableKillSwitch(enabled)
                    result.success(true)
                }
                "isDeviceCompromised" -> {
                    result.success(SecurityChecker.isDeviceCompromised(this))
                }
                else -> result.notImplemented()
            }
        }
    }
}
