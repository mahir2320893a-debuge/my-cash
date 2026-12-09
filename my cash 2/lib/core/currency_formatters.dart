import 'package:intl/intl.dart';
import 'app_constants.dart';

class CurrencyFormatters {
  static final NumberFormat _decimalFormatter = NumberFormat('#,##0.00', 'en_US');
  static final NumberFormat _integerFormatter = NumberFormat('#,##0', 'en_US');

  static String formatWithDecimals(double amount) {
    return '${AppConstants.currencySymbol} ${_decimalFormatter.format(amount)}';
  }

  static String formatWhole(double amount) {
    if (amount % 1 == 0) {
      return '${AppConstants.currencySymbol} ${_integerFormatter.format(amount)}';
    }
    return '${AppConstants.currencySymbol} ${_decimalFormatter.format(amount)}';
  }

  static String formatTransactionAmount(double amount, bool isIncome) {
    final formattedVal = _integerFormatter.format(amount.abs());
    if (isIncome) {
      return '+ ${AppConstants.currencySymbol} $formattedVal';
    } else {
      return '− ${AppConstants.currencySymbol} $formattedVal';
    }
  }

  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(date.year, date.month, date.day);

    final difference = today.difference(targetDate).inDays;
    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else {
      return DateFormat('d MMM').format(date);
    }
  }

  static String formatFullDate(DateTime date) {
    return DateFormat('d MMMM, yyyy').format(date);
  }
}

