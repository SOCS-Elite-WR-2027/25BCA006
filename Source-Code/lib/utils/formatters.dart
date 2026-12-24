import '../models/count_entry.dart';

abstract final class Formatters {
  static String dateTime(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$day/$month/${value.year} $hour:$minute';
  }

  static String shortDate(DateTime value) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${value.day} ${months[value.month - 1]}';
  }

  static String signedCount(int delta) {
    if (delta > 0) return '+$delta';
    return '$delta';
  }

  static String saplings(int count) {
    return count == 1 ? '1 sapling' : '$count saplings';
  }

  static String transactionShortLabel(StockTransactionType type) {
    switch (type) {
      case StockTransactionType.opening:
        return 'Opening';
      case StockTransactionType.addition:
        return 'Addition';
      case StockTransactionType.sale:
        return 'Sale';
      case StockTransactionType.adjustment:
        return 'Count';
    }
  }
}
