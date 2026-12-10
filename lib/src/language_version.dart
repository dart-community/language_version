import 'package:meta/meta.dart';

import 'parse.dart'
    show LanguageVersionFormatException, parseLanguageVersionInternal;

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
abstract final class LanguageVersion implements Comparable<LanguageVersion> {
  /// The smallest valid [major] or [minor] version number.
  static const int minValue = 0;

  /// The largest valid [major] or [minor] version number.
  ///
  /// This is `2147483647`, the largest 32-bit signed integer.
  static const int maxValue = 0x7FFFFFFF;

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
  @useResult
  factory LanguageVersion(int major, int minor) {
    RangeError.checkValueInInterval(major, minValue, maxValue, 'major');
    RangeError.checkValueInInterval(minor, minValue, maxValue, 'minor');
    return _DartLanguageVersion(major, minor);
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
  @useResult
  const factory LanguageVersion.literal(
    @mustBeConst int major,
    @mustBeConst int minor,
  ) = _DartLanguageVersion;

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
  @useResult
  factory LanguageVersion.parse(String source) =>
      parseLanguageVersionInternal(source);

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
      return LanguageVersion.parse(source);
    } on LanguageVersionFormatException {
      return null;
    }
  }

  /// The major version number, such as `3` in `3.5`.
  ///
  /// Valid major versions are between [minValue] and [maxValue], inclusive.
  @useResult
  int get major;

  /// The minor version number, such as `5` in `3.5`.
  ///
  /// Valid minor versions are between [minValue] and [maxValue], inclusive.
  @useResult
  int get minor;

  /// Returns this language version in `major.minor` form, such as `3.5`.
  ///
  /// [LanguageVersion.parse] accepts the result,
  /// as long as both version numbers are in range.
  @mustBeOverridden
  @override
  @useResult
  String toString();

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
  int compareTo(LanguageVersion other);

  @mustBeOverridden
  @override
  @useResult
  int get hashCode;

  /// Whether [other] is a [LanguageVersion] with
  /// the same [major] and [minor] version numbers.
  @mustBeOverridden
  @override
  @useResult
  bool operator ==(Object other);

  /// Whether this language version is earlier than [other].
  ///
  /// See [compareTo] for how language versions are ordered.
  @useResult
  bool operator <(LanguageVersion other);

  /// Whether this language version is earlier than or equal to [other].
  ///
  /// See [compareTo] for how language versions are ordered.
  @useResult
  bool operator <=(LanguageVersion other);

  /// Whether this language version is later than [other].
  ///
  /// See [compareTo] for how language versions are ordered.
  @useResult
  bool operator >(LanguageVersion other);

  /// Whether this language version is later than or equal to [other].
  ///
  /// See [compareTo] for how language versions are ordered.
  @useResult
  bool operator >=(LanguageVersion other);
}

/// The only implementation of [LanguageVersion],
/// created by its constructors.
final class _DartLanguageVersion implements LanguageVersion {
  @override
  final int major;

  @override
  final int minor;

  /// Creates a language version from [major] and [minor],
  /// asserting that both are between
  /// [LanguageVersion.minValue] and [LanguageVersion.maxValue], inclusive.
  ///
  /// The assertions are what make out-of-range `const` invocations of
  /// [LanguageVersion.literal] compile-time errors.
  /// [LanguageVersion.new] validates its arguments before calling this.
  const _DartLanguageVersion(this.major, this.minor)
    : assert(major >= LanguageVersion.minValue),
      assert(major <= LanguageVersion.maxValue),
      assert(minor >= LanguageVersion.minValue),
      assert(minor <= LanguageVersion.maxValue);

  @override
  String toString() => '$major.$minor';

  @override
  int compareTo(LanguageVersion other) {
    final otherMajor = other.major;
    final majorComparisons = major.compareTo(otherMajor);
    if (majorComparisons != 0) {
      return majorComparisons;
    }

    final otherMinor = other.minor;
    final minorComparisons = minor.compareTo(otherMinor);

    return minorComparisons;
  }

  @override
  int get hashCode => Object.hash(major, minor);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LanguageVersion &&
          major == other.major &&
          minor == other.minor);

  @override
  bool operator <(LanguageVersion other) => compareTo(other) < 0;

  @override
  bool operator <=(LanguageVersion other) => compareTo(other) <= 0;

  @override
  bool operator >(LanguageVersion other) => compareTo(other) > 0;

  @override
  bool operator >=(LanguageVersion other) => compareTo(other) >= 0;
}
