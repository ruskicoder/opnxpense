# External Research & Documentation Sources

## Primary Official Documentation Sources

1. **Flutter Official Breaking Changes Guide — Built-in Kotlin Migration**
   - **URL**: `https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-app-developers`
   - **Key Finding**: Android Gradle Plugin (AGP) 9.0+ built-in Kotlin support removes the requirement to manually apply `kotlin-android` (or `org.jetbrains.kotlin.android`).
   - **Action Items**:
     - Remove `id("kotlin-android")` from `android/app/build.gradle.kts`.
     - Remove `id("org.jetbrains.kotlin.android")` plugin declaration from `android/settings.gradle.kts`.
     - Remove `android.builtInKotlin=false` and `android.newDsl=false` flags from `android/gradle.properties`.
     - Update Kotlin compiler options in Gradle DSL if needed.

2. **Android Gradle Plugin 9.0 Release Notes & Kotlin DSL Migration**
   - **URL**: `https://developer.android.com/build/releases/gradle-plugin`
   - **Key Finding**: AGP 9.0 introduces native built-in Kotlin support. `kotlinOptions { jvmTarget = "17" }` block in `build.gradle.kts` is replaced by built-in compilation target handling or `compilerOptions`.

3. **Flutter API Deprecation Guides (v3.31+, v3.33+)**
   - **`DropdownButtonFormField` API Reference**: `value` property deprecated in favor of `initialValue` for initial form field selection.
   - **`Switch` API Reference**: `activeColor` property deprecated in favor of `activeThumbColor`.
