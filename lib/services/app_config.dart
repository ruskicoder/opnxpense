import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppConfig extends ChangeNotifier {
  static final AppConfig _instance = AppConfig._internal();
  factory AppConfig() => _instance;
  AppConfig._internal();

  late SharedPreferences _prefs;

  String _currencyCode = 'VND';
  String _currencySymbol = 'đ';
  String _theme = 'system';
  String _language = 'vi';
  List<String> _uomList = [
    'Cái', 'Hộp', 'Kg', 'Mét', 'Lít', 'Cuộn', 'Tấm', 'Thanh', 'Bao', 'Chiếc'
  ];

  String get currencyCode => _currencyCode;
  String get currencySymbol => _currencySymbol;
  String get theme => _theme;
  String get language => _language;
  List<String> get uomList => _uomList;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _currencyCode = _prefs.getString('currencyCode') ?? 'VND';
    _currencySymbol = _prefs.getString('currencySymbol') ?? 'đ';
    _theme = _prefs.getString('theme') ?? 'system';
    _language = _prefs.getString('language') ?? 'vi';
    
    final storedUom = _prefs.getStringList('uomList');
    if (storedUom != null && storedUom.isNotEmpty) {
      _uomList = storedUom;
    }
    
    notifyListeners();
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

  Future<void> overrideUomList(List<String> list) async {
    _uomList = list;
    await _prefs.setStringList('uomList', _uomList);
    notifyListeners();
  }

  Future<void> addUom(String uom) async {
    if (!_uomList.contains(uom)) {
      _uomList.add(uom);
      await _prefs.setStringList('uomList', _uomList);
      notifyListeners();
    }
  }

  Future<void> removeUom(String uom) async {
    if (_uomList.contains(uom)) {
      _uomList.remove(uom);
      await _prefs.setStringList('uomList', _uomList);
      notifyListeners();
    }
  }
}

final appConfig = AppConfig();
