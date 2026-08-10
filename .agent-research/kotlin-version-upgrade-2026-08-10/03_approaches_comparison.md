# Candidate Approaches Comparison

| Criteria | Approach A: Kotlin 2.2.20 in settings.gradle.kts (Implemented & Verified) | Approach B: Bypass check via `--android-skip-build-dependency-validation` |
|---|---|---|
| **Kotlin Version** | Explicitly locked to `2.2.20` in `android/settings.gradle.kts`. | Leaves Kotlin version resolution unmanaged or on older fallback. |
| **Build Warnings** | Zero warnings emitted during `flutter build apk`. | Suppresses warning via CLI flag only; root warning remains. |
| **Future Stability** | High (fully compliant with Flutter SDK requirements). | Low (will fail when Flutter completely drops Kotlin 2.0.0). |
| **Status** | **Implemented & Verified (✓ Built APK)** | Not recommended. |
