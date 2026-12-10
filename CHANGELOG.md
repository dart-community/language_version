## 0.1.2-wip

## 0.1.1

- Require Dart 3.10 or later.
- Fixed parsing of version numbers too large for a 64-bit integer.
  On native platforms, `parseLanguageVersion` threw a
  plain `FormatException` instead of a `LanguageVersionFormatException`,
  and `tryParseLanguageVersion` threw instead of returning `null`.

## 0.1.0

- Initial release of the package with support for a `LanguageVersion` type
  and parsing language version strings with `parseLanguageVersion`.
