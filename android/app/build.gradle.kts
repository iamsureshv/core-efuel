plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.ksnalabs.efuelsoft"
     compileSdk = 35
    defaultConfig {
        applicationId = "com.ksnalabs.efuelsoft" // update with your actual package
        minSdk = 23
        targetSdk = 34
        versionCode = (properties["flutter.versionCode"] as? String)?.toInt() ?: 1
        versionName = properties["flutter.versionName"] as? String ?: "1.0"

        manifestPlaceholders["appAuthRedirectScheme"] = "com.ksnalabs.efuelsoft"
    }

    // For NDK version (if needed)
    ndkVersion = properties["flutter.ndkVersion"] as? String ?: "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "11"
    }


     buildTypes {
        release {
            // Enables code shrinking, obfuscation, and optimization
            isMinifyEnabled = true
            // Enables resource shrinking, which removes unused resources
            isShrinkResources = true
            // Specifies the ProGuard rules file for code shrinking
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            // Configure your signing config if available
            // signingConfig = signingConfigs.getByName("release")

             ndk {
            debugSymbolLevel = "none"
        }
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("org.jetbrains.kotlin:kotlin-stdlib-jdk8")
    implementation("com.google.android.gms:play-services-location:17.0.0")
    implementation("com.google.gms:google-services:4.3.15")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

