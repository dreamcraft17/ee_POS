plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.epluse.eepos"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.epluse.eepos"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // -------- Release signing from gradle.properties (Option B) --------
    signingConfigs {
        create("release") {
            // Only configure when all props are present (helps on CI/PRs)
            val hasAll =
                project.hasProperty("RELEASE_STORE_FILE") &&
                project.hasProperty("RELEASE_STORE_PASSWORD") &&
                project.hasProperty("RELEASE_KEY_ALIAS") &&
                project.hasProperty("RELEASE_KEY_PASSWORD")

            if (hasAll) {
                storeFile = file(project.property("RELEASE_STORE_FILE") as String)
                storePassword = project.property("RELEASE_STORE_PASSWORD") as String
                keyAlias = project.property("RELEASE_KEY_ALIAS") as String
                keyPassword = project.property("RELEASE_KEY_PASSWORD") as String
            } else {
                // Optional: uncomment to fail fast if missing
                // throw GradleException("Missing release signing properties in gradle.properties")
                println("Warning: Release signing properties are missing; release build may be unsigned.")
            }
        }
    }

    buildTypes {
        getByName("release") {
            // Use the REAL release signing (not debug)
            signingConfig = signingConfigs.getByName("release")

            // Safe defaults for Flutter; enable later if you add proper rules
            isMinifyEnabled = false
            isShrinkResources = false
            // If you enable minify/shrink later, add proguard files:
            // proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
        getByName("debug") {
            // leave default debug signing
        }
    }
}

flutter {
    source = "../.."
}
