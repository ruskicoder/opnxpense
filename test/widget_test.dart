import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/utils/currency_formatter.dart';
import 'package:smartcart/utils/app_format.dart';
import 'package:smartcart/main.dart';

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

    test('formatWithCodeAndSymbol formats correctly', () {
      expect(AppFormat.formatWithCodeAndSymbol(100.0, 'USD', '\$'), '\$100.00');
      expect(AppFormat.formatWithCodeAndSymbol(50000.0, 'VND', 'đ'), '50.000\u00a0đ');
    });

    test('formatDual displays dual currencies when different', () {
      // 10 USD at rate 1.0 (with default reporting currency VND at 25400)
      expect(
        AppFormat.formatDual(10.0, 'USD', 1.0), 
        '\$10.00 | 254.000\u00a0đ'
      );
    });

    test('formatDualCompact displays dual currencies compactly', () {
      expect(
        AppFormat.formatDualCompact(10.0, 'USD', 1.0), 
        '\$10.00 | 254K đ'
      );
    });
  });

  group('parseLocale Tests', () {
    test('maps kp to ko_KP', () {
      expect(parseLocale('kp'), const Locale('ko', 'KP'));
    });
    test('maps zh_CN and zh_TW correctly', () {
      expect(parseLocale('zh_CN'), const Locale('zh', 'CN'));
      expect(parseLocale('zh_TW'), const Locale('zh', 'TW'));
    });
    test('maps vi and en correctly', () {
      expect(parseLocale('vi'), const Locale('vi'));
      expect(parseLocale('en'), const Locale('en'));
    });
  });
}
