import 'package:intl/intl.dart';

final _ringgit = NumberFormat.currency(
  locale: 'en_MY',
  symbol: 'RM ',
  decimalDigits: 2,
);

String formatRinggit(num amount) => _ringgit.format(amount);

String formatCompactRinggit(num amount) =>
    'RM ${NumberFormat('#,##0').format(amount)}';
