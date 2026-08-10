# Comparison of Candidate Architectural Approaches

## Candidate Approaches Overview

| Metric / Dimension | Approach 1: Categorized Accordion Management with Category-Grouped Item Dropdowns & Schema Metadata *(RECOMMENDED)* | Approach 2: Flat List View with Tag Headers | Approach 3: Un-categorized Accordion View |
|---|---|---|---|
| **Resolves Abstract Checkboxes?** | **Yes** (inline `ExpansionTile` accordions reveal unit lists per category and locale) | Partial | Yes |
| **Expands UoM Volume?** | **Yes** (ALL trade, volume, weight, length, area, time, & technical UoMs across 6 locales) | Yes | Yes |
| **Category-Grouped Item Menus?** | **Yes** (Item form dropdowns display UoMs grouped by category headers: Weight, Volume, Trade, etc.) | No | No |
| **Database Schema Attribute?** | **Yes** (Persists `uomCategory` attribute in local DB & `SharedPreferences`) | No | No |
| **Granular Unit Control?** | **Yes** (Master toggle per category/locale + individual unit toggles via `FilterChip`s) | No | No |
| **Implementation Risk** | Low | Low | Low |
| **Effort** | Medium (Clean, modular model & UI enhancement) | Low-Medium | Low-Medium |

---

## Detailed Evaluation of Recommended Approach 1

### Approach 1: Categorized Accordion Management with Category-Grouped Item Dropdowns & Schema Metadata *(RECOMMENDED)*
- **Data Model & Schema**:
  - Introduce `UomItem(code, category, locale, isCustom, enabled)` in `app_config.dart`.
  - Persist category associations in `SharedPreferences` (`uomCategoriesJson`) and SQLite (`db.saveSetting('unitsList')`).
- **Comprehensive Unit Libraries**:
  - Include ALL physical units categorized under 8 standardized domains:
    1. **Weight & Mass**: `kg`, `g`, `mg`, `t` (tấn/ton), `lb`, `oz`, `ký`, `кг`, `公斤`, `킬로그램`
    2. **Volume & Capacity**: `l`, `ml`, `m³`, `gal`, `qt`, `pt`, `lít`, `liter`, `л`, `升`, `리터`
    3. **Length & Dimension**: `m`, `cm`, `mm`, `km`, `inch`, `ft`, `yd`, `mi`, `mét`, `meter`, `метр`, `米`, `미터`
    4. **Area & Land**: `m²`, `sq ft`, `acre`, `ha`
    5. **Trade & Count**: `pcs`, `box`, `set`, `pair`, `roll`, `sheet`, `bag`, `can`, `bottle`, `case`, `pack`, `lot`, `crate`, `jar`, `carton`, `pallet`, `bundle`, `spool`, `Cái`, `Hộp`, `Cuộn`, `Tấm`, `Thanh`, `Bao`, `Chiếc`, `Lon`, `Chai`, `Thùng`, `Gói`, `Bộ`, `Cặp`, `Lô`, `Bình`, `Két`, `Miếng`, `шт`, `кор`, `рул`, `лист`, `упак`, `бан`, `бут`, `пачка`, `компл`, `пара`, `палл`, `ящик`, `个`, `盒`, `卷`, `张`, `条`, `包`, `件`, `罐`, `瓶`, `箱`, `套`, `双`, `批`, `桶`, `块`, `개`, `갑`, `권`, `장`, `대`, `포`, `병`, `통`, `세트`, `켤레`, `상자`, `묶음`
    6. **Time & Service**: `hr` (`giờ`), `day` (`ngày`), `month` (`tháng`), `yr` (`năm`), `trip` (`chuyến`), `service` (`dịch vụ`), `job`, `час`, `день`, `мес`, `趟`, `小时`, `天`, `月`, `시간`, `일`, `월`
    7. **Technical & Energy**: `kWh`, `W`, `kW`, `bar`, `psi`, `GB`, `MB`, `°C`, `°F`
    8. **Custom Units**: User-created custom units with category tagging.
- **Management UI (`unit_management_screen.dart`)**:
  - `ExpansionTile` accordions for each Category and Regional Set.
  - Header displays: Category Title + Unit Count Badge + Master Toggle Switch.
  - Body displays: Interactive `FilterChip` wrap grid for toggling individual units on/off.
- **Item Form Dropdowns (`CreateItemScreen`, `EditItemScreen`, `CreateItemList`)**:
  - `Autocomplete` / `DropdownButtonFormField` lists items categorized under subheaders (`--- WEIGHT ---`, `--- VOLUME ---`, `--- TRADE & COUNT ---`).
