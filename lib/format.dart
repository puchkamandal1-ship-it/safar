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
