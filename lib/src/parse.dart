import 'package:meta/meta.dart';

import 'language_version.dart';

/// Parses [source] as a language version in `major.minor` form,
/// such as `3.5`.
///
/// Throws a [LanguageVersionFormatException] if
/// [source] isn't a valid language version.
///
/// Only the canonical form that [LanguageVersion.toString] produces is valid:
///
/// - Exactly two decimal version numbers, separated by a `.`.
/// - Each version number between
///   [LanguageVersion.minValue] and [LanguageVersion.maxValue], inclusive.
/// - No leading zeros, except in a version number of `0`.
/// - No whitespace, signs, prefixes (such as `v`), or
///   extra components (such as a patch version).
///
/// As a result, parsing round-trips with [LanguageVersion.toString]:
///
/// - `parseLanguageVersion(source).toString() == source` for
///   any [source] that parses successfully.
/// - `parseLanguageVersion(version.toString()) == version` for
///   any `version` with in-range version numbers.
///
/// To accept other spellings,
/// such as the leading zeros allowed in `// @dart = 02.19` comments,
/// normalize them to the canonical form before parsing.
@useResult
LanguageVersion parseLanguageVersion(String source) {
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

  // Both strings contain only ASCII digits, so `int.tryParse` only
  // returns `null` if the value is too large to be represented as an `int`,
  // which also means it's outside the allowed range.
  final majorVersion = int.tryParse(majorVersionString);
  final minorVersion = int.tryParse(minorVersionString);

  // Verify that the major version is within the allowed range.
  if (majorVersion == null ||
      majorVersion < LanguageVersion.minValue ||
      majorVersion > LanguageVersion.maxValue) {
    throw LanguageVersionFormatException(
      'Major version must be '
      'between ${LanguageVersion.minValue} and ${LanguageVersion.maxValue}',
      source: source,
      offset: majorStart,
    );
  }

  // Verify that the minor version is within the allowed range.
  if (minorVersion == null ||
      minorVersion < LanguageVersion.minValue ||
      minorVersion > LanguageVersion.maxValue) {
    throw LanguageVersionFormatException(
      'Minor version must be '
      'between ${LanguageVersion.minValue} and ${LanguageVersion.maxValue}',
      source: source,
      offset: minorVersionStartIndex,
    );
  }

  return LanguageVersion(majorVersion, minorVersion);
}

/// Parses [source] as a language version in `major.minor` form,
/// or returns `null` if [source] isn't valid.
///
/// Accepts exactly the same input as [parseLanguageVersion],
/// which documents the full grammar and valid range.
/// To learn why [source] isn't valid,
/// use [parseLanguageVersion] instead,
/// which throws a [LanguageVersionFormatException] describing the problem.
@useResult
LanguageVersion? tryParseLanguageVersion(String source) {
  try {
    return parseLanguageVersion(source);
  } on LanguageVersionFormatException {
    // Purposefully ignore LanguageVersionFormatException.
    return null;
  }
}

/// An exception thrown when [parseLanguageVersion] is given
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
  /// Outside of tests, only [parseLanguageVersion] creates these exceptions.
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
