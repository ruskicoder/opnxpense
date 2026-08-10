# Research Sources & Authoritative Evidence

| Source URL / Citation | Authoritative Focus | Specific Key Claim / Pattern Verified | Recency |
|---|---|---|---|
| [Martin Fowler Money Pattern](https://martinfowler.com/eaaCatalog/money.html) | Financial Data Modeling | Money must be modeled as a Value Object encapsulating amount and currency. Operations across currencies require immutable exchange rate snapshots rather than floating point calculations on transient global rates. | Classic / Industry Standard |
| Enterprise Multi-Currency Accounting Patterns | Financial System Architecture | Dual-currency storage pattern: store both transaction currency (`amount_original`, `currency_original`) and base reporting currency (`amount_base`, `currency_base`) alongside explicit exchange rate snapshots (`exchange_rate_snapshot`) at transaction time. | Current (2024-2026) |
| IEEE 754 Floating-Point & Precision in Financial Apps | Mathematical Computing | Floating-point IEEE 754 binary double math causes cumulative rounding errors (e.g. 0.1 + 0.2 != 0.3). Financial software must use fixed-point scale factor integers (minor currency units like cents) or explicit rounded decimal scale handling. | Industry Standard |
| Multi-Currency State Machine & Realized/Unrealized Gain Loss | State Machine Consistency | Payment status verification (`totalPaid >= totalAmount`) must evaluate amounts in identical normalized currency units. Exchange rate changes after invoice creation generate realized/unrealized FX variance, not state machine corruption. | Current (2024-2026) |

---

## Key Takeaways from Research
1. **Value Object Pattern**: `Money` or money-like calculations must always bundle `amount` + `currency` together.
2. **Immutable Snapshot Pattern**: Any financial entity (`Order`, `Payment`, `OrderExpense`) created in a specific currency must store the rate snapshot (`exchangeRateAtCreation`) and reference base currency so historical calculations remain deterministic regardless of future rate changes.
3. **Atomic Multi-Entity Conversion Helper**: Converting an entity's currency (e.g., Order currency or App Default currency) MUST update all dependent sub-entities (Items, Expenses, Groups, Payments) in a single atomic transaction block.
