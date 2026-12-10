## 1.0.0-wip

- **Breaking:** Removed `package:language_version/parse.dart` along with
  `parseLanguageVersion` and `tryParseLanguageVersion`,
  which were deprecated in 0.2.0.
  Import `package:language_version/language_version.dart` and
  use `LanguageVersion.parse` and `LanguageVersion.tryParse` instead.
- **Breaking:** Removed the public constructor of
  `LanguageVersionFormatException`.
- Added descriptive assertion messages for
  out-of-range version numbers passed to `LanguageVersion.literal`.
- Fixed version numbers of `-0` when compiled to JavaScript,
  which can result from negating an integer that's `0`.
  They're now stored as `0`. Previously, `compareTo` and
  the comparison operators ordered such a version before
  the otherwise identical version with `0`,
  even though `==` considered the two equal,
  and calling `toString()` on the version number returned `-0.0`.
- Require Dart 3.13 or later.
- Require `package:meta` 1.17.0 or later.

## 0.2.0

- **Breaking:** The unnamed `LanguageVersion` constructor is no longer `const`
  and now validates both version numbers at runtime, even in release builds,
  throwing a `RangeError` if either is out of range.
  Switch every constant use of the unnamed constructor to
  `LanguageVersion.literal`, which was added in 0.1.2.
- Deprecated `package:language_version/parse.dart` along with
  `parseLanguageVersion` and `tryParseLanguageVersion`,
  which were documented as deprecated in 0.1.2.
  They will be removed in a future release.
  Use `LanguageVersion.parse` and `LanguageVersion.tryParse` instead.
- Require Dart 3.11 or later.

## 0.1.2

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
- Added the `const` `LanguageVersion.literal` constructor for
  version numbers known at compile time.
  Out-of-range values are compile-time errors, and
  since it's annotated with `@literal` and `@mustBeConst`,
  the analyzer warns about non-`const` invocations and tear-offs.
- In a future release, the unnamed `LanguageVersion` constructor
  will no longer be `const` and will validate both version numbers at runtime,
  throwing a `RangeError` if either is out of range.
  To prepare, switch every constant use of
  the unnamed constructor to `LanguageVersion.literal`.

## 0.1.1

- Require Dart 3.10 or later.
- Fixed parsing of version numbers too large for a 64-bit integer.
  On native platforms, `parseLanguageVersion` threw a
  plain `FormatException` instead of a `LanguageVersionFormatException`,
  and `tryParseLanguageVersion` threw instead of returning `null`.

## 0.1.0

- Initial release of the package with support for a `LanguageVersion` type
  and parsing language version strings with `parseLanguageVersion`.
