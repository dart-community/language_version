import 'package:language_version/language_version.dart';
// ignore: deprecated_member_use_from_same_package
import 'package:language_version/parse.dart';
import 'package:test/test.dart';

typedef _ValidParseCase = ({
  String description,
  String input,
  int major,
  int minor,
});

typedef _InvalidParseCase = ({
  String description,
  String input,
  String message,
  int offset,
});

const List<_ValidParseCase> _validCases = [
  (
    description: 'parses simple valid version',
    input: '2.19',
    major: 2,
    minor: 19,
  ),
  (
    description: 'parses version with single digits',
    input: '1.0',
    major: 1,
    minor: 0,
  ),
  (
    description: 'parses version with multiple digits',
    input: '123.456',
    major: 123,
    minor: 456,
  ),
  (
    description: 'parses version with zero values',
    input: '0.0',
    major: 0,
    minor: 0,
  ),
  (
    description: 'parses maximum allowed values',
    input: '${LanguageVersion.maxValue}.${LanguageVersion.maxValue}',
    major: LanguageVersion.maxValue,
    minor: LanguageVersion.maxValue,
  ),
];

const _majorRangeMessage =
    'Major version must be between '
    '${LanguageVersion.minValue} and ${LanguageVersion.maxValue}';

const _minorRangeMessage =
    'Minor version must be between '
    '${LanguageVersion.minValue} and ${LanguageVersion.maxValue}';

const Map<String, List<_InvalidParseCase>> _invalidCasesByGroup = {
  'empty string': [
    (
      description: 'empty string',
      input: '',
      message: "Language version can't be empty",
      offset: 0,
    ),
  ],
  'major version errors': [
    (
      description: 'when major version missing',
      input: '.5',
      message: 'Expected digit at start of major version',
      offset: 0,
    ),
    (
      description: 'when major version starts with non-digit',
      input: 'a.5',
      message: 'Expected digit at start of major version',
      offset: 0,
    ),
    (
      description: 'for leading zeros in major version',
      input: '01.5',
      message: 'Major version has unnecessary leading zeros',
      offset: 0,
    ),
    (
      description: 'for multiple leading zeros in major version',
      input: '001.5',
      message: 'Major version has unnecessary leading zeros',
      offset: 0,
    ),
    (
      description: 'when major version above maximum',
      input: '${LanguageVersion.maxValue + 1}.0',
      message: _majorRangeMessage,
      offset: 0,
    ),
    (
      description: 'when major version exceeds the 64-bit integer range',
      input: '99999999999999999999.0',
      message: _majorRangeMessage,
      offset: 0,
    ),
    (
      description: 'for major version first when both are above maximum',
      input: '${LanguageVersion.maxValue + 1}.${LanguageVersion.maxValue + 1}',
      message: _majorRangeMessage,
      offset: 0,
    ),
  ],
  'dot separator errors': [
    (
      description: 'when dot is missing',
      input: '25',
      message: 'Expected "." after major version',
      offset: 2,
    ),
    (
      description: 'when dot is replaced with other character',
      input: '2,5',
      message: 'Expected "." after major version',
      offset: 1,
    ),
    (
      description: 'when space instead of dot',
      input: '2 5',
      message: 'Expected "." after major version',
      offset: 1,
    ),
  ],
  'minor version errors': [
    (
      description: 'when minor version missing',
      input: '2.',
      message: 'Expected digit at start of minor version',
      offset: 2,
    ),
    (
      description: 'when minor version starts with non-digit',
      input: '2.a',
      message: 'Expected digit at start of minor version',
      offset: 2,
    ),
    (
      description: 'for leading zeros in minor version',
      input: '2.01',
      message: 'Minor version has unnecessary leading zeros',
      offset: 2,
    ),
    (
      description: 'for multiple leading zeros in minor version',
      input: '2.001',
      message: 'Minor version has unnecessary leading zeros',
      offset: 2,
    ),
    (
      description: 'when minor version above maximum',
      input: '0.${LanguageVersion.maxValue + 1}',
      message: _minorRangeMessage,
      offset: 2,
    ),
    (
      description: 'when minor version exceeds the 64-bit integer range',
      input: '0.99999999999999999999',
      message: _minorRangeMessage,
      offset: 2,
    ),
  ],
  'unexpected characters': [
    (
      description: 'for trailing characters',
      input: '2.5abc',
      message: 'Unexpected character after minor version',
      offset: 3,
    ),
    (
      description: 'for trailing characters before checking version ranges',
      input: '99999999999999999999.5x',
      message: 'Unexpected character after minor version',
      offset: 22,
    ),
    (
      description: 'for trailing space',
      input: '2.5 ',
      message: 'Unexpected character after minor version',
      offset: 3,
    ),
    (
      description: 'for leading space',
      input: ' 2.5',
      message: 'Expected digit at start of major version',
      offset: 0,
    ),
    (
      description: 'for embedded spaces',
      input: '2 . 5',
      message: 'Expected "." after major version',
      offset: 1,
    ),
    (
      description: 'for multiple dots',
      input: '2.5.1',
      message: 'Unexpected character after minor version',
      offset: 3,
    ),
    (
      description: 'for special characters',
      input: '2.5-beta',
      message: 'Unexpected character after minor version',
      offset: 3,
    ),
  ],
  'signs and prefixes': [
    (
      description: 'for leading plus sign in major version',
      input: '+2.5',
      message: 'Expected digit at start of major version',
      offset: 0,
    ),
    (
      description: 'for leading minus sign in major version',
      input: '-2.5',
      message: 'Expected digit at start of major version',
      offset: 0,
    ),
    (
      description: 'for plus sign in minor version',
      input: '2.+5',
      message: 'Expected digit at start of minor version',
      offset: 2,
    ),
    (
      description: 'for minus sign in minor version',
      input: '2.-5',
      message: 'Expected digit at start of minor version',
      offset: 2,
    ),
    (
      description: 'for version prefix',
      input: 'v2.5',
      message: 'Expected digit at start of major version',
      offset: 0,
    ),
  ],
};

