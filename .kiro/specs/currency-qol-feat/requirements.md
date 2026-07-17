# Requirements Document — Currency QoL and Localization Features

## Introduction

This requirements document outlines the new and corrected business rules to transition the application into a fully currency-independent and globally localized tool. Currently, the application has hardcoded assumptions about the Vietnamese Dong (VND) and incomplete translations across screens, which limits its usability for other language locales.

The purpose of these features is to enable multi-currency orders, where different orders within a single project can be defined in different currencies (e.g. USD, EUR, VND, KPW). The application will support online and offline exchange rate polling relative to USD, enabling automatic conversions between any order currency and the user's selected "Default Currency". It also specifies the conversion behaviors when changing the app's default currency and ensures all prices reflect both the original and converted values where currency mismatch occurs.

---

## Requirements

### Requirement 1: Global Application Localization
**User Story:** As an international user, I want all user interface text, labels, headers, and screens to be fully translated into my selected language, so that I can use the app without encountering hardcoded Vietnamese text.

#### Acceptance Criteria
1. WHEN the language is switched to any of the 6 supported languages (en, vi, ru, zh_CN, zh_TW, kp) THEN the system SHALL globally update all UI text, headers, and labels across all screens (including Project, Order, and Line Item details).
2. IF the selected language is North Korean (`kp`) THEN the system SHALL strictly use Munhwaŏ vocabulary ("대상" for project, "지불" for payment, "조정" for settings, "공개소비지출" for app name, and "오유" for error dialogs/labels) and prohibit any South Korean (Pyojun-eo) terms.

### Requirement 2: Currency-Independent Orders & Database Schema
**User Story:** As a purchaser buying items from international sources, I want to assign different currencies and conversion rates to individual orders, so that my transaction history remains accurate despite fluctuating exchange rates.

#### Acceptance Criteria
1. WHEN creating or editing an order THEN the system SHALL allow the user to select the order's specific currency (from the supported list or custom inputs).
2. WHEN an order is saved THEN the system SHALL write both the selected currency code and its current exchange rate relative to USD (value defined as `1 USD = [Rate] [Currency]`, e.g., `26000` for VND) into the database row for that order.
3. WHEN reading or calculating order prices THEN the system SHALL maintain the database-saved exchange rate for that order to prevent subsequent rate updates from altering historical order amounts.

### Requirement 3: Exchange Rate Polling (Online & Offline)
**User Story:** As a user, I want the application to automatically retrieve current exchange rates online and fall back to local defaults when offline, so that conversions are always accurate.

#### Acceptance Criteria
1. WHEN the application has an active internet connection THEN the system SHALL query the public api `https://open.er-api.com/v6/latest/USD` to poll the latest exchange rates relative to USD.
2. WHEN the application is offline THEN the system SHALL fall back to the last successfully polled rates stored in local storage, or to the developer's default 2026 conversion rates if no polled rates exist.
3. WHEN the exchange rate api is queried AND a custom currency is used THEN the system SHALL allow the user to manually input the custom currency's rate relative to USD if not present in the polled data.

### Requirement 4: Conversions on Default Currency Switch
**User Story:** As a user changing my primary reporting currency, I want to choose whether to convert existing orders to the new currency, so that my reporting statistics remain consistent.

#### Acceptance Criteria
1. WHEN the user changes the Default Currency in the settings panel THEN the system SHALL display a dialog prompt with two conversion options.
2. WHEN the user selects "Option A: Convert All" THEN the system SHALL convert all stored order amounts (including custom currencies) and update their database values to match the new default currency.
3. WHEN the user selects "Option B: Convert Non-Custom Only" THEN the system SHALL convert only non-custom currency orders to the new default currency while leaving custom currency orders intact.

### Requirement 5: Dual-Price Display
**User Story:** As a user managing a project with multi-currency orders, I want to see both the original order price and the converted default currency price, so that I can track expenditures clearly.

#### Acceptance Criteria
1. IF an order's currency differs from the app's default currency THEN the system SHALL format and display all impacted prices on screens, lists, and forms showing both currencies separated by a pipe (`|`) (e.g. `10 $ | 254k đ`).
2. WHEN calculating the total project budget usage THEN the system SHALL dynamically convert all order subtotals to the default currency using the order's stored exchange rate and sum them up.
