import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing is read from android/local.properties (same approach as
// sp-flutter-new). Add these keys there (never commit them):
//   storeFile=/absolute/path/to/dcp-release.jks
//   storePassword=...
//   keyAlias=...
//   keyPassword=...
val localProperties = Properties().apply {
    val file = rootProject.file("local.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
val hasReleaseKey = localProperties.getProperty("storeFile") != null

// Google Maps key for Android (Maps SDK for Android, restricted to
// com.drycleanpe.app + SHA-1). Add it to android/local.properties:
//   mapsApiKey=AIza...
val mapsApiKey = localProperties.getProperty("mapsApiKey") ?: "ADD_ANDROID_MAPS_KEY"

android {
    namespace = "com.drycleanpe.app"
    compileSdk = 36
    ndkVersion = "26.1.10909125"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.drycleanpe.app"
        minSdk = 26
        targetSdk = 36
        // Version comes from pubspec.yaml (version: x.y.z+code). No flavors.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
        manifestPlaceholders["mapsApiKey"] = mapsApiKey
        ndk {
            abiFilters += listOf("arm64-v8a", "armeabi-v7a")
        }
    }

    signingConfigs {
        create("release") {
            if (hasReleaseKey) {
                storeFile = file(localProperties.getProperty("storeFile"))
                storePassword = localProperties.getProperty("storePassword")
                keyAlias = localProperties.getProperty("keyAlias")
                keyPassword = localProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Falls back to the debug key until the release keystore is set up.
            signingConfig = if (hasReleaseKey) signingConfigs.getByName("release")
                            else signingConfigs.getByName("debug")
        }
    }

    lint {
        disable += "InvalidPackage"
        checkReleaseBuilds = false
    }
}

flutter {
    source = "../.."
}
