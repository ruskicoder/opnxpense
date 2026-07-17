import 'package:intl/intl.dart';
import '../services/app_config.dart';

class AppFormat {
  static String currency(double amount) {
    final symbol = appConfig.currencySymbol;
    final code = appConfig.currencyCode;
    
    // Prevent -0.0 displaying
    final double safeAmount = amount.abs() < 0.01 ? 0.0 : amount;

    return NumberFormat.currency(
      locale: code == 'VND' ? 'vi_VN' : 'en_US', 
      symbol: symbol, 
      decimalDigits: code == 'VND' ? 0 : 2
    ).format(safeAmount);
  }

  static String compactCurrency(double amount) {
    final symbol = appConfig.currencySymbol;
    final code = appConfig.currencyCode;
    final double safeAmount = amount.abs() < 0.01 ? 0.0 : amount;

    String formattedAmount;
    if (safeAmount >= 1000000000) {
      formattedAmount = '${(safeAmount / 1000000000).toStringAsFixed(1).replaceAll('.0', '')}B';
    } else if (safeAmount >= 1000000) {
      formattedAmount = '${(safeAmount / 1000000).toStringAsFixed(1).replaceAll('.0', '')}M';
    } else if (safeAmount >= 1000) {
      formattedAmount = '${(safeAmount / 1000).toStringAsFixed(0)}K';
    } else {
      formattedAmount = safeAmount.toStringAsFixed(0);
    }

    if (code == 'USD') {
      return '$symbol$formattedAmount';
    }
    return '$formattedAmount $symbol';
  }
}
