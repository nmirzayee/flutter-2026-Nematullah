# Release builds run R8 (isMinifyEnabled = true).
# Flutter references Play Core classes for deferred components; this app
# does not use them, so silence the missing-class warnings.
-dontwarn com.google.android.play.core.**
# flutter_secure_storage pulls in Tink, which references compile-only annotations.
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**
