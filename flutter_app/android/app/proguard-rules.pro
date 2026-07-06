# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# WireGuard
-keep class com.wireguard.** { *; }
-keepclassmembers class com.wireguard.** { *; }

# VPN Service
-keep class com.monvpn.app.** { *; }
-keepclassmembers class com.monvpn.app.** { *; }

# Supabase
-keep class io.supabase.** { *; }
-keepclassmembers class io.supabase.** { *; }

# OkHttp
-dontwarn okhttp3.**
-dontwarn okio.**
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }

# Gson
-keepattributes Signature
-keepattributes *Annotation*
-keep class sun.misc.Unsafe { *; }
-keep class com.google.gson.** { *; }

# Kotlin
-keep class kotlin.** { *; }
-keep class kotlinx.** { *; }

# AndroidX
-keep class androidx.** { *; }
-keep interface androidx.** { *; }

# Security
-keep class java.security.** { *; }
-keep class javax.crypto.** { *; }
