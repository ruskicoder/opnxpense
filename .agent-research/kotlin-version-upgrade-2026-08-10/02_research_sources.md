# External Research Sources — Kotlin 2.2.20 Upgrade

## Sources

1. **Flutter Android Gradle Migration Docs**
   - **URL**: `https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-app-developers`
   - **Finding**: Setting Kotlin version to `2.2.20` in `settings.gradle.kts` via `id("org.jetbrains.kotlin.android") version "2.2.20" apply false` ensures that Gradle and Flutter SDK resolve Kotlin 2.2.20 globally across all subprojects and plugins.

2. **Kotlin Language & Gradle Plugin Release Notes**
   - **URL**: `https://kotlinlang.org/docs/releases.html`
   - **Finding**: Kotlin 2.2.20 provides compiler performance improvements and full compatibility with AGP 9.0+ and Java 17+.
