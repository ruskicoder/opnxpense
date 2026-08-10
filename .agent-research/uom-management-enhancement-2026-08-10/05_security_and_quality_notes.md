# Security, Safety, and Code-Quality Notes

## 1. UoM Deduplication & Database Synchronization (Severity: LOW)
- **Observation**: When combining `_metricUnits`, `_imperialUnits`, `_regionalUnits`, and `_customUoms` in `uomList`, duplicate strings must be safely deduped (`combined.toSet().toList()`) so item dropdown forms don't crash with duplicate key errors in `DropdownButton` or `Autocomplete`.
- **Status**: Currently safe in `app_config.dart` line 117 (`combined.toSet().toList()`).

## 2. Hardcoded Static Strings vs Localization Key Lookup (Severity: LOW)
- **Observation**: Regional UoMs like `['Cái', 'Hộp', 'pcs', 'box']` are stored as literal string arrays per locale. When displaying unit lists, string encoding must remain UTF-8 clean for Cyrillic (`шт`), Hanzi (`个`, `個`), and Hangul (`개`).
