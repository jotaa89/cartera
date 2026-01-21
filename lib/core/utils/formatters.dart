import 'package:intl/intl.dart';

class Formatters {
  static final NumberFormat moneyFormat = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );

  static final DateFormat dateFormat = DateFormat('dd/MM/yyyy', 'es_CO');
  static final DateFormat dateTimeFormat =
      DateFormat('dd/MM/yyyy HH:mm', 'es_CO');

  static String formatMoney(double amount) => moneyFormat.format(amount);
  static String formatDate(DateTime date) => dateFormat.format(date);
  static String formatDateTime(DateTime date) => dateTimeFormat.format(date);

  static String formatTelefono(String tel) {
    if (tel.length == 10) {
      return '${tel.substring(0, 3)} ${tel.substring(3, 6)} ${tel.substring(6)}';
    }
    return tel;
  }

  static String formatCedula(String cedula) {
    return NumberFormat('#,###', 'es_CO').format(int.tryParse(cedula) ?? 0);
  }
}
