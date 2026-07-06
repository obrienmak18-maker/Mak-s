package com.monvpn.app

import android.content.Context
import android.content.pm.ApplicationInfo
import android.os.Build
import java.io.BufferedReader
import java.io.File
import java.io.InputStreamReader

/**
 * Security checker for detecting rooted devices and potential security issues
 */
object SecurityChecker {

    private val ROOT_PATHS = arrayOf(
        "/sbin/su",
        "/system/bin/su",
        "/system/xbin/su",
        "/data/local/xbin/su",
        "/data/local/bin/su",
        "/system/sd/xbin/su",
        "/system/bin/failsafe/su",
        "/data/local/su",
        "/su/bin/su",
        "/su/bin",
        "/magisk/.core/bin/su"
    )

    private val ROOT_PACKAGES = arrayOf(
        "com.koushikdutta.superuser",
        "com.thirdparty.superuser",
        "eu.chainfire.supersu",
        "com.noshufou.android.su",
        "com.topjohnwu.magisk"
    )

    private val DANGEROUS_APPS = arrayOf(
        "com.android.vending.billing.InAppBillingService.COIN",
        "com.android.vending.billing.InAppBillingService.LUCK",
        "com.chelpus.luckypatcherinstaller",
        "com.dimonvideo.luckypatcher",
        "com.forpda.lp",
        "com.noshufou.android.su",
        "com.thirdparty.superuser"
    )

    fun isDeviceCompromised(context: Context): Boolean {
        return isRooted() || hasDangerousApps(context) || isRunningOnEmulator()
    }

    fun isRooted(): Boolean {
        return checkRootPaths() || checkRootPackages() || checkRootCommands() || checkSuBinary()
    }

    private fun checkRootPaths(): Boolean {
        for (path in ROOT_PATHS) {
            if (File(path).exists()) {
                return true
            }
        }
        return false
    }

    private fun checkRootPackages(): Boolean {
        val pm = try {
            Runtime.getRuntime().exec("pm list packages")
        } catch (e: Exception) {
            return false
        }

        try {
            val reader = BufferedReader(InputStreamReader(pm.inputStream))
            var line: String? = reader.readLine()
            while (line != null) {
                for (pkg in ROOT_PACKAGES) {
                    if (line.contains(pkg)) {
                        return true
                    }
                }
                line = reader.readLine()
            }
        } catch (e: Exception) {
            return false
        }
        return false
    }

    private fun checkRootCommands(): Boolean {
        return try {
            Runtime.getRuntime().exec("su").waitFor() == 0
        } catch (e: Exception) {
            false
        }
    }

    private fun checkSuBinary(): Boolean {
        return try {
            val process = Runtime.getRuntime().exec(arrayOf("/system/xbin/which", "su"))
            val reader = BufferedReader(InputStreamReader(process.inputStream))
            reader.readLine() != null
        } catch (e: Exception) {
            false
        }
    }

    fun hasDangerousApps(context: Context): Boolean {
        val pm = context.packageManager
        for (pkg in DANGEROUS_APPS) {
            try {
                pm.getPackageInfo(pkg, 0)
                return true
            } catch (e: Exception) {
                // Package not found, continue
            }
        }
        return false
    }

    fun isRunningOnEmulator(): Boolean {
        return (Build.FINGERPRINT.startsWith("generic")
                || Build.FINGERPRINT.startsWith("unknown")
                || Build.MODEL.contains("google")
                || Build.MODEL.contains("sdk")
                || Build.PRODUCT.contains("sdk")
                || Build.PRODUCT.contains("emulator"))
    }

    fun isDebuggable(context: Context): Boolean {
        return (context.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
    }

    fun checkNetworkSecurity(context: Context): NetworkSecurityStatus {
        val connectivityManager = context.getSystemService(Context.CONNECTIVITY_SERVICE) as android.net.ConnectivityManager
        val activeNetwork = connectivityManager.activeNetworkInfo

        return if (activeNetwork?.isConnected == true) {
            when (activeNetwork.type) {
                android.net.ConnectivityManager.TYPE_WIFI, android.net.ConnectivityManager.TYPE_ETHERNET -> {
                    NetworkSecurityStatus.SECURE
                }
                android.net.ConnectivityManager.TYPE_MOBILE -> {
                    NetworkSecurityStatus.WARNING
                }
                else -> {
                    NetworkSecurityStatus.UNKNOWN
                }
            }
        } else {
            NetworkSecurityStatus.DISCONNECTED
        }
    }
}

enum class NetworkSecurityStatus {
    SECURE,
    WARNING,
    UNKNOWN,
    DISCONNECTED
}
