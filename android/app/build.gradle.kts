import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Real AdMob App ID: put `admobAppId=...` in the git-ignored local.properties.
// The committed default is Google's sample App ID so debug builds need no setup.
val admobLocalProperties = Properties()
val admobLocalFile = rootProject.file("local.properties")
if (admobLocalFile.exists()) {
    admobLocalFile.inputStream().use { admobLocalProperties.load(it) }
}
val admobAppId = admobLocalProperties.getProperty("admobAppId")
    ?: "ca-app-pub-3940256099942544~3347511713"

android {
    namespace = "com.craftlineinteractive.disedoku"
    compileSdk = maxOf(flutter.compileSdkVersion, 36)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.craftlineinteractive.disedoku"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // google_mobile_ads 9.3.0 requires minSdk 24 (package docs say 23+).
        minSdk = maxOf(flutter.minSdkVersion, 24)
        targetSdk = flutter.targetSdkVersion
        manifestPlaceholders["admobAppId"] = admobAppId
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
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
