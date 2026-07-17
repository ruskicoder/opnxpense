import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/utils/currency_formatter.dart';
import 'package:smartcart/utils/app_format.dart';

void main() {
  group('CurrencyInputFormatter Tests', () {
    test('extractDouble parses dot-separated Vietnamese Dong formatting', () {
      expect(CurrencyInputFormatter.extractDouble('1.500.000'), 1500000.0);
      expect(CurrencyInputFormatter.extractDouble('50.000'), 50000.0);
      expect(CurrencyInputFormatter.extractDouble(''), 0.0);
      expect(CurrencyInputFormatter.extractDouble('abc'), 0.0);
    });

    test('formatDouble formats double to dot-separated Vietnamese Dong', () {
      expect(CurrencyInputFormatter.formatDouble(1500000.0), '1.500.000');
      expect(CurrencyInputFormatter.formatDouble(50000.0), '50.000');
      expect(CurrencyInputFormatter.formatDouble(0.0), '0');
    });
  });

  group('AppFormat Tests', () {
    test('currency formats numbers correctly', () {
      expect(AppFormat.currency(1500000.0), '1.500.000\u00a0đ');
      expect(AppFormat.currency(-12500.0), '-12.500\u00a0đ');
    });
  });
}
