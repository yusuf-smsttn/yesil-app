plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.yesil_app"
    // permission_handler en az Android 17 (API 37) ile derlenmeyi istiyor.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications yeni Java tarih sınıflarını kullanıyor,
        // eski Android sürümlerinde de çalışması için gerekli.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Firebase bu kimlikle kayıtlı. Değiştirilirse Firebase ayarı da yenilenmeli.
        applicationId = "com.myusuf.yesilyasam"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // Health Connect eklentisi en az Android 8.0 (API 26) istiyor.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // GitHub'da derlenen APK hep aynı anahtarla imzalanır, yoksa telefon yeni
    // sürümü eskisinin üstüne kurmaz. Anahtar dosyası depoda durmaz, derleme
    // sırasında GitHub'ın gizli değerinden oluşturulur (.github/workflows).
    // Dosya gizli olduğu için şifresinin burada yazması sorun değil.
    val imzaDosyasi = rootProject.file("imza.jks")
    signingConfigs {
        if (imzaDosyasi.exists()) {
            create("yayin") {
                storeFile = imzaDosyasi
                storePassword = "yesilyasam"
                keyAlias = "yesilyasam"
                keyPassword = "yesilyasam"
            }
        }
    }

    buildTypes {
        release {
            // Bilgisayarda anahtar yoksa eskisi gibi debug anahtarı kullanılır.
            val imza = if (imzaDosyasi.exists()) "yayin" else "debug"
            signingConfig = signingConfigs.getByName(imza)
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
