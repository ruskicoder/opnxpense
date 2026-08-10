import 'package:intl/intl.dart';
import '../services/app_config.dart';
import '../services/currency_service.dart';

class AppFormat {
  static String getSymbol(String code) {
    return CurrencyService.currencySymbols[code] ?? code;
  }

  static String formatWithCodeAndSymbol(double amount, String code, String symbol) {
    final double safeAmount = amount.abs() < 0.01 ? 0.0 : amount;
    return NumberFormat.currency(
      locale: code == 'VND' ? 'vi_VN' : 'en_US', 
      symbol: symbol, 
      decimalDigits: code == 'VND' ? 0 : 2
    ).format(safeAmount);
  }

  static String compactCurrencyWithSymbol(double amount, String code, String symbol) {
    final double safeAmount = amount.abs() < 0.01 ? 0.0 : amount;

    String formattedAmount;
    if (safeAmount >= 1000000000) {
      formattedAmount = '${(safeAmount / 1000000000).toStringAsFixed(1).replaceAll('.0', '')}B';
    } else if (safeAmount >= 1000000) {
      formattedAmount = '${(safeAmount / 1000000).toStringAsFixed(1).replaceAll('.0', '')}M';
    } else if (safeAmount >= 1000) {
      formattedAmount = '${(safeAmount / 1000).toStringAsFixed(0)}K';
    } else {
      formattedAmount = safeAmount.toStringAsFixed(code == 'VND' ? 0 : 2);
    }

    if (code == 'USD' || symbol == '\$') {
      return '$symbol$formattedAmount';
    }
    return '$formattedAmount $symbol';
  }

  static String currency(double amount) {
    return formatWithCodeAndSymbol(amount, appConfig.currencyCode, appConfig.currencySymbol);
  }

  static String compactCurrency(double amount) {
    return compactCurrencyWithSymbol(amount, appConfig.currencyCode, appConfig.currencySymbol);
  }

  // Formats price into dual currency display if orderCurrency differs from default reporting currency
  static String formatDual(double amount, String orderCurrency, double orderRate) {
    final defaultCurrency = appConfig.currencyCode;
    final defaultSymbol = appConfig.currencySymbol;
    final orderSymbol = getSymbol(orderCurrency);

    if (orderCurrency == defaultCurrency) {
      return formatWithCodeAndSymbol(amount, defaultCurrency, defaultSymbol);
    }

    final defaultRate = appConfig.getRate(defaultCurrency);
    final double convertedAmount = amount * (defaultRate / orderRate);

    final originalFormatted = formatWithCodeAndSymbol(amount, orderCurrency, orderSymbol);
    final convertedFormatted = formatWithCodeAndSymbol(convertedAmount, defaultCurrency, defaultSymbol);

    return '$originalFormatted | $convertedFormatted';
  }

  // Formats compact price into dual currency display if orderCurrency differs from default
  static String formatDualCompact(double amount, String orderCurrency, double orderRate) {
    final defaultCurrency = appConfig.currencyCode;
    final defaultSymbol = appConfig.currencySymbol;
    final orderSymbol = getSymbol(orderCurrency);

    if (orderCurrency == defaultCurrency) {
      return compactCurrencyWithSymbol(amount, defaultCurrency, defaultSymbol);
    }

    final defaultRate = appConfig.getRate(defaultCurrency);
    final double convertedAmount = amount * (defaultRate / orderRate);

    final originalFormatted = compactCurrencyWithSymbol(amount, orderCurrency, orderSymbol);
    final convertedFormatted = compactCurrencyWithSymbol(convertedAmount, defaultCurrency, defaultSymbol);

    return '$originalFormatted | $convertedFormatted';
  }

  static double roundMonetaryValue(double amount, String code) {
    final bool isZeroDecimal = code == 'VND' || code == 'KPW' || code == 'RUB' || code == 'JPY' || code == 'KRW';
    if (isZeroDecimal) {
      return amount.roundToDouble();
    }
    return (amount * 100).roundToDouble() / 100.0;
  }
}

