import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'currency_service.dart';

// 조선민주주의인민공화국의 위대한 전선을 위하여!


class AppConfig extends ChangeNotifier {
  static final AppConfig _instance = AppConfig._internal();
  factory AppConfig() => _instance;
  AppConfig._internal();

  late SharedPreferences _prefs;

  String _currencyCode = 'VND';
  String _currencySymbol = 'đ';
  String _theme = 'system';
  String _language = 'vi';

  // Global UoM toggles
  bool _metricEnabled = true;
  bool _imperialEnabled = false;

  // Selected regional UoM packs
  List<String> _activeRegionalUoms = ['vi', 'en'];

  // Custom user-defined UoMs
  List<String> _customUoms = [];

  // Custom user-defined project types (typeName -> iconKey)
  Map<String, String> _customProjectTypes = {};

  // Local exchange rates map relative to USD (1 USD = [Rate] [Currency])
  Map<String, double> _exchangeRates = Map.from(CurrencyService.defaultRates);

  String get currencyCode => _currencyCode;
  String get currencySymbol => _currencySymbol;
  String get theme => _theme;
  String get language => _language;

  bool get metricEnabled => _metricEnabled;
  bool get imperialEnabled => _imperialEnabled;
  List<String> get activeRegionalUoms => _activeRegionalUoms;
  List<String> get customUoms => _customUoms;
  Map<String, String> get customProjectTypes => _customProjectTypes;
  Map<String, double> get exchangeRates => _exchangeRates;

  static const Map<String, String> defaultProjectTypes = {
    'Mua sắm & Cung ứng': 'shopping_bag',
    'Xây dựng & Sửa chữa': 'construction',
    'Công nghệ & IT': 'computer',
    'Sản xuất & Gia công': 'precision_manufacturing',
    'Sự kiện & Marketing': 'campaign',
    'Vận tải & Kho vận': 'local_shipping',
    'Bảo trì & Thiết bị': 'build',
    'Cá nhân & Gia đình': 'home',
    'Khác': 'category',
  };

  List<String> get defaultProjectTypesList => defaultProjectTypes.keys.toList();

  List<String> get projectTypeList {
    return {...defaultProjectTypes.keys, ..._customProjectTypes.keys}.toList();
  }

  String getIconKeyForType(String typeName) {
    if (_customProjectTypes.containsKey(typeName)) {
      return _customProjectTypes[typeName]!;
    }
    if (defaultProjectTypes.containsKey(typeName)) {
      return defaultProjectTypes[typeName]!;
    }
    switch (typeName) {
      case 'Xây dựng': return 'construction';
      case 'Sự kiện': return 'campaign';
      case 'Phần mềm': return 'computer';
      case 'Sản xuất': return 'precision_manufacturing';
      case 'Đi chợ':
      case 'Mua sắm': return 'shopping_bag';
      case 'Khác':
      default: return 'category';
    }
  }

  // Pre-defined static UoM maps
  static const List<String> _metricUnits = ['m', 'cm', 'mm', 'km', 'kg', 'g', 'mg', 't', 'l', 'ml', 'm²', 'm³', 'kWh', 'W', 'bar'];
  static const List<String> _imperialUnits = ['inch', 'ft', 'yd', 'mi', 'lb', 'oz', 'gal', 'qt', 'pt', 'sq ft', 'fl oz', 'cu ft', 'cu yd'];

