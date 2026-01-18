import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

// ✅ key.properties o‘qish
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.atomic.luckyspinucearner"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // ✅ applicationId namespace bilan mos bo‘lsin (Play Console uchun muhim)
        applicationId = "com.atomic.luckyspinucearner"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // ✅ RELEASE SIGNING
    signingConfigs {
        create("release") {
            // key.properties bo‘lmasa build yiqilmasin deb tekshirib olamiz
            if (keystorePropertiesFile.exists()) {
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // ✅ endi debug emas, release keystore bilan imzolanadi
            signingConfig = signingConfigs.getByName("release")

            // (ixtiyoriy) shrink/minify keyinroq qo‘shasan. Hozir o‘chirib turamiz:
            isMinifyEnabled = false
            isShrinkResources = false
        }

        debug {
            // debug o‘z holicha qoladi
        }
    }
}

flutter {
    source = "../.."
}
