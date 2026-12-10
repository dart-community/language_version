## 0.1.2-wip

- Added `LanguageVersion.parse` and `LanguageVersion.tryParse` to parse
  language version strings directly from `LanguageVersion`.
- Exported `LanguageVersionFormatException` from
  `package:language_version/language_version.dart` as well as `parse.dart`.
- Documented `package:language_version/parse.dart` along with
  `parseLanguageVersion` and `tryParseLanguageVersion` as deprecated.
  Use `LanguageVersion.parse` and `LanguageVersion.tryParse` instead.
  They aren't annotated with `@Deprecated` yet,
  so they don't cause deprecation warnings,
  but they'll be removed in a future release.

## 0.1.1

- Require Dart 3.10 or later.
- Fixed parsing of version numbers too large for a 64-bit integer.
  On native platforms, `parseLanguageVersion` threw a
  plain `FormatException` instead of a `LanguageVersionFormatException`,
  and `tryParseLanguageVersion` threw instead of returning `null`.

## 0.1.0

- Initial release of the package with support for a `LanguageVersion` type
  and parsing language version strings with `parseLanguageVersion`.
