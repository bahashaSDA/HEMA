# Keep Flutter plugin entry points and the keystore/biometric classes used by
# flutter_secure_storage and local_auth.
-keep class io.flutter.** { *; }
-keep class androidx.biometric.** { *; }
-keep class androidx.security.crypto.** { *; }
-dontwarn com.google.android.play.core.**
