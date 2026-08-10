# Noted Out-of-Scope Items

During investigation, the following items were observed but determined to be outside the immediate scope of currency and mathematical conversion logic:

1. **UoM (Unit of Measure) Conversion Rates**: Currently UoMs are string labels without automated physical unit conversion factors (e.g. 1 kg to grams). This is an feature extension rather than a currency math bug.
2. **App Notifications Backend Persistence**: `AppNotification` objects are held in-memory and not persisted to SQLite database. Out of scope for financial math logic.
3. **UI Animation Polish**: Miscellaneous UI animation/transition tweaks noted in project cards are UI aesthetic considerations unrelated to core financial logic.
