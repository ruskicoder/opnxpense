# External Research & UI Best Practices for Unit of Measure Management

| Source Citation | Authoritative Focus | Key Standard / Pattern Verified |
|---|---|---|
| Material Design 3 Guidelines: Expansion Panels & Accordions | Information Hierarchy & Progressive Disclosure | When management settings involve large option sets, grouping by category inside expandable containers (`ExpansionTile` / `ExpansionPanel`) reduces cognitive load and allows instant visual inspection of group contents. |
| Flutter API: `ExpansionTile` & `Chip` / `Badge` | State Persistence & Badge Summary | Using `ExpansionTile` with header badges (e.g., unit count chip or toggle switch) + child chip grid allows users to view, search, and enable/disable full measurement packages effortlessly. |
| UN/ECE Recommendation No. 20 (Codes for Units of Measure Used in International Trade) | Comprehensive Multi-Locale Trade Units | Standard commercial applications require comprehensive coverage across general trade (pcs, box, set, pair, carton, pallet, lot, pack, roll, sheet), weight/volume (kg, g, ton, mg, L, mL, m³, gal, oz, lb), dimension/area (m, cm, mm, km, m², sq ft, acre, yd, ft, in), time/service (hr, day, month, yr, trip, job, service), and technical/energy (kWh, W, GB, MB, bar, psi, °C, °F). |

---

## Technical Insights for UI/UX Design

1. **Expandable Accordion Folders**:
   - Instead of plain checkboxes, wrap each regional UoM package (`Tiếng Việt`, `English`, `Русский`, `简体中文`, `繁體中文`, `한국어 / 조선말`, `Metric System`, `Imperial System`) in an `ExpansionTile`.
   - The tile header displays:
     - Package Title (e.g. `Tiếng Việt (16 đơn vị)` / `Metric System (10 units)`).
     - Master Toggle Switch or Checkbox to enable/disable the entire package.
     - Subtitle showing active unit count (e.g. `16 units active`).
2. **Interactive Unit Chip Grid**:
   - Inside the expanded folder, render the included units as a wrap list of `Chip` / `FilterChip` / `RawChip` widgets.
   - Allows users to preview all included units, and optionally toggle individual units on/off within a package.
