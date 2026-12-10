/// @docImport 'parse.dart';
library;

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
/// - [LanguageVersion.new] for trusted values, such as literals.
/// - [parseLanguageVersion] or [tryParseLanguageVersion] for strings,
///   from `package:language_version/parse.dart`.
///
/// ```dart
/// const nullSafety = LanguageVersion(2, 12);
/// final version = parseLanguageVersion('3.5');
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
  /// the [major] and [minor] version numbers.
  ///
  /// Both [major] and [minor] must be
  /// between [minValue] and [maxValue], inclusive.
  /// This is only checked with assertions,
  /// which don't run in release builds,
  /// so only use this constructor with trusted values, such as literals.
  /// To validate values from external sources,
  /// check integers against [minValue] and [maxValue] before calling it,
  /// or use [parseLanguageVersion] for strings.
  const factory LanguageVersion(int major, int minor) = _DartLanguageVersion;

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
  /// [parseLanguageVersion] accepts the result,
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
/// created by its constructor.
final class _DartLanguageVersion implements LanguageVersion {
  @override
  final int major;

  @override
  final int minor;

  /// Creates a language version from [major] and [minor],
  /// asserting that both are between
  /// [LanguageVersion.minValue] and [LanguageVersion.maxValue], inclusive.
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
