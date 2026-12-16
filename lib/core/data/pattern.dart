import '../l10n/digits.dart';
import '../state/app_state.dart';

/// Reading the record back. The tools store free text, so anything counted here
/// is either a plain entry count or the first number the person typed into a
/// field that asks for one. Nothing is inferred that they did not write.

/// The first number in a line of text, or null when there is none. Arabic-Indic
/// digits are read as Latin first, so a number written in Latin or in
/// Arabic-Indic numerals both give the same value.
int? numberIn(String text) {
  final match = RegExp(r'\d+').firstMatch(latinDigits(text));
  if (match == null) return null;
  return int.tryParse(match.group(0)!);
}

/// Entries per calendar month, oldest first, for the last [months] months.
/// Months with nothing logged are present with a zero, so a gap shows as a gap.
Map<String, int> countsByMonth(
  List<Entry> entries, {
  required DateTime now,
  int months = 6,
}) {
  final out = <String, int>{};
  for (var i = months - 1; i >= 0; i--) {
    final d = DateTime(now.year, now.month - i);
    out['${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}'] = 0;
  }
  for (final e in entries) {
    final key = e.date.length >= 7 ? e.date.substring(0, 7) : '';
    if (out.containsKey(key)) out[key] = out[key]! + 1;
  }
  return out;
}

/// How many entries were written in the last [days] days.
int entriesInLastDays(List<Entry> entries, {required DateTime now, int days = 30}) {
  final cutoff = now.subtract(Duration(days: days));
  var count = 0;
  for (final e in entries) {
    final d = DateTime.tryParse(e.date);
    if (d == null) continue;
    if (!d.isBefore(DateTime(cutoff.year, cutoff.month, cutoff.day))) count++;
  }
  return count;
}

/// The average of the numbers written into one field, or null when nobody wrote
/// a number there.
int? averageOfField(List<Entry> entries, int field) {
  final numbers = <int>[];
  for (final e in entries) {
    if (e.values.length <= field) continue;
    final n = numberIn(e.values[field]);
    if (n != null) numbers.add(n);
  }
  if (numbers.isEmpty) return null;
  return (numbers.reduce((a, b) => a + b) / numbers.length).round();
}

/// The newest number written into one field, or null.
int? latestOfField(List<Entry> entries, int field) {
  for (final e in entries) {
    if (e.values.length <= field) continue;
    final n = numberIn(e.values[field]);
    if (n != null) return n;
  }
  return null;
}
