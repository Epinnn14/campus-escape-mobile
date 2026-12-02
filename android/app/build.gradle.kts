import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Kunci rilis, supaya APK baru bisa di-install menimpa versi lama:
// - lokal : android/key.properties (storeFile, storePassword, keyAlias, keyPassword)
// - CI    : file android/app/upload-keystore.jks + env ANDROID_KEYSTORE_PASSWORD
// Kalau tidak ada dua-duanya, build rilis memakai debug key seperti sebelumnya.
val keystoreProps = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}
val releaseStoreFile = file(keystoreProps.getProperty("storeFile") ?: "upload-keystore.jks")
val releaseStorePassword: String? =
    keystoreProps.getProperty("storePassword") ?: System.getenv("ANDROID_KEYSTORE_PASSWORD")
val hasReleaseKey = releaseStoreFile.exists() && !releaseStorePassword.isNullOrEmpty()

android {
    namespace = "com.campusescape.campus_escape"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.campusescape.campus_escape"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // Firebase Auth butuh minimal API 23 (Android 6.0).
        minSdk = maxOf(23, flutter.minSdkVersion)
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = releaseStoreFile
                storePassword = releaseStorePassword
                keyAlias = keystoreProps.getProperty("keyAlias") ?: "upload"
                // Keystore PKCS12: password kunci = password keystore.
                keyPassword = keystoreProps.getProperty("keyPassword") ?: releaseStorePassword
            }
        }
    }

    buildTypes {
        release {
            // Tanpa kunci rilis: debug key, supaya `flutter run --release` tetap jalan.
            signingConfig = signingConfigs.getByName(if (hasReleaseKey) "release" else "debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
