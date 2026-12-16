/// Wraps a value in Unicode isolates so a run in the other direction keeps its
/// own order inside a sentence of the opposite direction. Without this an
/// English answer inside an Arabic row is reordered and its punctuation jumps
/// to the wrong end.
String bidiIsolated(String text) {
  if (text.isEmpty) return text;
  return '\u2068$text\u2069';
}
