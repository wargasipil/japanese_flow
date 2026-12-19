import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Google Play upload key, kept OUTSIDE the repo (never commit it):
// $JF_KEY_PROPERTIES, else ~/.japanese_flow/key.properties, with
// storeFile / storePassword / keyAlias / keyPassword. A relative storeFile
// sits next to key.properties. Without the file the release build falls back
// to the debug key (fine for a local phone install, refused by Play).
val keyPropertiesFile: File =
    System.getenv("JF_KEY_PROPERTIES")?.takeIf { it.isNotBlank() }?.let { File(it) }
        ?: File(System.getProperty("user.home"), ".japanese_flow/key.properties")
val hasUploadKey = keyPropertiesFile.isFile
val keyProperties = Properties().apply {
    if (hasUploadKey) keyPropertiesFile.inputStream().use { load(it) }
}
if (!hasUploadKey) {
    logger.warn(
        "Japanese Flow: no upload key at ${keyPropertiesFile.path}; " +
            "the release build is signed with the DEBUG key (not for Google Play).",
    )
}

android {
    namespace = "com.wargasipil.japanese_flow"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.wargasipil.japanese_flow"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // From pubspec.yaml `version: name+code`; Google Play needs a higher
        // code for every upload.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Native symbols go into the app bundle, so Play can read native
        // crash stacks (and does not warn about missing debug symbols).
        ndk {
            debugSymbolLevel = "SYMBOL_TABLE"
        }
    }

    signingConfigs {
        create("release") {
            if (hasUploadKey) {
                val store = File(keyProperties.getProperty("storeFile"))
                storeFile = if (store.isAbsolute) store else File(keyPropertiesFile.parentFile, store.path)
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // R8 shrinking stays on (the Flutter plugin's release default).
            signingConfig = signingConfigs.getByName(if (hasUploadKey) "release" else "debug")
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

dependencies {
    // JVM unit tests of the lock-screen card picker and the widgets (android/app/src/test).
    testImplementation("junit:junit:4.13.2")
    // Android's org.json is a stub in JVM tests; the real one reads the widget files there.
    testImplementation("org.json:json:20240303")
}
