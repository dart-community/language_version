import 'package:meta/meta.dart';

import 'language_version.dart';

/// Parses [source] as a language version,
/// throwing a [LanguageVersionFormatException] if it isn't valid.
///
/// This function will be removed in a future release.
/// Use [LanguageVersion.parse] instead, which behaves identically.
@Deprecated('Use LanguageVersion.parse instead.')
@useResult
LanguageVersion parseLanguageVersion(String source) =>
    LanguageVersion.parse(source);

/// Parses [source] as a language version,
/// or returns `null` if it isn't valid.
///
/// This function will be removed in a future release.
/// Use [LanguageVersion.tryParse] instead, which behaves identically.
@Deprecated('Use LanguageVersion.tryParse instead.')
@useResult
LanguageVersion? tryParseLanguageVersion(String source) =>
    LanguageVersion.tryParse(source);

/// Parses [source] as a language version,
/// as documented on [LanguageVersion.parse], which wraps this function.
///
/// Throws a [LanguageVersionFormatException] if [source] isn't valid.
/// Syntax errors are reported before range errors,
/// so the version numbers are only range checked
/// if the rest of [source] is valid.
@internal
@useResult
LanguageVersion parseLanguageVersionInternal(String source) {
  if (source.isEmpty) {
    throw LanguageVersionFormatException(
      'Language version can\'t be empty',
      source: source,
      offset: 0,
    );
  }

  var sourceIndex = 0;
  final majorStart = sourceIndex;

  // Verify that the first character of the major version is a digit.
  if (sourceIndex >= source.length ||
      _isNotDigit(source.codeUnitAt(sourceIndex))) {
    throw LanguageVersionFormatException(
      'Expected digit at start of major version',
      source: source,
      offset: sourceIndex,
    );
  }

  // Check if the first major version digit is a 0.
  final hasLeadingZero = source.codeUnitAt(sourceIndex) == _digit0;
  sourceIndex++;

  // Continue reading while there are digits.
  while (sourceIndex < source.length &&
      _isDigit(source.codeUnitAt(sourceIndex))) {
    sourceIndex++;
  }

  final majorVersionString = source.substring(majorStart, sourceIndex);

  // Verify that the major version doesn't have unnecessary leading zeroes.
  if (hasLeadingZero && majorVersionString.length > 1) {
    throw LanguageVersionFormatException(
      'Major version has unnecessary leading zeros',
      source: source,
      offset: majorStart,
    );
  }

  // Verify that the first character after the
  // major version number is a dot (`.`).
  if (sourceIndex >= source.length || source.codeUnitAt(sourceIndex) != _dot) {
    throw LanguageVersionFormatException(
      'Expected "." after major version',
      source: source,
      offset: sourceIndex,
    );
  }

  // Skip past the dot.
  sourceIndex++;

  final minorVersionStartIndex = sourceIndex;

  // Verify that the first character of the minor version is a digit.
  if (sourceIndex >= source.length ||
      _isNotDigit(source.codeUnitAt(sourceIndex))) {
    throw LanguageVersionFormatException(
      'Expected digit at start of minor version',
      source: source,
      offset: sourceIndex,
    );
  }

  // Check if the first minor version digit is a 0.
  final minorVersionHasLeadingZero = source.codeUnitAt(sourceIndex) == _digit0;
  sourceIndex++;

  // Continue reading while there are digits.
  while (sourceIndex < source.length &&
      _isDigit(source.codeUnitAt(sourceIndex))) {
    sourceIndex++;
  }

  final minorVersionString = source.substring(
    minorVersionStartIndex,
    sourceIndex,
  );

  // Verify that the minor version doesn't have unnecessary leading zeroes.
  if (minorVersionHasLeadingZero && minorVersionString.length > 1) {
    throw LanguageVersionFormatException(
      'Minor version has unnecessary leading zeros',
      source: source,
      offset: minorVersionStartIndex,
    );
  }

  // Verify that the minor version isn't followed by
  // any extra non-digit characters.
  if (sourceIndex < source.length) {
    throw LanguageVersionFormatException(
      'Unexpected character after minor version',
      source: source,
      offset: sourceIndex,
    );
  }

  return LanguageVersion(
    _parseVersionNumber(
      majorVersionString,
      'Major',
      source: source,
      offset: majorStart,
    ),
    _parseVersionNumber(
      minorVersionString,
      'Minor',
      source: source,
      offset: minorVersionStartIndex,
    ),
  );
}

/// Parses [digits], the version number labeled [label] found at
/// [offset] in [source], verifying that it's within the allowed range.
///
/// Throws a [LanguageVersionFormatException] if it's out of range.
int _parseVersionNumber(
  String digits,
  String label, {
  required String source,
  required int offset,
}) {
  // `int.tryParse` also accepts signs, whitespace, and a `0x` prefix,
  // so this relies on the caller having already validated the digits.
  assert(digits.isNotEmpty && digits.codeUnits.every(_isDigit));

  // `digits` is only ASCII digits, so `int.tryParse` returns `null`
  // only if the value overflows an `int`, which is also out of range.
  final value = int.tryParse(digits);
  if (value == null ||
      value < LanguageVersion.minValue ||
      value > LanguageVersion.maxValue) {
    throw LanguageVersionFormatException(
      '$label version must be '
      'between ${LanguageVersion.minValue} and ${LanguageVersion.maxValue}',
      source: source,
      offset: offset,
    );
  }
  return value;
}

/// An exception thrown when [LanguageVersion.parse] is given
/// a string that isn't a valid language version.
///
/// The [message] describes the problem,
/// and [offset] is where in [source] it was found.
final class LanguageVersionFormatException implements FormatException {
  @override
  final String message;

  /// The entire string that failed to parse.
  @override
  final String source;

  /// The zero-based index in [source] where the problem was found.
  ///
  /// Always between `0` and `source.length`, inclusive.
  /// It's `source.length` if [source] ended early,
  /// such as with the missing minor version in `3.`.
  @override
  final int offset;

  /// Creates an exception reporting [message] at [offset] in [source].
  ///
  /// Outside of tests, only [LanguageVersion.parse] creates these exceptions.
  @visibleForTesting
  const LanguageVersionFormatException(
    this.message, {
    required this.source,
    required this.offset,
  });

  /// Returns a description of this exception with
  /// the [message] and the one-based character position of [offset].
  ///
  /// Unlike [FormatException.toString], the [source] isn't included.
  @override
  String toString() =>
      'LanguageVersionFormatException: $message (at character ${offset + 1})';
}

/// The code unit of the digit `0`.
const int _digit0 = 0x30; // '0'

/// The code unit of the digit `9`.
const int _digit9 = 0x39; // '9'

/// The code unit of the `.` that separates the version numbers.
const int _dot = 0x2E; // '.'

/// Whether [codeUnit] is an ASCII digit, from `0` to `9`.
bool _isDigit(int codeUnit) => codeUnit >= _digit0 && codeUnit <= _digit9;

/// Whether [codeUnit] isn't an ASCII digit, from `0` to `9`.
bool _isNotDigit(int codeUnit) => !_isDigit(codeUnit);
