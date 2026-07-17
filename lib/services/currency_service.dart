import 'dart:convert';
import 'package:http/http.dart' as http;

class CurrencyService {
  static final CurrencyService _instance = CurrencyService._internal();
  factory CurrencyService() => _instance;
  CurrencyService._internal();

  static const String _apiUrl = 'https://open.er-api.com/v6/latest/USD';

  // Hardcoded default exchange rates up to 2026 (1 USD = [Rate] [Currency])
  static const Map<String, double> defaultRates = {
    'USD': 1.0,
    'EUR': 0.92,
    'GBP': 0.78,
    'CAD': 1.36,
    'AUD': 1.50,
    'CHF': 0.89,
    'NZD': 1.63,
    'VND': 25400.0,
    'CNY': 7.25,
    'HKD': 7.80,
    'TWD': 32.30,
    'KPW': 900.0,
    'RUB': 88.0,
    'PRB': 15.0,
  };

  // Static preset currency symbols mapping
  static const Map<String, String> currencySymbols = {
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'CAD': 'CA\$',
    'AUD': 'A\$',
    'CHF': 'CHF',
    'NZD': 'NZ\$',
    'VND': 'đ',
    'CNY': '¥',
    'HKD': 'HK\$',
    'TWD': 'NT\$',
    'KPW': '₩',
    'RUB': '₽',
    'PRB': 'р.',
  };

  Future<Map<String, double>> fetchLatestRates() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl)).timeout(
        const Duration(seconds: 8),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final ratesData = data['rates'] as Map<String, dynamic>?;
        if (ratesData != null) {
          final Map<String, double> parsedRates = {};
          ratesData.forEach((key, value) {
            if (value is num) {
              parsedRates[key] = value.toDouble();
            }
          });
          
          // Ensure all predefined currencies exist, even if missing from API
          defaultRates.forEach((key, val) {
            parsedRates.putIfAbsent(key, () => val);
          });
          return parsedRates;
        }
      }
    } catch (e) {
      // Fail silently and return empty map so caller triggers fallback
    }
    return {};
  }
}
