import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'currency_service.dart';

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
  Map<String, double> get exchangeRates => _exchangeRates;

  // Pre-defined static UoM maps
  static const List<String> _metricUnits = ['m', 'cm', 'mm', 'km', 'kg', 'g', 'l', 'ml', 'm²', 'm³'];
  static const List<String> _imperialUnits = ['inch', 'ft', 'yd', 'mi', 'lb', 'oz', 'gal', 'qt', 'pt', 'sq ft'];

  static const Map<String, List<String>> _regionalUnits = {
    'vi': ['Cái', 'Hộp', 'Cuộn', 'Tấm', 'Thanh', 'Bao', 'Chiếc', 'Lon', 'Chai', 'Thùng', 'Gói'],
    'en': ['pcs', 'box', 'roll', 'sheet', 'bar', 'bag', 'can', 'bottle', 'case', 'pack'],
    'ru': ['шт', 'кор', 'рул', 'лист', 'упак', 'бан', 'бут', 'пачка'],
    'zh_CN': ['个', '盒', '卷', '张', '条', '包', '件', '罐', '瓶', '箱'],
    'zh_TW': ['個', '盒', '卷', '張', '條', '包', '件', '罐', '瓶', '箱'],
    'kp': ['개', '갑', '권', '장', '대', '포', '병', '통'],
  };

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
    
    // Deduplicate and return
    return combined.toSet().toList();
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
