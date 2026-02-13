import 'package:intl/intl.dart';

class Formatters {
  static final _money = NumberFormat('#,##0.00', 'fr_FR');
  static final _date = DateFormat('dd/MM/yyyy');

  static String money(double v, {String currency = ''}) {
    final base = _money.format(v);
    return currency.isEmpty ? base : '$base $currency';
  }

  static String date(DateTime d) => _date.format(d);
}
