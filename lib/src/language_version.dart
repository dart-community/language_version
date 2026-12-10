import 'package:meta/meta.dart';

/// A Dart [language version](https://dart.dev/to/language-version),
/// such as `3.5`.
///
/// A language version consists of a [major] and a [minor] version number,
/// each between [minValue] and [maxValue], inclusive.
/// Two language versions are equal if both of their version numbers match,
/// and they're ordered by [major] version first, then by [minor] version.
///
/// To create a language version, use:
///
/// - [LanguageVersion.literal], always with `const`,
///   for version numbers known at compile time.
/// - [LanguageVersion.new] for version numbers only known at runtime.
/// - [LanguageVersion.parse] or [LanguageVersion.tryParse] for strings.
///
/// ```dart
/// const nullSafety = LanguageVersion.literal(2, 12);
/// final version = LanguageVersion.parse('3.5');
/// print(version >= nullSafety); // true
/// ```
@immutable
final class LanguageVersion implements Comparable<LanguageVersion> {
  /// The major version number, such as `3` in `3.5`.
  ///
  /// Valid major versions are between [minValue] and [maxValue], inclusive.
  final int major;

  /// The minor version number, such as `5` in `3.5`.
  ///
  /// Valid minor versions are between [minValue] and [maxValue], inclusive.
  final int minor;

  /// The smallest valid [major] or [minor] version number.
  static const int minValue = 0;

  /// The largest valid [major] or [minor] version number.
  ///
  /// This is `2147483647`, the largest 32-bit signed integer.
  static const int maxValue = 0x7FFFFFFF;

  /// Creates a language version from [major] and [minor],
  /// asserting that both are between [minValue] and [maxValue], inclusive.
  ///
  /// The assertions are what make out-of-range `const` invocations of
  /// [LanguageVersion.literal] compile-time errors.
  /// [LanguageVersion.new] and [LanguageVersion.parse] validate
  /// the version numbers before calling this.
  const LanguageVersion._(int major, int minor)
    : // When compiled to JavaScript, negating an integer `0` produces `-0`.
      // Although `-0 == 0` is true, `int.toString` returns `-0.0` for it
      // and `int.compareTo` orders it before `0`, so store `0` instead.
      major = major == 0 ? 0 : major,
      minor = minor == 0 ? 0 : minor,
      assert(
        major >= minValue && major <= maxValue,
        'Major version must be between $minValue and $maxValue, inclusive, '
        'but was $major',
      ),
      assert(
        minor >= minValue && minor <= maxValue,
        'Minor version must be between $minValue and $maxValue, inclusive, '
        'but was $minor',
      );

  /// Creates a language version from
  /// the [major] and [minor] version numbers,
  /// validating that both are in range.
  ///
  /// Throws a [RangeError] if [major] or [minor] isn't
  /// between [minValue] and [maxValue], inclusive.
  ///
  /// For version numbers known at compile time,
  /// use `const` [LanguageVersion.literal] instead,
  /// which reports out-of-range values as compile-time errors.
  factory LanguageVersion(int major, int minor) {
    RangeError.checkValueInInterval(major, minValue, maxValue, 'major');
    RangeError.checkValueInInterval(minor, minValue, maxValue, 'minor');
    return ._(major, minor);
  }

  /// Creates a constant language version from
  /// the [major] and [minor] version numbers.
  ///
  /// Both [major] and [minor] must be
  /// between [minValue] and [maxValue], inclusive.
  ///
  /// This constructor must be invoked with `const`,
  /// such as `const LanguageVersion.literal(3, 5)`,
  /// so that out-of-range version numbers are compile-time errors.
  /// The analyzer warns about non-`const` invocations and tear-offs.
  /// If those warnings are ignored,
  /// the range is only checked by assertions.
  ///
  /// To create a language version from values only known at runtime,
  /// use [LanguageVersion.new] for integers or
  /// [LanguageVersion.parse] for strings.
  @literal
  const LanguageVersion.literal(
    @mustBeConst int major,
    @mustBeConst int minor,
  ) : this._(major, minor);

