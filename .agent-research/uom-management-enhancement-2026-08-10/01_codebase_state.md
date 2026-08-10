# Codebase & Domain Analysis: Business Unit of Measurement (UoM) Master Taxonomy

## 1. Complete Business UoM Master Domain Taxonomy
The application will support an exhaustive, multi-industry business UoM taxonomy grouped into 8 primary categories across all 6 supported locales (`vi`, `en`, `ru`, `zh_CN`, `zh_TW`, `kp`) + Metric & Imperial global systems:

### Domain 1: Actions, Frequency, Events & Services (`hành_động_dịch_vụ`)
- **Tiếng Việt (`vi`)**: `lần` (lần dùng/làm), `lượt` (lượt đi/truy cập), `chuyến` (chuyến xe/hàng), `ca` (ca làm/máy), `công` (ngày công), `buổi` (buổi học/làm), `suất` (suất ăn/học), `vé`, `gói` (dịch vụ), `dự án`, `hợp đồng`, `lần dịch vụ`, `bước`, `giai đoạn`, `lần bảo trì`, `lần kiểm tra`, `mô-đun`, `bài`, `trận`, `hiệp`, `lượt xem`, `lượt tải`
- **English (`en`)**: `times` / `count`, `turn` / `round`, `trip` / `ride`, `shift`, `man-day` / `person-day`, `man-hour`, `session`, `portion` / `serving`, `ticket`, `pass`, `package` / `plan`, `project`, `contract`, `service`, `step`, `phase`, `maintenance`, `inspection`, `module`, `lesson`, `match`, `view`, `download`, `event`, `subscription`
- **Русский (`ru`)**: `раз`, `очередь` / `круг`, `рейс` / `поездка`, `смена`, `чел-день`, `чел-час`, `сеанс`, `порция`, `билет`, `абонемент`, `пакет`, `проект`, `контракт`, `услуга`, `этап`, `фаза`, `обслуживание`, `проверка`, `модуль`, `урок`, `просмотр`, `скачивание`
- **简体中文 (`zh_CN`)**: `次`, `趟`, `班`, `工`, `人日`, `人时`, `场`, `份`, `张` (票), `包` (套餐), `项目`, `合同`, `服务`, `步骤`, `阶段`, `维护`, `检查`, `模块`, `课`, `次浏览`, `次下载`
- **繁體中文 (`zh_TW`)**: `次`, `趟`, `班`, `工`, `人日`, `人時`, `場`, `份`, `張` (票), `包` (套餐), `專案`, `合約`, `服務`, `步驟`, `階段`, `維護`, `檢查`, `模組`, `課`, `次瀏覽`, `次下載`
- **한국어/조선말 (`kp`)**: `회` / `번`, `차례`, `회` (운행/출장), `교대`, `인일`, `인시`, `세션`, `인분`, `표` / `티켓`, `패키지`, `프로젝트`, `계약`, `서비스`, `단계`, `정비`, `점검`, `모듈`, `강`, `조회`, `다운로드`

