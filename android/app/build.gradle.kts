import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// ---------------------------------------------------------------------------
// Signature release
// Priorité : variables d'environnement (CI) > android/key.properties (local)
// > repli sur la clé de debug (APK installable en sideload, PAS pour le Play Store).
//   KEYSTORE_PATH, KEYSTORE_PASSWORD, KEY_ALIAS, KEY_PASSWORD
//   key.properties : storeFile=, storePassword=, keyAlias=, keyPassword=
// ---------------------------------------------------------------------------
val keyProperties = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}

fun signingValue(env: String, prop: String): String? =
    System.getenv(env)?.takeIf { it.isNotBlank() }
        ?: keyProperties.getProperty(prop)?.takeIf { it.isNotBlank() }

val releaseStoreFile = signingValue("KEYSTORE_PATH", "storeFile")
val releaseStorePassword = signingValue("KEYSTORE_PASSWORD", "storePassword")
val releaseKeyAlias = signingValue("KEY_ALIAS", "keyAlias")
val releaseKeyPassword = signingValue("KEY_PASSWORD", "keyPassword")
val hasReleaseKey = releaseStoreFile != null && releaseStorePassword != null &&
    releaseKeyAlias != null && releaseKeyPassword != null &&
    rootProject.file(releaseStoreFile).exists()

android {
    namespace = "fr.royaumekenza.royaume_kenza"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "fr.royaumekenza.royaume_kenza"
        // Android 7.0+. flutter_tts et shared_preferences_android exigent 24.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        // versionCode / versionName viennent de `version:` dans pubspec.yaml.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        // Clé de debug FIXE, versionnée (dépôt privé, usage familial) : sans elle,
        // chaque machine de build GitHub crée sa propre clé de debug, et Android
        // refuse de mettre à jour l'application (« Application non installée »).
        getByName("debug") {
            val familyKey = file("famille-debug.keystore")
            if (familyKey.exists()) {
                storeFile = familyKey
                storePassword = "android"
                keyAlias = "androiddebugkey"
                keyPassword = "android"
            }
        }
        if (hasReleaseKey) {
            create("release") {
                storeFile = rootProject.file(releaseStoreFile!!)
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKey) {
                signingConfigs.getByName("release")
            } else {
                logger.warn(
                    "Royaume de Kenza : aucune clé de signature release trouvée, " +
                        "l'APK release est signé avec la clé de DEBUG (OK pour une " +
                        "installation familiale, refusé par le Play Store).",
                )
                signingConfigs.getByName("debug")
            }
            // Pas de R8 / réduction des ressources : évite de casser les plugins
            // (réflexion côté flutter_tts / speech_to_text). Le poids de l'app
            // vient surtout des assets audio, que R8 ne réduit pas.
            isMinifyEnabled = false
            isShrinkResources = false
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
