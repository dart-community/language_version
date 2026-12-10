/// Support for creating, parsing, and comparing
/// Dart [language versions](https://dart.dev/to/language-version).
///
/// A [LanguageVersion] represents a language version, such as `3.5`.
/// To parse language versions from strings,
/// use [LanguageVersion.parse] or [LanguageVersion.tryParse].
///
/// @docImport 'src/language_version.dart';
library;

export 'src/language_version.dart' show LanguageVersion;
export 'src/parse.dart' show LanguageVersionFormatException;
