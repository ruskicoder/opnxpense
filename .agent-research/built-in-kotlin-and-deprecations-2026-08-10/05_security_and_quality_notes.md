# Security, Safety, and Code Quality Notes

## 1. Async BuildContext Safety (`use_build_context_synchronously`)
- **Observation**: Lines in `order_items_list.dart` and `profile_settings_list.dart` invoke `Navigator` or `AppUI` after `await` operations.
- **Severity**: Low to Medium (risk of runtime `StateError` or memory leak if widget unmounts during async task).
- **Remediation**: Guard all async callbacks with `if (mounted)` or check `if (context.mounted)` before accessing `Navigator` or `Theme.of(context)`.

## 2. Deprecated Form Field Parameters
- **Observation**: Multiple form screens (`create_order_screen.dart`, `create_payment_screen.dart`, `edit_order_screen.dart`, etc.) pass `value:` to `DropdownButtonFormField`.
- **Severity**: Low (Deprecation warning in current Flutter versions; may become breaking error in future Flutter releases).
- **Remediation**: Replace with `initialValue:`.

## 3. General Security Findings
- **Result**: No hardcoded credentials, secret leaks, or insecure API usage found in the audited files.
