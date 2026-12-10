/// Deprecated support for parsing
/// Dart [language version](https://dart.dev/to/language-version) strings.
///
/// This library will be removed in a future release.
/// Import `package:language_version/language_version.dart` and use
/// [LanguageVersion.parse] or [LanguageVersion.tryParse] instead.
///
/// @docImport 'language_version.dart';
@Deprecated(
  'Import package:language_version/language_version.dart and use '
  'LanguageVersion.parse or LanguageVersion.tryParse instead.',
)
library;

export 'src/parse.dart'
    show
        LanguageVersionFormatException,
        parseLanguageVersion,
        tryParseLanguageVersion;
