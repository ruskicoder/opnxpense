# Design Document — Currency QoL and Localization Features

## 1. Overview

This design document outlines the technical implementation plan for currency independence, automatic multi-currency conversion, online/offline rate polling, and complete localization across the application. The primary design goal is to allow individual orders to have different currencies (e.g. USD, EUR, VND, KPW) while summing up to a unified project budget total in the user's chosen "Default Currency". 

If an order's currency differs from the default currency, prices will display in a dual-format (e.g., `10 $ | 254k đ`). The exchange rates will be polled from a free, public API without key restrictions, falling back to cached local variables when offline.

---

## 2. Architecture

The system utilizes a client-side architecture where `AppConfig` acts as the single source of truth for the reporting default currency and the local cache of USD exchange rates. A dedicated `CurrencyService` polls exchange rates in the background.

```mermaid
graph TD
    A[UI Screen] -->|Reads| B(AppConfig)
    A -->|Renders Price| C(AppFormat)
    B -->|Polls Rates| D(CurrencyService)
    D -->|GET| E[open.er-api.com]
    B -->|Loads/Saves| F(SharedPreferences)
    G(SQLite Database) -->|Stores Order JSON| H(Order Model)
    H -->|Contains| I(Order Currency & Rate)
```

### Data Flow for Price Display
1. When rendering an order item or subtotal, the UI queries the order's specific `currency` and `exchangeRate` alongside the global `AppConfig.currencyCode`.
2. If they match, it formats and returns the price normally.
3. If they mismatch, it calculates: `convertedAmount = originalAmount * (defaultCurrencyRateToUSD / orderCurrencyRateToUSD)`.
4. The formatter combines both strings: `${originalAmount} ${originalSymbol} | ${convertedAmount} ${defaultSymbol}`.

---

## 3. Components and Interfaces

### 3.1. CurrencyService
A singleton helper class to poll rates online:
*   `Future<Map<String, double>> fetchLatestRates()`: Performs an HTTP GET request to `https://open.er-api.com/v6/latest/USD`. On success, parses the `rates` map and returns it. On failure or timeout, returns an empty map (triggering offline fallback).

### 3.2. Model Updates (`Order`)
We will extend the `Order` model in `lib/models/project_models.dart`:
*   `String currency`: Defaults to `'VND'`.
*   `double exchangeRate`: Defaults to `25400.0` (rate of VND relative to USD).
*   Add these fields to `toJson`, `fromJson`, and `copyWith`.

### 3.3. Formatting Utilities (`AppFormat`)
We will add a helper in `lib/utils/app_format.dart`:
*   `static String formatDual(double amount, String orderCurrency, double orderRate)`:
    *   Retrieves the default currency code and rates map from `appConfig`.
    *   If `orderCurrency == appConfig.currencyCode`, formats and returns the single amount.
    *   Else, calculates `convertedAmount = amount * (appConfig.rateFor(appConfig.currencyCode) / orderRate)` and returns:
        `[Formatted originalAmount] [orderCurrencySymbol] | [Formatted convertedAmount] [defaultCurrencySymbol]`.

---

## 4. Data Models

Since SQLite stores the entire model structure as a JSON string inside the `data` column, no database schema migration or raw SQL scripts are needed. Backward compatibility is handled by default values in `fromJson`:
```dart
currency: json['currency'] as String? ?? 'VND',
exchangeRate: (json['exchangeRate'] as num?)?.toDouble() ?? 25400.0,
```

---

## 5. Error Handling

### 5.1. Network Failures & Offline Mode
*   If the HTTP request fails or times out, the `CurrencyService` returns empty, and `AppConfig` falls back to the previously cached rates in `SharedPreferences`. If those don't exist, it uses hardcoded 2026 default values (VND: 25400.0, EUR: 0.92, KPW: 900.0, etc.).

### 5.2. Mismatched or Invalid Exchange Rates
*   If an exchange rate is parsed as `0` or negative, the system falls back to `1.0` to prevent division-by-zero crashes.
*   If a custom currency rate is needed and offline, the app prompts the user to enter the rate manually relative to USD.

---

## 6. Testing Strategy

1.  **Arithmetic Verification**: Unit test to verify the conversion formulas under different base rates.
2.  **Formatter Formatting**: Unit test to ensure dual prices render correctly with localized spacing.
3.  **Fallback Test**: Verify fallback behavior when the network API fails.
