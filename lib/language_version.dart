/// Support for creating, parsing, and comparing
/// Dart [language versions](https://dart.dev/to/language-version).
///
/// A [LanguageVersion] represents a language version, such as `3.5`.
/// Language versions are equal if their version numbers match,
/// and they can be sorted or compared with operators such as `<` and `>=`.
///
/// To create a language version,
/// use the option that matches where its version numbers come from:
///
/// - [LanguageVersion.literal], always with `const`,
///   for version numbers known at compile time.
///   Out-of-range version numbers are compile-time errors.
/// - [LanguageVersion.new] for integers only known at runtime.
///   It throws a [RangeError] if either is out of range.
/// - [LanguageVersion.parse] for a string that's expected to be valid,
///   such as `'3.5'`.
///   It throws a [LanguageVersionFormatException] if the string isn't valid.
/// - [LanguageVersion.tryParse] for a string that might not be valid.
///   It returns `null` instead of throwing.
///
/// ```dart
/// const nullSafety = LanguageVersion.literal(2, 12);
/// final next = LanguageVersion(nullSafety.major, nullSafety.minor + 1);
/// final parsed = LanguageVersion.parse('3.5');
///
/// print(next); // 2.13
/// print(parsed >= nullSafety); // true
/// print(LanguageVersion.tryParse('3.5.1')); // null
/// ```
///
/// @docImport 'src/language_version.dart';
/// @docImport 'src/parse.dart';
library;

export 'src/language_version.dart' show LanguageVersion;
export 'src/parse.dart' show LanguageVersionFormatException;
