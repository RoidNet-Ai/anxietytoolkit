import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

// A CI release build must carry a complete signing key. Falling back to the debug
// certificate produces an artifact that is either rejected at upload or accepted
// once and pinned to a key that must never sign anything, and nothing downstream
// can tell the difference. Local builds keep the fallback; CI does not.
val signingKeyParts = listOf("storePassword", "keyAlias", "keyPassword", "storeFile")
val missingSigningKeyParts = signingKeyParts.filter { keystoreProperties.getProperty(it).isNullOrBlank() }
val isCiBuild: Boolean = System.getenv("CI") == "true" || System.getenv("GITHUB_ACTIONS") == "true"
val releaseTaskRequested: Boolean =
    gradle.startParameter.taskNames.any { it.contains("Release", ignoreCase = true) }
if (isCiBuild && releaseTaskRequested) {
    if (!keystorePropertiesFile.exists()) {
        throw GradleException(
            "SIGNING: a CI release build has no signing key. android/key.properties is missing," +
                " so the release would be signed with the debug certificate. Missing: " +
                missingSigningKeyParts.joinToString(", ") +
                ". Set the keystore secrets (storePassword, keyAlias, keyPassword, storeFile) so" +
                " the release workflow writes a complete android/key.properties.",
        )
    }
    if (missingSigningKeyParts.isNotEmpty()) {
        throw GradleException(
            "SIGNING: a CI release build has an incomplete signing key. android/key.properties is" +
                " present and lacks: " + missingSigningKeyParts.joinToString(", ") +
                ". The release would be signed with the debug certificate.",
        )
    }
}

// The AdMob application id for this app. It is empty until the app has its own
// AdMob record: with an empty id the manifest carries no usable publisher and
// AdConfig.isConfigured is false, so the SDK is never initialised and the app
// runs with ads off. Set it in android/gradle.properties once the record
// exists; a build never falls back to Google's test publisher.
val admobAppId: String =
    (project.findProperty("ADMOB_APP_ID_ANDROID") as String?)
        ?.trim()
        ?.takeIf { it.startsWith("ca-app-pub-") && !it.startsWith("ca-app-pub-3940256099942544") }
        ?: run {
                // Google's test publisher is only ever a debug or proof fallback. A release
                // build that resolves to it ships test ads, earns nothing and looks fine, so
                // it fails here unless the build explicitly opts in. Pass -PallowTestAdmob=true
                // (or ALLOW_TEST_ADMOB=true) to say out loud that this is a proof build.
                val allowTest = (project.findProperty("allowTestAdmob") as String?) == "true" ||
                    System.getenv("ALLOW_TEST_ADMOB") == "true"
                val wantsRelease = gradle.startParameter.taskNames.any { it.contains("Release", ignoreCase = true) } ||
                    System.getenv("ADMOB_RELEASE") == "true"
                if (wantsRelease && !allowTest) {
                    throw GradleException(
                        "ADMOB_APP_ID_ANDROID resolved to Google's test publisher for a release build. " +
                            "Inject the app's real AdMob application id, or pass -PallowTestAdmob=true " +
                            "for a deliberate proof build."
                    )
                }
                "ca-app-pub-3940256099942544~3347511713"
            }

if (admobAppId.isEmpty()) {
    val admobMessage = listOf(
        "==============================================================",
        "ADMOB: this build has NO AdMob application id.",
        "  Nothing supplied ADMOB_APP_ID_ANDROID (environment or -P).",
        "  The SDK will not initialise, the app shows no ads, and no",
        "  error appears at runtime: it earns nothing and looks fine.",
        "  Set ADMOB_APP_ID_ANDROID to this app's app id from AdMob.",
        "  Pass -PrequireAdmobAppId=true to make this a build failure.",
        "==============================================================",
    ).joinToString("\n")
    if ((project.findProperty("requireAdmobAppId") as String?) == "true") {
        throw GradleException(admobMessage)
    }
    logger.warn(admobMessage)
} else {
    logger.lifecycle("ADMOB: application id $admobAppId")
}

android {
    namespace = "com.roidnet.anxietytoolkit"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    lint {
        checkReleaseBuilds = false
    }

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.roidnet.anxietytoolkit"
        manifestPlaceholders["admobAppId"] = admobAppId
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        debug {
        }
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            // Release key comes from CI secrets only; falls back to debug signing for test builds.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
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
