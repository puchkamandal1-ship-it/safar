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

/// App ka abhi wala version. Naya release banate waqt pubspec.yaml
/// ke `version:` ke saath-saath ye bhi badal dein.
const String kAppVersion = '1.0.4';

/// 'v1.0.10' vs '1.0.2' jaise version compare karta hai.
/// Pehla bada ho to positive, chhota ho to negative, barabar 0.
int compareVersions(String a, String b) {
  List<int> parse(String v) => v
      .trim()
      .replaceFirst(RegExp(r'^v', caseSensitive: false), '')
      .split('+')
      .first
      .split('.')
      .map((p) => int.tryParse(p) ?? 0)
      .toList();
  final pa = parse(a);
  final pb = parse(b);
  final len = pa.length > pb.length ? pa.length : pb.length;
  for (var i = 0; i < len; i++) {
    final x = i < pa.length ? pa[i] : 0;
    final y = i < pb.length ? pb[i] : 0;
    if (x != y) return x - y;
  }
  return 0;
}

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
