import 'package:intl/intl.dart';

final NumberFormat _inr = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);

String money(num value) {
  try {
    return _inr.format(value);
  } catch (_) {
    return '₹${value.round()}';
  }
}

String get rupeeSymbol => '₹';

const List<String> _months = [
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

/// Mon = 1 .. Sun = 7
const List<String> _weekdays = [
  'Som',
  'Mangal',
  'Budh',
  'Guru',
  'Shukra',
  'Shani',
  'Ravi',
];

String formatDate(DateTime d) =>
    '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}';

String formatDateShort(DateTime d) =>
    '${d.day} ${_months[d.month - 1]} ${d.year}';

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
