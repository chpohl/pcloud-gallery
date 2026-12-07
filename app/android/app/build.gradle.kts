plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "io.github.chpohl.cumuvue"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "io.github.chpohl.cumuvue"
        // Android 10.
        minSdk = 29
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // The release build and the test build. Gradle allows neither "release"
    // nor a name starting with "test" for a flavor, hence prod and qa.
    flavorDimensions += "build"
    productFlavors {
        create("prod") {
            dimension = "build"
            manifestPlaceholders["appName"] = "cumuvue"
        }
        create("qa") {
            dimension = "build"
            applicationIdSuffix = ".test"
            manifestPlaceholders["appName"] = "cumuvue test"
        }
    }

    buildTypes {
        release {
            // Signed with the key Android's tools create on the build machine,
            // until a public release needs a shared key.
            signingConfig = signingConfigs.getByName("debug")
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
