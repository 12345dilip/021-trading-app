class CurrencyFormatter {
  CurrencyFormatter._();

  static String format(double value) {
    return '₹${value.toStringAsFixed(2)}';
  }

  static String formatChange(double value) {
    final prefix = value >= 0 ? '+' : '';
    return '$prefix${value.toStringAsFixed(2)}';
  }

  static String formatPercentage(double value) {
    final prefix = value >= 0 ? '+' : '';
    return '$prefix${value.toStringAsFixed(2)}%';
  }
}
