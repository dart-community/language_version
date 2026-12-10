/// Support for parsing
/// Dart [language version](https://dart.dev/to/language-version) strings.
///
/// To parse a string such as `3.5` into a [LanguageVersion],
/// use [parseLanguageVersion] or [tryParseLanguageVersion].
///
/// @docImport 'language_version.dart';
library;

import 'src/parse.dart';

export 'src/parse.dart'
    show
        LanguageVersionFormatException,
        parseLanguageVersion,
        tryParseLanguageVersion;