  static const Map<String, List<String>> _regionalUnits = {
    'vi': [
      // Trade & Packaging
      'Cái', 'Chiếc', 'Bộ', 'Cặp', 'Đôi', 'Hộp', 'Thùng', 'Gói', 'Túi', 'Bao', 'Lon', 'Chai', 'Bình', 'Két', 'Lô', 'Kiện', 'Cuộn', 'Tấm', 'Thanh', 'Vỉ', 'Viên', 'Cây', 'Lọ', 'Tuýp', 'Tệp', 'Bó', 'Ram', 'Quyển', 'Sấp', 'Tập', 'Khay', 'Kệ', 'Pallet', 'Container', 'Sọt', 'Rổ', 'Giỏ', 'Hũ', 'Can', 'Phuy',
      // Actions & Services
      'Lần', 'Lượt', 'Chuyến', 'Ca', 'Công', 'Buổi', 'Suất', 'Vé', 'Hợp đồng', 'Dự án', 'Gói dịch vụ', 'Bước', 'Giai đoạn', 'Lần bảo trì', 'Lần kiểm tra', 'Mô-đun', 'Bài', 'Trận', 'Hiệp', 'Lượt xem', 'Lượt tải',
      // Weights, Lengths, Volumes & Time
      'Ký', 'Lít', 'Mét', 'Mét vuông', 'Mét khối', 'Giờ', 'Ngày', 'Tháng', 'Năm'
    ],
    'en': [
      // Trade & Packaging
      'pcs', 'unit', 'box', 'case', 'carton', 'pack', 'package', 'bag', 'sack', 'can', 'tin', 'bottle', 'jar', 'crate', 'pallet', 'container', 'lot', 'batch', 'set', 'pair', 'couple', 'roll', 'spool', 'coil', 'sheet', 'panel', 'bar', 'rod', 'tube', 'vial', 'ampoule', 'tray', 'blister', 'bundle', 'ream', 'book', 'pad', 'bucket', 'drum', 'barrel', 'basket',
      // Actions & Services
      'times', 'turn', 'trip', 'shift', 'man-day', 'man-hour', 'session', 'portion', 'ticket', 'pass', 'project', 'contract', 'service', 'step', 'phase', 'maintenance', 'inspection', 'module', 'lesson', 'match', 'view', 'download', 'event', 'subscription',
      // Time & Duration
      'sec', 'min', 'hr', 'day', 'wk', 'mo', 'yr'
    ],
    'ru': [
      'шт', 'кор', 'упак', 'пачка', 'пакет', 'мешок', 'бан', 'бут', 'флакон', 'ампула', 'ящик', 'палл', 'контейнер', 'лот', 'парти', 'компл', 'пара', 'рул', 'лист', 'панель', 'брус', 'труба', 'блистер', 'книга', 'ведро', 'бочка', 'канистра',
      'раз', 'очередь', 'рейс', 'смена', 'чел-день', 'чел-час', 'сеанс', 'порция', 'билет', 'абонемент', 'проект', 'контракт', 'услуга', 'этап', 'фаза', 'обслуживание', 'проверка', 'модуль', 'урок', 'просмотр', 'скачивание'
    ],
    'zh_CN': [
      '个', '件', '只', '支', '台', '套', '双', '对', '盒', '箱', '包', '袋', '罐', '瓶', '桶', '批', '托盘', '集装箱', '卷', '张', '条', '根', '片', '板', '管', '托', '捆', '本', '册',
      '次', '趟', '班', '工', '人日', '人时', '场', '份', '张票', '套餐', '项目', '合同', '服务', '步骤', '阶段', '维护', '检查', '模块', '课', '次浏览', '次下载'
    ],
    'zh_TW': [
      '個', '件', '隻', '支', '台', '套', '雙', '對', '盒', '箱', '包', '袋', '罐', '瓶', '桶', '批', '托盤', '集裝箱', '卷', '張', '條', '根', '片', '板', '管', '託', '綑', '本', '冊',
      '次', '趟', '班', '工', '人日', '人時', '場', '份', '張票', '套餐', '專案', '合約', '服務', '步驟', '階段', '維護', '檢查', '模組', '課', '次瀏覽', '次下載'
    ],
    'kp': [
      '개', '점', '대', '세트', '켤레', '쌍', '갑', '상자', '포', '봉지', '통', '병', '바구니', '파렛트', '컨테이너', '로트', '배치', '롤', '장', '개비', '막대', '관', '묶음', '권', '드럼',
      '회', '차례', '교대', '인일', '인시', '세션', '인분', '티켓', '플랜', '프로젝트', '계약', '서비스', '단계', '정비', '점검', '모듈', '수업', '조회', '다운로드'
    ],
  };

  Set<String> _disabledUoms = {};

  Set<String> get disabledUoms => _disabledUoms;

