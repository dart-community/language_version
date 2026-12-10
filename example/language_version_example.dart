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
  } else {
    print(
      'Failed to extract a valid language version from '
      "the SDK version '$currentSdkVersion'.",
    );
  }
}
