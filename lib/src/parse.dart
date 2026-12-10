import 'package:meta/meta.dart';

import 'language_version.dart';

/// Parses [source] as a language version,
/// as documented on [LanguageVersion.parse], which wraps this function.
///
/// Throws a [LanguageVersionFormatException] if [source] isn't valid.
/// Syntax errors are reported before range errors,
/// so the version numbers are only range checked
/// if the rest of [source] is valid.
@internal
LanguageVersion parseLanguageVersion(String source) {
  if (source.isEmpty) {
    throw LanguageVersionFormatException._(
      "Language version can't be empty",
      source: source,
      offset: 0,
    );
  }

  final (major, dotIndex) = _scanVersionNumber(source, 0, 'Major');

  // Verify that the first character after the
  // major version number is a dot (`.`).
  if (dotIndex >= source.length || source.codeUnitAt(dotIndex) != _dot) {
    throw LanguageVersionFormatException._(
      'Expected "." after major version',
      source: source,
      offset: dotIndex,
    );
  }

  final minorStart = dotIndex + 1;
  final (minor, endIndex) = _scanVersionNumber(source, minorStart, 'Minor');

  // Verify that the minor version isn't followed by
  // any extra non-digit characters.
  if (endIndex < source.length) {
    throw LanguageVersionFormatException._(
      'Unexpected character after minor version',
      source: source,
      offset: endIndex,
    );
  }

  const rangeRequirement =
      'must be between ${LanguageVersion.minValue} '
      'and ${LanguageVersion.maxValue}';

  // The version numbers are built from digits,
  // so they can't be below `minValue` and
  // only need to be checked against `maxValue`.
  if (major > LanguageVersion.maxValue) {
    throw LanguageVersionFormatException._(
      'Major version $rangeRequirement',
      source: source,
      offset: 0,
    );
  }

  if (minor > LanguageVersion.maxValue) {
    throw LanguageVersionFormatException._(
      'Minor version $rangeRequirement',
      source: source,
      offset: minorStart,
    );
  }

  return LanguageVersion(major, minor);
}

/// Scans the version number labeled [label] that starts at [start] in [source],
/// returning its value and the index after its last digit.
///
/// Throws a [LanguageVersionFormatException] if
/// the version number has no digits or has unnecessary leading zeros.
///
/// The value isn't range checked, so the caller can
/// report syntax errors later in [source] first.
/// If the version number exceeds [LanguageVersion.maxValue],
/// the returned value also exceeds it,
/// but isn't the version number's actual value.
(int value, int end) _scanVersionNumber(
  String source,
  int start,
  String label,
) {
  var value = 0;
  var end = start;
  while (end < source.length) {
    final digit = source.codeUnitAt(end) - _digit0;
    if (digit < 0 || digit > 9) {
      break;
    }

    // Stop accumulating once `value` exceeds `maxValue` so it can't overflow,
    // but keep scanning to find where the version number ends.
    if (value <= LanguageVersion.maxValue) {
      value = value * 10 + digit;
    }
    end++;
  }

  if (end == start) {
    throw LanguageVersionFormatException._(
      'Expected digit at start of ${label.toLowerCase()} version',
      source: source,
      offset: start,
    );
  }

  if (end > start + 1 && source.codeUnitAt(start) == _digit0) {
    throw LanguageVersionFormatException._(
      '$label version has unnecessary leading zeros',
      source: source,
      offset: start,
    );
  }

  return (value, end);
}

/// An exception thrown when [LanguageVersion.parse] is given
/// a string that isn't a valid language version.
///
/// The [message] describes the problem,
/// and [offset] is where in [source] it was found.
@immutable
final class const LanguageVersionFormatException._(
  @override final String message, {

  /// The entire string that failed to parse.
  @override required final String source,

  /// The zero-based index in [source] where the problem was found.
  ///
  /// Always between `0` and `source.length`, inclusive.
  /// It's `source.length` if [source] ended early,
  /// such as with the missing minor version in `3.`.
  @override required final int offset,
}) implements FormatException {
  /// Returns a description of this exception with the [message],
  /// and the one-based character position of [offset]
  /// when [source] isn't empty.
  ///
  /// Unlike [FormatException.toString], the [source] isn't included.
  @override
  String toString() {
    if (source.isEmpty) {
      return 'LanguageVersionFormatException: $message';
    }
    return 'LanguageVersionFormatException: $message '
        '(at character ${offset + 1})';
  }
}

/// The code unit of the digit `0`.
const int _digit0 = 0x30; // '0'

/// The code unit of the `.` that separates the version numbers.
const int _dot = 0x2E; // '.'
