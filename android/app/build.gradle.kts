plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "org.partageplus.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        // AGP 8 désactive resValues par défaut. Requis par les `resValue`
        // des flavors ci-dessous, qui définissent le nom affiché de l'app.
        resValues = true
    }

    defaultConfig {
        applicationId = "org.partageplus.app"
        // flutter.minSdkVersion vaut 24 (Android 7.0) sur Flutter 3.44.
        // Suffisant pour flutter_secure_storage et geolocator, et compatible
        // avec les appareils bas de gamme visés : inutile de le surcharger.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Flavors dev / prod : deux applicationId distincts pour permettre
    // l'installation simultanée des deux environnements sur un même appareil.
    flavorDimensions += "environnement"

    productFlavors {
        create("dev") {
            dimension = "environnement"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "Partage+ (dev)")
        }
        create("prod") {
            dimension = "environnement"
            resValue("string", "app_name", "Partage+")
        }
    }

    buildTypes {
        release {
            // TODO(Phase 12) : keystore de release + key.properties hors dépôt.
            // Signature avec les clés de debug pour l'instant, afin que
            // `flutter run --release` fonctionne.
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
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
