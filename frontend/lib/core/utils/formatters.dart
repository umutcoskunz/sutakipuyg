import 'package:intl/intl.dart';

String formatMl(int amount) => '$amount ml';

String formatLiters(int amount) => '${(amount / 1000).toStringAsFixed(1)} L';

String formatDate(DateTime date) => DateFormat('dd MMM yyyy').format(date);

String mapActivityLevel(String value) {
  switch (value) {
    case 'low':
      return 'Düşük';
    case 'medium':
      return 'Orta';
    case 'high':
      return 'Yüksek';
    default:
      return value;
  }
}

String mapBmiCategory(String value) {
  switch (value) {
    case 'underweight':
      return 'Zayıf';
    case 'normal':
      return 'Normal';
    case 'overweight':
      return 'Fazla kilolu';
    case 'obese':
      return 'Obez';
    default:
      return value;
  }
}
