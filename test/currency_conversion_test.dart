import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/utils/app_format.dart';
import 'package:smartcart/models/project_models.dart';

void main() {

  TestWidgetsFlutterBinding.ensureInitialized();

  group('Currency Precision & Rounding Tests', () {
    test('AppFormat.roundMonetaryValue correctly rounds zero-decimal currencies', () {
      expect(AppFormat.roundMonetaryValue(1234.56, 'VND'), equals(1235.0));
      expect(AppFormat.roundMonetaryValue(999.4, 'VND'), equals(999.0));
      expect(AppFormat.roundMonetaryValue(100.8, 'RUB'), equals(101.0));
    });

    test('AppFormat.roundMonetaryValue correctly rounds 2-decimal currencies', () {
      expect(AppFormat.roundMonetaryValue(12.3456, 'USD'), equals(12.35));
      expect(AppFormat.roundMonetaryValue(12.3444, 'USD'), equals(12.34));
      expect(AppFormat.roundMonetaryValue(99.999, 'EUR'), equals(100.00));
    });
  });

  group('Order.fromJson Dynamic Rate Fallback Tests', () {
    test('Order.fromJson resolves exchangeRate dynamically when missing in JSON', () {
      final jsonMap = {
        'id': 'test-order-1',
        'projectId': 'p-1',
        'name': 'Test USD Order',
        'supplier': 'Supplier A',
        'orderDate': '2026-08-10T12:00:00.000',
        'currency': 'USD',
      };

      final order = Order.fromJson(jsonMap);
      expect(order.currency, equals('USD'));
      expect(order.exchangeRate, equals(1.0));
    });

    test('Order.fromJson preserves non-zero exchangeRate when explicitly present', () {
      final jsonMap = {
        'id': 'test-order-2',
        'projectId': 'p-1',
        'name': 'Test VND Order',
        'supplier': 'Supplier B',
        'orderDate': '2026-08-10T12:00:00.000',
        'currency': 'VND',
        'exchangeRate': 25400.0,
      };

      final order = Order.fromJson(jsonMap);
      expect(order.currency, equals('VND'));
      expect(order.exchangeRate, equals(25400.0));
    });
  });
}
