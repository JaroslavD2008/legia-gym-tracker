import '../constants/enums.dart';

/// All weights are stored in kilograms. These helpers convert for display
/// and input in the user's preferred unit.
const double _lbPerKg = 2.2046226218;

double kgToUnit(double kg, WeightUnit unit) =>
    unit == WeightUnit.kg ? kg : kg * _lbPerKg;

double unitToKg(double value, WeightUnit unit) =>
    unit == WeightUnit.kg ? value : value / _lbPerKg;

String unitLabel(WeightUnit unit) => unit == WeightUnit.kg ? 'kg' : 'lb';

/// Formats a number with at most [decimals] decimals and no trailing zeros.
String formatNumber(double v, {int decimals = 2}) {
  if (v.isNaN || v.isInfinite) return '0';
  var s = v.toStringAsFixed(decimals);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    s = s.replaceFirst(RegExp(r'\.$'), '');
  }
  return s == '-0' ? '0' : s;
}

/// A stored weight shown in the user's unit, e.g. "62.5".
String displayWeight(double kg, WeightUnit unit, {int decimals = 2}) =>
    formatNumber(kgToUnit(kg, unit), decimals: unit == WeightUnit.kg ? decimals : 1);

/// "62.5 kg"
String displayWeightWithUnit(double kg, WeightUnit unit) =>
    '${displayWeight(kg, unit)} ${unitLabel(unit)}';

/// Large volumes shown compactly: 950 kg, 12.4 t (or k lb).
String displayVolume(double kg, WeightUnit unit) {
  final v = kgToUnit(kg, unit);
  if (unit == WeightUnit.kg) {
    if (v >= 1000) return '${formatNumber(v / 1000, decimals: 1)} t';
    return '${formatNumber(v, decimals: 0)} kg';
  }
  if (v >= 10000) return '${formatNumber(v / 1000, decimals: 1)}k lb';
  return '${formatNumber(v, decimals: 0)} lb';
}

/// Parses user input; accepts both "." and "," decimal separators.
double? parseDecimal(String input) {
  final t = input.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  return double.tryParse(t);
}

String formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60);
  if (h > 0) return '${h}h ${m.toString().padLeft(2, '0')}m';
  if (m > 0) return '${m}m ${s.toString().padLeft(2, '0')}s';
  return '${s}s';
}

/// mm:ss or h:mm:ss clock.
String formatClock(Duration d) {
  final neg = d.isNegative;
  final a = d.abs();
  final h = a.inHours;
  final m = a.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = a.inSeconds.remainder(60).toString().padLeft(2, '0');
  final body = h > 0 ? '$h:$m:$s' : '$m:$s';
  return neg ? '-$body' : body;
}
