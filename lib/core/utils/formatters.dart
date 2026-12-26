import 'package:intl/intl.dart';

class Formatters {
  const Formatters._();

  static final _currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );
  static final _day = DateFormat('EEE, d MMM');
  static final _full = DateFormat('d MMM yyyy');
  static final _time = DateFormat('h:mm a');
  static final _month = DateFormat('MMMM yyyy');

  static String money(num value) => _currency.format(value);
  static String day(DateTime value) => _day.format(value);
  static String date(DateTime value) => _full.format(value);
  static String time(DateTime value) => _time.format(value);
  static String month(DateTime value) => _month.format(value);

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
