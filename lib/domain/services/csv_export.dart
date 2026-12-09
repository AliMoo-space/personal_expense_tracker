/// Builds CSV text from header + row cells. Pure Dart: no I/O, no
/// dependencies. Fields containing a comma, a quote or a line break
/// are quoted, and quotes inside a field are doubled (RFC 4180).
abstract final class CsvExport {
  static String build(List<String> headers, List<List<String>> rows) {
    final buffer = StringBuffer()..writeln(_line(headers));
    for (final row in rows) {
      buffer.writeln(_line(row));
    }
    return buffer.toString();
  }

  static String _line(List<String> cells) =>
      cells.map(_escape).join(',');

  static String _escape(String value) {
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}
