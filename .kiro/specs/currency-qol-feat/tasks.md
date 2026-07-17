# Implementation Plan — Currency QoL and Localization Features

- [ ] 1. Update Order Model and Data Schema
  - [ ] 1.1 Add `currency` and `exchangeRate` fields to `Order` class in `lib/models/project_models.dart`
  - [ ] 1.2 Update `toJson` and `fromJson` serialization methods to handle the new fields with backward-compatible defaults
  - [ ] _Requirements: 2.1, 2.2, 2.3_

- [ ] 2. Implement Network Exchange Rate Polling
  - [ ] 2.1 Create `lib/services/currency_service.dart` containing online fetcher for `https://open.er-api.com/v6/latest/USD`
  - [ ] 2.2 Implement local fallback logic utilizing cached SharedPreferences and hardcoded 2026 constants
  - [ ] _Requirements: 3.1, 3.2, 3.3_

- [ ] 3. Update AppConfig State Management
  - [ ] 3.1 Modify `AppConfig` to load/save the default currency rates map from SharedPreferences
  - [ ] 3.2 Implement rate lookup helper `double getRate(String currency)` returning rate relative to USD
  - [ ] _Requirements: 3.1, 3.2_

- [ ] 4. Overhaul Formatting Utilities
  - [ ] 4.1 Update `AppFormat` with `formatDual(double amount, String orderCurrency, double orderRate)` displaying both currencies when they mismatch
  - [ ] _Requirements: 5.1_

- [ ] 5. Implement Switch Conversion Prompts
  - [ ] 5.1 Implement Option A (Convert All) and Option B (Convert Non-Custom Only) database update loops in settings
  - [ ] 5.2 Add confirmation modal dialog triggers during Default Currency change in settings list
  - [ ] _Requirements: 4.1, 4.2, 4.3_

- [ ] 6. Update Order Forms and Selectors
  - [ ] 6.1 Update `CreateOrderScreen` and `EditOrderScreen` forms to support choosing order-specific currency
  - [ ] 6.2 Save selected currency and dynamic exchange rate value into the created order object
  - [ ] _Requirements: 2.1, 2.2_

- [ ] 7. Update UI Displays and Calculations
  - [ ] 7.1 Refactor dashboard project cards and totals lists to call the dual price formatter
  - [ ] 7.2 Dynamically convert project totals and budget usages using order-specific stored exchange rates
  - [ ] _Requirements: 5.1, 5.2_

- [ ] 8. Verify Codebase
  - [ ] 8.1 Run `flutter analyze` to ensure clean static analysis
  - [ ] 8.2 Run `flutter test` to verify unit test assertions
  - [ ] _Requirements: 1.1_
