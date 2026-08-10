# Recommended Implementation Plan — Master Business UoM Suite

## Comprehensive Feature Architecture

### 1. Master Business UoM Registry (`app_config.dart`)
- **Data Model**:
  ```dart
  class UomItem {
    final String code;
    final String category; // Actions & Services, Trade & Packaging, Weight, Volume, Length & Area, Time, Tech & Energy, Custom
    final String locale;   // vi, en, ru, zh_CN, zh_TW, kp, metric, imperial, custom
    final bool isCustom;
    final bool enabled;
  }
  ```
- Exhaustive registry encompassing all business actions (`lần`, `lượt`, `chuyến`, `ca`, `công`, `buổi`, `suất`, `vé`, `gói`, `dự án`, `times`, `turn`, `trip`, `shift`, `man-day`, `session`, `ticket`, `service`, `раз`, `рейс`, `смена`, `次`, `趟`, `班`, `工`, `회`, `차례`), trade packaging (`cái`, `chiếc`, `bộ`, `cặp`, `thùng`, `gói`, `hộp`, `pcs`, `box`, `case`, `set`, `pair`, `carton`, `lot`, `crate`, `pallet`, `шт`, `кор`, `упак`, `个`, `件`, `套`, `箱`, `개`, `세트`, `상자`), technical, weight, volume, length, area, time, data, energy, and custom units.

### 2. Accordion Category Management UI (`unit_management_screen.dart`)
- `ExpansionTile` accordions for each Category and Regional Package.
- Header: Category/Locale Name + Active Unit Count Badge (`24 active`) + Master Toggle Switch.
- Content: `Wrap` layout of `FilterChip` widgets allowing inline, granular ON/OFF toggling per unit.

### 3. Category-Grouped Item Menus (`create_item_screen.dart`, `edit_item_screen.dart`, `create_item_list.dart`)
- Item dropdown selectors display UoMs categorized under subheaders (`--- ACTIONS & SERVICES ---`, `--- TRADE & PACKAGING ---`, `--- WEIGHT ---`, `--- VOLUME ---`, `--- TECH & ENERGY ---`).

### 4. Database Schema Migration & Synchronization
- Upgrade `projectController.saveUomsToDb()` and `appConfig.init()` to load/save `unitsMetadataJson` in SQLite, ensuring backward compatibility with existing databases.
