import java.io.StringReader
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Per-company build flavors (AXILR-154). Every folder in <repo>/flavors that
// holds a flavor.properties becomes a product flavor of the same name, so no
// company is named in this file. Only flavors/demo is committed; real company
// folders are git-ignored (docs/FLAVORS.md).
val flavorsDir: File = rootProject.file("../flavors")
val flavorNamePattern = Regex("^[a-z][a-z0-9]*$")

// UTF-8 so Arabic app names work; a leading BOM (Windows editors and
// PowerShell add one) would otherwise hide the first key.
fun loadProperties(file: File): Properties =
    Properties().apply {
        load(StringReader(file.readText(Charsets.UTF_8).removePrefix(Char(0xFEFF).toString())))
    }

val companyFlavors: List<Pair<String, Properties>> =
    (flavorsDir.listFiles() ?: emptyArray())
        .filter { File(it, "flavor.properties").isFile }
        .sortedBy { it.name }
        .map { dir ->
            require(flavorNamePattern.matches(dir.name)) {
                "Flavor folder '${dir.name}' must be lowercase letters and digits, starting with a letter."
            }
            dir.name to loadProperties(File(dir, "flavor.properties"))
        }

fun Properties.required(flavor: String, key: String): String =
    getProperty(key)?.trim()?.takeIf { it.isNotEmpty() }
        ?: throw GradleException("flavors/$flavor/flavor.properties is missing '$key'.")

android {
    namespace = "com.axilrep.axil_rep_mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Replaced by each flavor's applicationId.
        applicationId = "com.axilrep.axil_rep_mobile"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appName"] = "AXIL REP"
        manifestPlaceholders["mapsApiKey"] = ""
    }

    signingConfigs {
        companyFlavors.forEach { (name, _) ->
            // Release keys stay outside git: flavors/<name>/signing.properties.
            val signingFile = File(flavorsDir, "$name/signing.properties")
            if (signingFile.isFile) {
                val signing = loadProperties(signingFile)
                create(name) {
                    storeFile = File(flavorsDir, "$name/${signing.required(name, "storeFile")}")
                    storePassword = signing.required(name, "storePassword")
                    keyAlias = signing.required(name, "keyAlias")
                    keyPassword = signing.required(name, "keyPassword")
                }
            }
        }
    }

    flavorDimensions += "company"
    productFlavors {
        companyFlavors.forEach { (name, props) ->
            create(name) {
                dimension = "company"
                applicationId = props.required(name, "applicationId")
                manifestPlaceholders["appName"] = props.required(name, "appName")
                manifestPlaceholders["mapsApiKey"] = props.getProperty("mapsApiKey", "").trim()
                // Without a release key the flavor signs with the debug key,
                // which is fine for local runs and refused by the stores.
                signingConfig = signingConfigs.findByName(name) ?: signingConfigs.getByName("debug")
            }
        }
    }

    sourceSets {
        companyFlavors.forEach { (name, _) ->
            // Optional per-company launcher icon and other resources.
            getByName(name).res.srcDir(File(flavorsDir, "$name/android/res"))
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
