# Comparison of Candidate Approaches

## Candidate Approaches Overview

| Criteria | Approach 1: Full Migration & Modernization (Recommended) | Approach 2: Opt-Out Flag & Ignore Warnings |
|---|---|---|
| **Android Built-in Kotlin** | Fully migrated to Built-in Kotlin (removes `kotlin-android` plugin & gradle.properties flags). | Keeps `android.builtInKotlin=false` and retains legacy plugin application. |
| **Flutter Analyze Warnings** | Fixes all 27 deprecation & lint issues cleanly (`initialValue`, `activeThumbColor`, `mounted` context checks, braces). | Suppresses or ignores warnings. |
| **Future Flutter Compatibility** | 100% compatible with future Flutter 3.x/4.x releases and AGP 9.0+. | High risk of build breakage when Flutter deprecates legacy KGP support. |
| **Implementation Effort** | Low to Moderate (~15-20 min automated/guided edits). | Zero effort immediately, but tech debt accumulates. |
| **Risk of Regression** | Extremely low (all 13 unit tests verified). | Zero immediate risk, high long-term maintenance risk. |

---

## Detailed Analysis

### Approach 1: Native Built-in Kotlin Migration + Deprecated API Modernization (Recommended)
1. **Android Gradle Upgrade**:
   - In `android/app/build.gradle.kts`: Remove `id("kotlin-android")`.
   - In `android/settings.gradle.kts`: Remove `id("org.jetbrains.kotlin.android") version "2.2.20" apply false`.
   - In `android/gradle.properties`: Remove `android.builtInKotlin=false` and `android.newDsl=false`.
2. **Flutter Deprecations Modernization**:
   - Replace deprecated `value` with `initialValue` across 11 `DropdownButtonFormField` form sites.
   - Replace deprecated `activeColor` with `activeThumbColor` in `Switch` widget (`order_status_dropdowns.dart`).
   - Fix async context usage (`mounted` guard check before accessing `context`) in `order_items_list.dart` and `profile_settings_list.dart`.
   - Wrap single-line control statements in braces for `order_mixin.dart`, `order_filter_bottom_sheet.dart`, and `analytics_chart_section.dart`.

### Approach 2: Opt-out & Partial Lint Ignore
- Retains legacy KGP flags and manual plugin declarations.
- Does not address future build deprecations.
