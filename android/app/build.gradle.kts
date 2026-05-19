import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Google Services — wajib untuk Firebase
    id("com.google.gms.google-services")
    // Firebase Crashlytics - DISABLED sementara karena belum diaktifkan di Firebase Console
    // id("com.google.firebase.crashlytics")
}

android {
    namespace = "com.growmon.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Enable core library desugaring untuk flutter_local_notifications
        isCoreLibraryDesugaringEnabled = true
    }

    // Updated to compilerOptions to resolve deprecation warning
    kotlin {
        compilerOptions {
            jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
        }
    }

    defaultConfig {
        applicationId = "com.growmon.app"
        minSdk = 24   // Android 7.0 - kompatibel dengan mayoritas device
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Tambahkan multidex support untuk Firebase
        multiDexEnabled = true
    }

    buildTypes {
        release {
            // Load key.properties
            val keystorePropertiesFile = rootProject.file("key.properties")
            if (keystorePropertiesFile.exists()) {
                val keystoreProperties = Properties()
                keystoreProperties.load(FileInputStream(keystorePropertiesFile))
                signingConfig = signingConfigs.create("release") {
                    keyAlias = keystoreProperties["keyAlias"] as String? ?: ""
                    keyPassword = keystoreProperties["keyPassword"] as String? ?: ""
                    storeFile = file(keystoreProperties["storeFile"] as String? ?: "")
                    storePassword = keystoreProperties["storePassword"] as String? ?: ""
                }
            } else {
                signingConfig = signingConfigs.getByName("debug")
            }
            isMinifyEnabled = false
            isShrinkResources = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        debug {
            isDebuggable = true
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Firebase BoM — menggunakan versi terpusat, tidak perlu tentukan versi di tiap dependency
    implementation(platform("com.google.firebase:firebase-bom:34.12.0"))

    // Firebase core services yang digunakan Growmon App
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-auth")
    implementation("com.google.firebase:firebase-firestore")
    implementation("com.google.firebase:firebase-messaging")
    implementation("com.google.firebase:firebase-config")   // Remote Config

    // MultiDex untuk menghindari 64K method limit
    implementation("androidx.multidex:multidex:2.0.1")
    
    // Core library desugaring untuk flutter_local_notifications
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}