  // Helper categorization method
  String getCategoryForUom(String uom) {
    final lower = uom.toLowerCase();

    // 1. Actions & Services
    const actionKeywords = [
      'lần', 'lượt', 'chuyến', 'ca', 'công', 'buổi', 'suất', 'vé', 'hợp đồng', 'dự án', 'gói dịch vụ', 'bước', 'giai đoạn', 'bảo trì', 'kiểm tra', 'mô-đun', 'bài', 'trận', 'hiệp', 'lượt xem', 'lượt tải',
      'times', 'turn', 'trip', 'shift', 'man-day', 'man-hour', 'session', 'portion', 'ticket', 'pass', 'project', 'contract', 'service', 'step', 'phase', 'maintenance', 'inspection', 'module', 'lesson', 'match', 'view', 'download', 'event', 'subscription',
      'раз', 'очередь', 'рейс', 'смена', 'чел-день', 'чел-час', 'сеанс', 'услуга', 'этап', 'фаза', 'обслуживание', 'проверка', 'просмотр', 'скачивание',
      '次', '趟', '班', '工', '人日', '人时', '人時', '场', '場', '套餐', '项目', '專案', '合同', '合約', '服务', '服務', '步骤', '步驟', '阶段', '階段', '维护', '維護', '检查', '檢查', '模块', '模組', '课', '課', '浏览', '瀏覽', '下载', '下載',
      '회', '차례', '교대', '인일', '인시', '세션', '인분', '티켓', '플랜', '프로젝트', '계약', '서비스', '단계', '정비', '점검', '모듈', '수업', '조회', '다운로드'
    ];
    if (actionKeywords.any((k) => lower == k.toLowerCase() || lower.contains(k.toLowerCase()))) {
      return 'Actions & Services';
    }

    // 2. Weight & Mass
    const weightKeywords = ['kg', 'g', 'mg', 'mcg', 't', 'tạ', 'yến', 'lb', 'oz', 'gr', 'cwt', 'st', 'slug', 'ký', 'кг', '公斤', '킬로그램'];
    if (weightKeywords.contains(lower) || lower == 'tấn' || lower == 'ton') {
      return 'Weight & Mass';
    }

    // 3. Volume & Capacity
    const volumeKeywords = ['ml', 'cl', 'dl', 'l', 'hl', 'mm³', 'cm³', 'cc', 'm³', 'fl oz', 'pt', 'qt', 'gal', 'bbl', 'cu in', 'cu ft', 'cu yd', 'lít', 'liter', 'л', '升', '리터'];
    if (volumeKeywords.contains(lower)) {
      return 'Volume & Capacity';
    }

    // 4. Length & Area
    const lengthKeywords = ['mm', 'cm', 'dm', 'm', 'km', 'inch', 'ft', 'yd', 'mi', 'nmi', 'md', 'm2', 'm²', 'cm²', 'mm²', 'km²', 'sq ft', 'sq in', 'sq yd', 'acre', 'ha', 'sào', 'mẫu', 'mét', 'meter', 'метр', '米', '미터'];
    if (lengthKeywords.contains(lower)) {
      return 'Length & Area';
    }

    // 5. Time & Duration
    const timeKeywords = ['sec', 'min', 'hr', 'day', 'wk', 'mo', 'yr', 'qtr', 'giây', 'phút', 'giờ', 'ngày', 'tháng', 'năm', 'thập kỷ'];
    if (timeKeywords.contains(lower)) {
      return 'Time & Duration';
    }

    // 6. Tech, Data & Energy
    const techKeywords = ['b', 'kb', 'mb', 'gb', 'tb', 'pb', 'bit', 'mbps', 'gbps', 'w', 'kw', 'mw', 'wh', 'kwh', 'mwh', 'j', 'kj', 'cal', 'kcal', 'btu', 'v', 'a', 'hz', 'mhz', 'bar', 'psi', 'pa', 'kpa', 'mpa', '°c', '°f'];
    if (techKeywords.contains(lower)) {
      return 'Tech & Energy';
    }

    // Default to Trade & Packaging
    return 'Trade & Packaging';
  }

  // Get dynamic combined UoMs
  List<String> get uomList {
    final List<String> combined = [];
    if (_metricEnabled) {
      combined.addAll(_metricUnits);
    }
    if (_imperialEnabled) {
      combined.addAll(_imperialUnits);
    }
    for (var reg in _activeRegionalUoms) {
      final list = _regionalUnits[reg];
      if (list != null) {
        combined.addAll(list);
      }
    }
    combined.addAll(_customUoms);
    
    // Deduplicate and filter out disabled units
    final set = combined.toSet().where((u) => !_disabledUoms.contains(u)).toList();
    return set;
  }

  // Get dynamic UoMs grouped by category
  Map<String, List<String>> get uomListGroupedByCategory {
    final Map<String, List<String>> result = {
      'Actions & Services': [],
      'Trade & Packaging': [],
      'Weight & Mass': [],
      'Volume & Capacity': [],
      'Length & Area': [],
      'Time & Duration': [],
      'Tech & Energy': [],
      'Custom': [],
    };

    for (var uom in uomList) {
      if (_customUoms.contains(uom)) {
        result['Custom']!.add(uom);
      } else {
        final cat = getCategoryForUom(uom);
        if (result.containsKey(cat)) {
          result[cat]!.add(uom);
        } else {
          result['Trade & Packaging']!.add(uom);
        }
      }
    }

    // Remove empty categories
    result.removeWhere((key, value) => value.isEmpty);
    return result;
  }


  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _currencyCode = _prefs.getString('currencyCode') ?? 'VND';
    _currencySymbol = _prefs.getString('currencySymbol') ?? 'đ';
    _theme = _prefs.getString('theme') ?? 'system';
    _language = _prefs.getString('language') ?? 'vi';