void _registerParseSuite({
  required String parseLabel,
  required String tryParseLabel,
  required LanguageVersion Function(String) parse,
  required LanguageVersion? Function(String) tryParse,
}) {
  group(parseLabel, () {
    group('valid inputs', () {
      for (final testCase in _validCases) {
        test(testCase.description, () {
          final version = parse(testCase.input);
          expect(version.major, equals(testCase.major));
          expect(version.minor, equals(testCase.minor));
          expect(version.toString(), equals(testCase.input));
        });
      }
    });

    for (final entry in _invalidCasesByGroup.entries) {
      group(entry.key, () {
        for (final testCase in entry.value) {
          test('throws exception ${testCase.description}', () {
            expect(
              () => parse(testCase.input),
              throwsA(
                isA<LanguageVersionFormatException>()
                    .having(
                      (e) => e.message,
                      'message',
                      equals(testCase.message),
                    )
                    .having((e) => e.source, 'source', equals(testCase.input))
                    .having((e) => e.offset, 'offset', equals(testCase.offset)),
              ),
            );
          });
        }
      });
    }
  });

  group(tryParseLabel, () {
    group('valid inputs', () {
      for (final testCase in _validCases) {
        test(testCase.description, () {
          expect(
            tryParse(testCase.input),
            isA<LanguageVersion>()
                .having((v) => v.major, 'major', equals(testCase.major))
                .having((v) => v.minor, 'minor', equals(testCase.minor)),
          );
        });
      }
    });

    for (final entry in _invalidCasesByGroup.entries) {
      group(entry.key, () {
        for (final testCase in entry.value) {
          test('returns null ${testCase.description}', () {
            expect(tryParse(testCase.input), isNull);
          });
        }
      });
    }
  });
}

void main() {
  _registerParseSuite(
    parseLabel: 'LanguageVersion.parse',
    tryParseLabel: 'LanguageVersion.tryParse',
    parse: LanguageVersion.parse,
    tryParse: LanguageVersion.tryParse,
  );

  _registerParseSuite(
    parseLabel: 'parseLanguageVersion (deprecated)',
    tryParseLabel: 'tryParseLanguageVersion (deprecated)',
    // ignore: deprecated_member_use_from_same_package
    parse: parseLanguageVersion,
    // ignore: deprecated_member_use_from_same_package
    tryParse: tryParseLanguageVersion,
  );

  group('LanguageVersionFormatException', () {
    test('implements FormatException', () {
      const exception = LanguageVersionFormatException(
        'Test message',
        source: 'test source',
        offset: 5,
      );

      expect(exception, isA<FormatException>());
    });

    test('stores message, source, and offset correctly', () {
      const exception = LanguageVersionFormatException(
        'Test message',
        source: 'test source',
        offset: 5,
      );

      expect(exception.message, equals('Test message'));
      expect(exception.source, equals('test source'));
      expect(exception.offset, equals(5));
    });

    test('toString formats correctly', () {
      const exception = LanguageVersionFormatException(
        'Test message',
        source: 'test source',
        offset: 5,
      );

      expect(
        exception.toString(),
        equals(
          'LanguageVersionFormatException: '
          'Test message (at character 6)',
        ),
      );
    });

    test('toString shows correct character position (1-indexed)', () {
      const exception1 = LanguageVersionFormatException(
        'Error at start',
        source: 'source',
        offset: 0,
      );
      expect(
        exception1.toString(),
        equals(
          'LanguageVersionFormatException: '
          'Error at start (at character 1)',
        ),
      );

      const exception2 = LanguageVersionFormatException(
        'Error at position 10',
        source: 'source',
        offset: 9,
      );
      expect(
        exception2.toString(),
        equals(
          'LanguageVersionFormatException: '
          'Error at position 10 (at character 10)',
        ),
      );
    });
  });
}