### Domain 2: Trade, Count & Packaging (`đếm_đóng_gói`)
- **Tiếng Việt (`vi`)**: `cái`, `chiếc`, `bộ`, `cặp`, `đôi`, `hộp`, `thùng`, `gói`, `túi`, `bao`, `lon`, `chai`, `bình`, `két`, `lô`, `kiện`, `cuộn`, `tấm`, `thanh`, `vỉ`, `viên`, `cây`, `lọ`, `tuýp`, `tệp`, `bó`, `ram`, `quyển`, `sấp`, `tập`, `khay`, `kệ`, `pallet`, `container`, `bè`, `sọt`, `rổ`, `giỏ`, `hũ`, `can`, `phuy`
- **English (`en`)**: `pcs`, `unit`, `box`, `case`, `carton`, `pack`, `package`, `bag`, `sack`, `can`, `tin`, `bottle`, `jar`, `crate`, `pallet`, `container`, `lot`, `batch`, `set`, `pair`, `couple`, `roll`, `spool`, `coil`, `sheet`, `panel`, `bar`, `rod`, `tube`, `vial`, `ampoule`, `tray`, `blister`, `bundle`, `ream`, `book`, `pad`, `bucket`, `drum`, `barrel`, `basket`
- **Русский (`ru`)**: `шт`, `кор`, `упак`, `пачка`, `пакет`, `мешок`, `бан`, `бут`, `флакон`, `ампула`, `ящик`, `палл`, `контейнер`, `лот`, `парти`, `компл`, `пара`, `рул`, `лист`, `панель`, `брус`, `труба`, `блистер`, `книга`, `ведро`, `бочка`, `канистра`
- **简体中文 (`zh_CN`)**: `个`, `件`, `只`, `支`, `台`, `套`, `双`, `对`, `盒`, `箱`, `包`, `袋`, `罐`, `瓶`, `桶`, `批`, `托盘`, `集装箱`, `卷`, `张`, `条`, `根`, `片`, `板`, `管`, `托`, `捆`, `本`, `册`
- **繁體中文 (`zh_TW`)**: `個`, `件`, `隻`, `支`, `台`, `套`, `雙`, `對`, `盒`, `箱`, `包`, `袋`, `罐`, `瓶`, `桶`, `批`, `托盤`, `集裝箱`, `卷`, `張`, `條`, `根`, `片`, `板`, `管`, `托`, `捆`, `本`, `冊`
- **한국어/조선말 (`kp`)**: `개`, `점`, `대`, `세트`, `켤레`, `쌍`, `갑`, `상자`, `포`, `봉지`, `통`, `병`, `바구니`, `파렛트`, `컨테이너`, `로트`, `배치`, `롤`, `장`, `개비`, `막대`, `관`, `묶음`, `권`, `드럼`

### Domain 3: Weight & Mass (`trọng_lượng`)
- `g`, `kg`, `mg`, `mcg`, `t` (tấn / ton), `tạ`, `yến`, `dt`, `lb`, `oz`, `gr`, `cwt`, `st`, `slug`, `ký`, `кг`, `公斤`, `킬로그램`

### Domain 4: Volume & Capacity (`thể_tích`)
- `ml`, `cl`, `dl`, `l` (lít / liter), `hl`, `mm³`, `cm³` (cc), `m³`, `fl oz`, `pt`, `qt`, `gal`, `bbl` (thùng dầu / barrel), `cu in`, `cu ft`, `cu yd`, `л`, `升`, `리터`

### Domain 5: Length, Distance & Area (`chiều_dài_diện_tích`)
- **Chiều dài**: `mm`, `cm`, `dm`, `m` (mét), `km`, `inch`, `ft`, `yd`, `mi`, `nmi`, `md` / `m tới` (mét dài)
- **Diện tích**: `mm²`, `cm²`, `m²` (mét vuông), `km²`, `ha` (hectare), `sq in`, `sq ft`, `sq yd`, `acre`, `sào`, `mẫu`

### Domain 6: Time & Duration (`thời_gian`)
- `sec` (giây), `min` (phút), `hr` (giờ), `day` (ngày), `wk` (tuần), `mo` (tháng), `yr` (năm), `qtr` (quý), `decade`

### Domain 7: Tech, Data & Energy (`kỹ_thuật_năng_lượng`)
- **Dữ liệu**: `B`, `KB`, `MB`, `GB`, `TB`, `PB`, `bit`, `Mbps`, `Gbps`
- **Năng lượng**: `W`, `kW`, `MW`, `Wh`, `kWh` (ký điện), `MWh`, `J`, `kJ`, `cal`, `kcal`, `BTU`, `V`, `A`, `Hz`, `MHz`, `bar`, `psi`, `Pa`, `kPa`, `MPa`, `°C`, `°F`

### Domain 8: Custom & User Defined (`tùy_chỉnh`)
- User-created custom units with dynamic category association.

---

## 2. Database Schema & Persistence Enhancement
- **File Location**: [lib/controllers/project_controller.dart:L154](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/controllers/project_controller.dart#L154) & [lib/services/app_config.dart:L120](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/services/app_config.dart#L120)
- **Schema Update**:
  Persist a rich JSON map `{ "code": "lần", "category": "Actions & Services", "locale": "vi", "enabled": true }` into SQLite settings table key `unitsMetadataJson` and `SharedPreferences`.
