/// Pure validation for Boredom backup payloads.
///
/// This module has no dependency on the rest of the app. It parses a backup
/// string with a small guarded JSON reader and hands back the decoded map
/// only when the payload is structurally safe to pass to an importer.
class BackupValidator {
  BackupValidator._();

  /// Version written by current builds.
  static const int currentVersion = 3;

  static const String _expectedApp = 'boredom';
  static const int _defaultMaxLength = 2 * 1024 * 1024;
  static const int _defaultMaxDepth = 64;

  /// Parses and validates [text].
  ///
  /// Returns the decoded map when the payload is a safe backup, otherwise
  /// null. Unknown keys are kept and never cause a rejection. Legacy payloads
  /// (version 1 and 2) are accepted because absent keys count as optional,
  /// not invalid. Callers apply their own defaults for missing values.
  static Map<String, dynamic>? validate(
    String text, {
    int maxLength = _defaultMaxLength,
    int maxDepth = _defaultMaxDepth,
  }) {
    if (maxLength < 0 || maxDepth < 0) return null;
    if (text.length > maxLength) return null;

    final Object? decoded;
    try {
      decoded = _JsonReader(text, maxDepth).readValue();
    } catch (_) {
      return null;
    }
    if (decoded is! Map<String, dynamic>) return null;

    if (decoded['app'] != _expectedApp) return null;

    final progress = decoded['progress'];
    if (progress is! Map<String, dynamic>) return null;

    // Optional collections must be lists when they are present. A missing
    // key is fine and is read as empty by the importer.
    for (final key in const <String>[
      'history',
      'achievements',
      'journal',
      'saved',
    ]) {
      final value = decoded[key];
      if (value != null && value is! List) return null;
    }

    // NaN and Infinity are never valid in a backup, wherever they appear.
    if (_hasSpecialNumber(decoded)) return null;

    // XP and every count are non-negative. Reject a negative number at any
    // level inside progress, including nested count maps.
    if (_hasNegativeNumber(progress)) return null;

    return decoded;
  }

  /// Returns the backup version, defaulting to 1 for legacy payloads that
  /// predate the version key. A non numeric value also falls back to 1.
  static int versionOf(Map<String, dynamic> data) {
    final value = data['version'];
    if (value is int) return value;
    if (value is num) return value.toInt();
    return 1;
  }

  /// A short, human readable counts line for an import preview.
  static String summary(Map<String, dynamic> data) {
    int count(String key) {
      final value = data[key];
      return value is List ? value.length : 0;
    }

    final exportedAt = data['exportedAt'];
    final when = exportedAt is String && exportedAt.isNotEmpty
        ? exportedAt
        : 'unknown';
    return 'history: ${count('history')} | achievements: ${count('achievements')}'
        ' | journal: ${count('journal')} | saved: ${count('saved')}'
        ' | exported: $when';
  }

  static bool _hasSpecialNumber(Object? value) {
    if (value is num) return value.isNaN || value.isInfinite;
    if (value is Map) {
      for (final entry in value.values) {
        if (_hasSpecialNumber(entry)) return true;
      }
    } else if (value is List) {
      for (final item in value) {
        if (_hasSpecialNumber(item)) return true;
      }
    }
    return false;
  }

  static bool _hasNegativeNumber(Object? value) {
    if (value is num) return value < 0;
    if (value is Map) {
      for (final entry in value.values) {
        if (_hasNegativeNumber(entry)) return true;
      }
    } else if (value is List) {
      for (final item in value) {
        if (_hasNegativeNumber(item)) return true;
      }
    }
    return false;
  }
}

/// Minimal JSON reader for backup validation.
///
/// Handles the shapes the exporter writes: objects, arrays, strings, numbers,
/// booleans and null. A depth guard stops hostile nesting before the recursive
/// descent can exhaust the stack, and numbers are checked while parsing so
/// NaN and Infinity never enter the decoded map.
class _JsonReader {
  final String text;
  final int maxDepth;
  int pos = 0;
  int _depth = 0;

  _JsonReader(this.text, this.maxDepth);

  Object? readValue() {
    _skipWs();
    if (pos >= text.length) throw const FormatException('Unexpected end');
    final c = text[pos];
    if (c == '{') return _readObject();
    if (c == '[') return _readArray();
    if (c == '"') return _readString();
    if (c == 't') return _readLiteral('true', true);
    if (c == 'f') return _readLiteral('false', false);
    if (c == 'n') return _readLiteral('null', null);
    return _readNumber();
  }

  void _enter() {
    if (++_depth > maxDepth) {
      throw const FormatException('Backup nested too deeply');
    }
  }

  void _exit() => _depth--;

  Map<String, dynamic> _readObject() {
    _enter();
    pos++;
    final map = <String, dynamic>{};
    _skipWs();
    if (_peek() == '}') {
      pos++;
      _exit();
      return map;
    }
    while (true) {
      _skipWs();
      final key = _readString();
      _skipWs();
      _expect(':');
      map[key] = readValue();
      _skipWs();
      final c = _peek();
      if (c == ',') {
        pos++;
        continue;
      }
      if (c == '}') {
        pos++;
        _exit();
        return map;
      }
      throw const FormatException('Bad object');
    }
  }

  List<dynamic> _readArray() {
    _enter();
    pos++;
    final list = <dynamic>[];
    _skipWs();
    if (_peek() == ']') {
      pos++;
      _exit();
      return list;
    }
    while (true) {
      list.add(readValue());
      _skipWs();
      final c = _peek();
      if (c == ',') {
        pos++;
        continue;
      }
      if (c == ']') {
        pos++;
        _exit();
        return list;
      }
      throw const FormatException('Bad array');
    }
  }

  String _readString() {
    _expect('"');
    final out = StringBuffer();
    while (pos < text.length) {
      final c = text[pos++];
      if (c == '"') return out.toString();
      if (c == '\\') {
        if (pos >= text.length) break;
        final e = text[pos++];
        switch (e) {
          case 'n':
            out.write('\n');
          case 't':
            out.write('\t');
          case 'r':
            out.write('\r');
          case '"':
            out.write('"');
          case '\\':
            out.write('\\');
          case '/':
            out.write('/');
          case 'u':
            if (pos + 4 > text.length) {
              throw const FormatException('Bad unicode escape');
            }
            final hex = text.substring(pos, pos + 4);
            final code = int.tryParse(hex, radix: 16);
            if (code == null) throw const FormatException('Bad unicode escape');
            out.write(String.fromCharCode(code));
            pos += 4;
          default:
            out.write(e);
        }
      } else {
        out.write(c);
      }
    }
    throw const FormatException('Bad string');
  }

  Object? _readLiteral(String word, Object? value) {
    if (text.startsWith(word, pos)) {
      pos += word.length;
      return value;
    }
    throw const FormatException('Bad literal');
  }

  num _readNumber() {
    final start = pos;
    while (pos < text.length && '-+0123456789.eE'.contains(text[pos])) {
      pos++;
    }
    final parsed = num.tryParse(text.substring(start, pos));
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      throw const FormatException('Bad number');
    }
    return parsed;
  }

  void _skipWs() {
    while (pos < text.length && ' \t\n\r'.contains(text[pos])) {
      pos++;
    }
  }

  String _peek() => pos < text.length ? text[pos] : '';

  void _expect(String c) {
    if (_peek() != c) throw FormatException('Expected $c');
    pos++;
  }
}