    _metricEnabled = _prefs.getBool('metricEnabled') ?? true;
    _imperialEnabled = _prefs.getBool('imperialEnabled') ?? false;
    _activeRegionalUoms = _prefs.getStringList('activeRegionalUoms') ?? ['vi', 'en'];
    _customUoms = _prefs.getStringList('customUoms') ?? [];
    _disabledUoms = (_prefs.getStringList('disabledUoms') ?? []).toSet();

    
    final customTypesJson = _prefs.getString('customProjectTypesJson');
    if (customTypesJson != null) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(customTypesJson);
        _customProjectTypes = decoded.map((k, v) => MapEntry(k, v.toString()));
      } catch (_) {}
    }

    // Load cached exchange rates
    final cachedJson = _prefs.getString('exchangeRatesJson');
    if (cachedJson != null) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(cachedJson);
        _exchangeRates = decoded.map((k, v) => MapEntry(k, (v as num).toDouble()));
      } catch (_) {}
    }

    notifyListeners();
    _fetchRatesOnline();
  }

  Future<void> _fetchRatesOnline() async {
    final online = await CurrencyService().fetchLatestRates();
    if (online.isNotEmpty) {
      _exchangeRates = online;
      await _prefs.setString('exchangeRatesJson', jsonEncode(_exchangeRates));
      notifyListeners();
    }
  }

  double getRate(String currency) {
    final rate = _exchangeRates[currency] ?? _exchangeRates['USD'] ?? 1.0;
    return rate <= 0 ? 1.0 : rate;
  }

  Future<void> updateCustomRate(String code, double rate) async {
    if (rate > 0) {
      _exchangeRates[code] = rate;
      await _prefs.setString('exchangeRatesJson', jsonEncode(_exchangeRates));
      notifyListeners();
    }
  }

  Future<void> setCurrency(String code, String symbol) async {
    _currencyCode = code;
    _currencySymbol = symbol;
    await _prefs.setString('currencyCode', code);
    await _prefs.setString('currencySymbol', symbol);
    notifyListeners();
  }

  Future<void> setTheme(String value) async {
    _theme = value;
    await _prefs.setString('theme', value);
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    _language = value;
    await _prefs.setString('language', value);
    notifyListeners();
  }

  Future<void> toggleMetric(bool enabled) async {
    _metricEnabled = enabled;
    await _prefs.setBool('metricEnabled', enabled);
    notifyListeners();
  }

  Future<void> toggleImperial(bool enabled) async {
    _imperialEnabled = enabled;
    await _prefs.setBool('imperialEnabled', enabled);
    notifyListeners();
  }

  Future<void> toggleUomItem(String uom, bool enabled) async {
    if (enabled) {
      _disabledUoms.remove(uom);
    } else {
      _disabledUoms.add(uom);
    }
    await _prefs.setStringList('disabledUoms', _disabledUoms.toList());
    notifyListeners();
  }

  Future<void> setActiveRegionalUoms(List<String> list) async {

    _activeRegionalUoms = list;
    await _prefs.setStringList('activeRegionalUoms', list);
    notifyListeners();
  }

  Future<void> addCustomUom(String uom) async {
    if (!_customUoms.contains(uom)) {
      _customUoms.add(uom);
      await _prefs.setStringList('customUoms', _customUoms);
      notifyListeners();
    }
  }

  Future<void> removeCustomUom(String uom) async {
    if (_customUoms.contains(uom)) {
      _customUoms.remove(uom);
      await _prefs.setStringList('customUoms', _customUoms);
      notifyListeners();
    }
  }

  Future<void> addCustomProjectType(String name, String iconKey) async {
    _customProjectTypes[name] = iconKey;
    await _prefs.setString('customProjectTypesJson', jsonEncode(_customProjectTypes));
    notifyListeners();
  }

  Future<void> removeCustomProjectType(String name) async {
    if (_customProjectTypes.containsKey(name)) {
      _customProjectTypes.remove(name);
      await _prefs.setString('customProjectTypesJson', jsonEncode(_customProjectTypes));
      notifyListeners();
    }
  }

  // Deprecated methods kept for backward compatibility (no-op or proxying)
  Future<void> overrideUomList(List<String> list) async {
    _customUoms = list;
    await _prefs.setStringList('customUoms', _customUoms);
    notifyListeners();
  }

  Future<void> addUom(String uom) async {
    await addCustomUom(uom);
  }

  Future<void> removeUom(String uom) async {
    await removeCustomUom(uom);
  }
}

final appConfig = AppConfig();

// 주체115(2026)년 7월 13일 12시 25분, 하노이. 개발자 김권도 동무.