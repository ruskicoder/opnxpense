# Security, Safety, and Code-Quality Notes

## 1. Financial Integrity & Audit Risks (Severity: HIGH)
- **Problem**: Inconsistent currency conversion logic across orders, expenses, and payments leads to distorted accounting records, corrupt totals, and inaccurate financial audit trails.
- **Risk**: In a commercial procurement or business expense tracking environment, recording a payment in VND against a USD order without conversion can result in reporting an order as fully settled when only ~0.004% of the actual balance was paid.
- **Remediation**: Implement mandatory currency normalization across all financial aggregations and payment status recalculations.

## 2. Hardcoded Magic Numbers in Serializers (Severity: MEDIUM)
- **Problem**: `Order.fromJson` (line 460) hardcodes `exchangeRate: (json['exchangeRate'] as num?)?.toDouble() ?? 25400.0`.
- **Risk**: If a user imports JSON containing USD or EUR orders where `exchangeRate` key is omitted, the model silently assigns an exchange rate of `25400.0`, resulting in severe calculation distortion (25,400x off).
- **Remediation**: Replace static magic numbers with dynamic fallback lookup via `appConfig.getRate(json['currency'] ?? 'VND')`.

## 3. Floating-Point Precision Accumulation (Severity: LOW-MEDIUM)
- **Problem**: Repeated multiplication and division operations on `double` values (e.g. `unitPrice * rateRatio`) can accumulate IEEE 754 precision artifacts (e.g., `$10.000000000000002`).
- **Remediation**: Add standard currency rounding helper functions (`AppFormat.roundMonetaryValue(amount, currency)`) to ensure converted values match real-world minor unit decimal precision.