  /// Parses [source] as a language version in `major.minor` form,
  /// such as `3.5`.
  ///
  /// Throws a [LanguageVersionFormatException] if
  /// [source] isn't a valid language version.
  ///
  /// Only the canonical form that [toString] produces is valid:
  ///
  /// - Exactly two decimal version numbers, separated by a `.`.
  /// - Each version number between [minValue] and [maxValue], inclusive.
  /// - No leading zeros, except in a version number of `0`.
  /// - No whitespace, signs, prefixes (such as `v`), or
  ///   extra components (such as a patch version).
  ///
  /// As a result, parsing round-trips with [toString]:
  ///
  /// - `LanguageVersion.parse(source).toString() == source` for
  ///   any [source] that parses successfully.
  /// - `LanguageVersion.parse(version.toString()) == version` for
  ///   any `version` with in-range version numbers.
  ///
  /// To accept other spellings,
  /// such as the leading zeros allowed in `// @dart = 02.19` comments,
  /// normalize them to the canonical form before parsing.
  factory LanguageVersion.parse(String source) {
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

    const rangeRequirement = 'must be between $minValue and $maxValue';

    // Only range check the version numbers now that the syntax is valid,
    // so that syntax errors are always reported first.
    // They're built from digits, so they can't be below `minValue` and
    // only need to be checked against `maxValue`.
    if (major > maxValue) {
      throw LanguageVersionFormatException._(
        'Major version $rangeRequirement',
        source: source,
        offset: 0,
      );
    }

    if (minor > maxValue) {
      throw LanguageVersionFormatException._(
        'Minor version $rangeRequirement',
        source: source,
        offset: minorStart,
      );
    }

    // Both version numbers were range checked above,
    // so skip the checks in `LanguageVersion.new`.
    return ._(major, minor);
  }

  /// Parses [source] as a language version in `major.minor` form,
  /// or returns `null` if [source] isn't valid.
  ///
  /// Accepts exactly the same input as [LanguageVersion.parse],
  /// which documents the full grammar and valid range.
  /// To learn why [source] isn't valid,
  /// use [LanguageVersion.parse] instead,
  /// which throws a [LanguageVersionFormatException] describing the problem.
  @useResult
  static LanguageVersion? tryParse(String source) {
    try {
      return .parse(source);
    } on LanguageVersionFormatException {
      return null;
    }
  }

  /// Returns this language version in `major.minor` form, such as `3.5`.
  ///
  /// [LanguageVersion.parse] accepts the result,
  /// as long as both version numbers are in range.
  @override
  String toString() => '$major.$minor';

  /// Compares this language version to [other].
  ///
  /// Returns a negative integer if this version is earlier than [other],
  /// zero if they're equal,
  /// and a positive integer if this version is later than [other].
  ///
  /// Versions are ordered by [major] version first, then by [minor] version,
  /// so `2.19` is earlier than `3.0`, which is earlier than `3.5`.
  @override
  @useResult
  int compareTo(LanguageVersion other) {
    // Compare with operators rather than `int.compareTo`,
    // which, when compiled to JavaScript, also checks for
    // NaN and negative zero, neither of which a version number can be.
    if (major != other.major) {
      return major < other.major ? -1 : 1;
    }

    if (minor != other.minor) {
      return minor < other.minor ? -1 : 1;
    }

    return 0;
  }

  @override
  int get hashCode => Object.hash(major, minor);

  /// Whether [other] is a [LanguageVersion] with
  /// the same [major] and [minor] version numbers.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LanguageVersion &&
          major == other.major &&
          minor == other.minor);

  /// Whether this language version is earlier than [other].
  ///
  /// See [compareTo] for how language versions are ordered.
  bool operator <(LanguageVersion other) => compareTo(other) < 0;

  /// Whether this language version is earlier than or equal to [other].
  ///
  /// See [compareTo] for how language versions are ordered.
  bool operator <=(LanguageVersion other) => compareTo(other) <= 0;

  /// Whether this language version is later than [other].
  ///
  /// See [compareTo] for how language versions are ordered.
  bool operator >(LanguageVersion other) => compareTo(other) > 0;

  /// Whether this language version is later than or equal to [other].
  ///
  /// See [compareTo] for how language versions are ordered.
  bool operator >=(LanguageVersion other) => compareTo(other) >= 0;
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

/// The code unit of the digit `0`.
const int _digit0 = 0x30; // '0'

/// The code unit of the `.` that separates the version numbers.
const int _dot = 0x2E; // '.'
