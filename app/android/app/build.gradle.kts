import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // Required to compile the Glance home screen widgets.
    id("org.jetbrains.kotlin.plugin.compose")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Apply the Firebase plugin only when credentials have been dropped in, so the
// project still builds for contributors who do not have google-services.json.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

// Release signing uses android/key.properties when it exists and falls back to
// the debug keys otherwise, so contributors can still build a release.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKeystore = keystorePropertiesFile.exists()
if (hasReleaseKeystore) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

// A debug-signed release can never be updated in place by a properly signed
// one, so make the fallback impossible to miss.
gradle.taskGraph.whenReady {
    if (!hasReleaseKeystore && allTasks.any { it.name.contains("Release") }) {
        logger.warn(
            "WARNING: android/key.properties not found. This release build is signed with the " +
                "DEBUG key: fine for personal use, but it cannot be published or later updated " +
                "by a release-signed build. See docs/deployment.md.",
        )
    }
}

android {
    namespace = "com.birthdayreminder.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.birthdayreminder.app"
        // Flutter's default minimum (API 24+) already satisfies the contacts and
        // notification plugins, so the scaffold value is kept.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Declared before buildTypes so the release build type can reference it.
    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig =
                if (hasReleaseKeystore) signingConfigs.getByName("release")
                else signingConfigs.getByName("debug")
        }
    }

    // Jetpack Glance (the home screen widgets) is built on Compose.
    buildFeatures {
        compose = true
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    // Renders the countdown widgets. Data comes from home_widget's preferences.
    implementation("androidx.glance:glance-appwidget:1.2.0")

    // Plain JVM tests for the countdown maths and snapshot parsing.
    testImplementation("junit:junit:4.13.2")
    // The JVM unit tests need a real org.json; the mockable android.jar only
    // ships stubs that throw.
    testImplementation("org.json:json:20240303")
}

flutter {
    source = "../.."
}
