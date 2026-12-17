# DevOps: 02 Mobile Build & Release Pipeline (Flutter)

This document details the build automation, Android keystore signing, and deployment tracks for the **Unix Tamagotchi** using native Flutter tooling and Google Play Console tracks.

---

## 1. Release Flow Architecture

```mermaid
flowchart TD
    GitTag["Git Release Tag (e.g. v1.0.0-poc)"] --> Build["flutter build appbundle --release"]
    Build --> Obfuscate["Apply AOT Obfuscation & Strip Symbols"]
    Obfuscate --> Sign["Sign with Android Keystore (tamagotchi-key)"]
    Sign --> Artifact["Build Output: app-release.aab"]

    Artifact --> Internal["Google Play Console: Internal Testing Track"]
    Internal --> Closed["Closed Beta Track (Testers Group)"]
    Closed --> Prod["Production Release Track"]
```

---

## 2. Android release signing (`apps/mobile/android/app/build.gradle.kts`)

This is the release target. Replace the debug signing fallback before distribution. Run Flutter commands in `apps/mobile`.

```kotlin
android {
    ...
    signingConfigs {
        create("release") {
            storeFile = file(requireNotNull(System.getenv("KEYSTORE_PATH")))
            storePassword = System.getenv("KEYSTORE_PASSWORD")
            keyAlias = System.getenv("KEY_ALIAS")
            keyPassword = System.getenv("KEY_PASSWORD")
        }
    }

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}
```

---

## 3. Production Build Command

```bash
# Build production Android App Bundle (AAB) with code obfuscation:
flutter build appbundle --release \
  --obfuscate \
  --split-debug-info=./build/app/outputs/symbols
```

## 4. iOS Release Pipeline

> [!NOTE]
> **iOS builds and App Store submission are scheduled for Phase 3.** The current pipeline covers Android only. iOS provisioning profiles, Xcode archiving, TestFlight distribution, and App Store Connect submission will be added in a dedicated document when the project targets iOS.
