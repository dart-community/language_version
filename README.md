A package for creating, parsing, comparing, and sharing
Dart [language versions](https://dart.dev/to/language-version).

## Installation

To use `package:language_version` and access its language version support,
first add it as a dependency in your `pubspec.yaml` file:

```shell
dart pub add language_version
```

## Usage

Import `package:language_version/language_version.dart` to
access `LanguageVersion` for
creating, parsing, comparing, and sharing language versions,
along with `LanguageVersionFormatException` for parse errors:

```dart
import 'package:language_version/language_version.dart';
```

### Create language versions

A language version consists of a `major` and `minor` version number,
each between `LanguageVersion.minValue` (`0`) and
`LanguageVersion.maxValue` (`0x7FFFFFFF`), inclusive.

To create a language version from version numbers known at compile time,
invoke `LanguageVersion.literal` with `const`.
An out-of-range value is then a compile-time error,
and the analyzer warns if `LanguageVersion.literal` is invoked without `const`.

To create a language version from version numbers only known at runtime,
invoke the unnamed `LanguageVersion` constructor instead.
It only checks the version numbers with assertions,
which don't run in release builds,
so check that values from external sources are in range first.
To create one from a string, [parse it](#parse-language-version-strings),
which always validates the version numbers.

In a future release, the unnamed `LanguageVersion` constructor
will no longer be `const` and will throw a `RangeError` if
either version number is out of range.
To prepare, switch every constant use of
the unnamed constructor to `LanguageVersion.literal`.

```dart
import 'package:language_version/language_version.dart';

// Create a constant language version for Dart 3.5:
const version = LanguageVersion.literal(3, 5);

// Access the major and minor version numbers and the string representation:
print('Major version number: ${version.major}'); // Major version number: 3
print('Minor version number: ${version.minor}'); // Minor version number: 5
print('Language version: $version'); // Language version: 3.5

// Create a language version from values only known at runtime:
final nextVersion = LanguageVersion(version.major, version.minor + 1);
print('Next language version: $nextVersion'); // Next language version: 3.6
```

### Compare language versions

Language versions can be compared using the standard
equality and comparison operators:

```dart
const version2_12 = LanguageVersion.literal(2, 12);
const version3_0 = LanguageVersion.literal(3, 0);
const version3_5 = LanguageVersion.literal(3, 5);
const currentLanguageVersion = LanguageVersion.literal(3, 9);

// Check for equality:
if (version2_12 != currentLanguageVersion) {
  print('$version2_12 is not the current language version.');
}

if (LanguageVersion.parse('3.5') == version3_5) {
  print('Language versions with the same version numbers are equal.');
}

// Compare different language versions:
if (version3_0 > version2_12) {
  print('Language version $version3_0 is newer than $version2_12.');
}

if (version3_5 >= version3_0) {
  print('Language version $version3_5 is at least as new as $version3_0.');
}

// Check if a language version meets a minimum requirement:
const nullAwareElementsLanguageVersion = LanguageVersion.literal(3, 8);

if (currentLanguageVersion >= nullAwareElementsLanguageVersion) {
  print('Null-aware collection elements are supported!');
}

// Language versions are Comparable, so they can be sorted directly:
final versions = [version3_5, version2_12, version3_0];
versions.sort();
print(versions); // [2.12, 3.0, 3.5]
```

### Parse language version strings

To parse a language version from a string,
use `LanguageVersion.parse`:

```dart
import 'package:language_version/language_version.dart';

// Parse a valid version string.
final version = LanguageVersion.parse('3.5');
print('Parsed language version: $version'); // Parsed language version: 3.5

// An invalid format or out-of-range version numbers
// result in an exception being thrown.
try {
  final invalidVersion = LanguageVersion.parse('3.5.1');
} on LanguageVersionFormatException catch (e) {
  print('Invalid format: ${e.message}');
}
```

`LanguageVersion.parse` and `LanguageVersion.tryParse` only accept
the canonical `major.minor` form that `toString()` produces,
with both version numbers in range.
Leading zeros (except in `0` itself), whitespace, signs,
prefixes, and extra components aren't allowed.
To accept other spellings,
such as the leading zeros allowed in `// @dart = 02.19` comments,
normalize them to the canonical form before parsing.

If you don't care about the reason for a parse failure,
you can use `LanguageVersion.tryParse`, which instead
returns `null` if the input is invalid:

```dart
import 'package:language_version/language_version.dart';

final validVersionString = '2.19';
final validVersion = LanguageVersion.tryParse(validVersionString);
if (validVersion != null) {
  print('Successfully parsed language version: "$validVersion".');
}

final invalidVersionString = 'invalid';
final invalidVersion = LanguageVersion.tryParse(invalidVersionString);
if (invalidVersion == null) {
  print('Failed to parse language version from "$invalidVersionString".');
}

if (LanguageVersion.tryParse('3.0') case final languageVersion?) {
  print('Parsed language version: $languageVersion');
} else {
  print('Failed to parse language version.');
}
```

### Combined example

Here's a larger example that demonstrates
extracting a language version from the current SDK,
then parsing and checking for language feature support:

```dart
import 'dart:io' show Platform;

import 'package:language_version/language_version.dart';

void main() {
  // Extract language version from the current SDK.
  final currentSdkVersion = Platform.version;
  final extractedLanguageVersion = currentSdkVersion
      .split('.')
      .take(2)
      .join('.');

  if (LanguageVersion.tryParse(extractedLanguageVersion)
      case final languageVersion?) {
    print('Latest supported language version by this SDK: $languageVersion');

    // Check for null safety support.
    const nullSafetyVersion = LanguageVersion.literal(2, 12);
    if (languageVersion >= nullSafetyVersion) {
      print('This SDK supports Dart code with null safety!');
    }

    // Check for other features.
    const wildcardsVersion = LanguageVersion.literal(3, 7);
    if (languageVersion < wildcardsVersion) {
      print('This SDK does not support Dart code with wildcard variables.');
    }
  }
}
```
