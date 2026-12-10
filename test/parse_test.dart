import 'package:language_version/language_version.dart';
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
  (
    description: 'parses maximum major with zero minor',
    input: '${LanguageVersion.maxValue}.0',
    major: LanguageVersion.maxValue,
    minor: 0,
  ),
  (
    description: 'parses zero major with maximum minor',
    input: '0.${LanguageVersion.maxValue}',
    major: 0,
    minor: LanguageVersion.maxValue,
  ),
];

const _majorRangeMessage =
    'Major version must be between '
    '${LanguageVersion.minValue} and ${LanguageVersion.maxValue}';

const _minorRangeMessage =
    'Minor version must be between '
    '${LanguageVersion.minValue} and ${LanguageVersion.maxValue}';

final Map<String, List<_InvalidParseCase>> _invalidCasesByGroup = {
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
      description: 'for single dot',
      input: '.',
      message: 'Expected digit at start of major version',
      offset: 0,
    ),
    (
      description: 'for double dot',
      input: '..',
      message: 'Expected digit at start of major version',
      offset: 0,
    ),
    (
      description: 'when major version missing with zero minor version',
      input: '.0',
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
      description: 'for repeated zeros in major version with zero minor',
      input: '00.0',
      message: 'Major version has unnecessary leading zeros',
      offset: 0,
    ),
    (
      description: 'for repeated zeros in major version',
      input: '00.5',
      message: 'Major version has unnecessary leading zeros',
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
      description: 'when major version reaches maximum before its last digit',
      input: '${LanguageVersion.maxValue}0.0',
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
      description: 'when major version exceeds double.maxFinite',
      input: '${'9' * 400}.0',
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
      description: 'when minor version missing after zero major',
      input: '0.',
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
      description: 'for repeated zeros in minor version',
      input: '2.00',
      message: 'Minor version has unnecessary leading zeros',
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
      description:
          'for leading zeros in minor version before checking major range',
      input: '99999999999999999999.01',
      message: 'Minor version has unnecessary leading zeros',
      offset: 21,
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
    (
      description: 'when minor version exceeds double.maxFinite',
      input: '0.${'9' * 400}',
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
      description: 'for leading tab',
      input: '\t2.5',
      message: 'Expected digit at start of major version',
      offset: 0,
    ),
    (
      description: 'for trailing newline',
      input: '2.5\n',
      message: 'Unexpected character after minor version',
      offset: 3,
    ),
    (
      description: 'for embedded newline',
      input: '2\n.5',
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
  'non-ASCII characters': [
    (
      description: 'for Arabic-Indic digits',
      input: '٢.٥',
      message: 'Expected digit at start of major version',
      offset: 0,
    ),
    (
      description: 'for fullwidth digits',
      input: '２.５',
      message: 'Expected digit at start of major version',
      offset: 0,
    ),
    (
      description: 'for Arabic-Indic digit in minor version',
      input: '2.٢',
      message: 'Expected digit at start of minor version',
      offset: 2,
    ),
    (
      description: 'for surrogate pair in major version',
      input: '😀.5',
      message: 'Expected digit at start of major version',
      offset: 0,
    ),
    (
      description: 'for surrogate pair in minor version',
      input: '2.😀',
      message: 'Expected digit at start of minor version',
      offset: 2,
    ),
    (
      description: 'for trailing surrogate pair after minor version',
      input: '2.5😀',
      message: 'Unexpected character after minor version',
      offset: 3,
    ),
  ],
  'ASCII characters adjacent to digits': [
    (
      description: 'for slash at start of major version',
      input: '/.5',
      message: 'Expected digit at start of major version',
      offset: 0,
    ),
    (
      description: 'for colon at start of major version',
      input: ':.5',
      message: 'Expected digit at start of major version',
      offset: 0,
    ),
    (
      description: 'for slash after major version digit',
      input: '2/5',
      message: 'Expected "." after major version',
      offset: 1,
    ),
    (
      description: 'for colon after major version digit',
      input: '2:5',
      message: 'Expected "." after major version',
      offset: 1,
    ),
    (
      description: 'for slash at start of minor version',
      input: '2./',
      message: 'Expected digit at start of minor version',
      offset: 2,
    ),
    (
      description: 'for colon after minor version digit',
      input: '2.5:',
      message: 'Unexpected character after minor version',
      offset: 3,
    ),
  ],
};

/// Matches a function that throws a [LanguageVersionFormatException]
/// whose `toString()` is [description].
Matcher _throwsDescribedAs(String description) => throwsA(
  isA<LanguageVersionFormatException>().having(
    (e) => e.toString(),
    'toString()',
    equals(description),
  ),
);

void main() {
  group('LanguageVersion.parse', () {
    group('valid inputs', () {
      for (final testCase in _validCases) {
        test(testCase.description, () {
          final version = LanguageVersion.parse(testCase.input);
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
              () => LanguageVersion.parse(testCase.input),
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

  group('LanguageVersion.tryParse', () {
    group('valid inputs', () {
      for (final testCase in _validCases) {
        test(testCase.description, () {
          expect(
            LanguageVersion.tryParse(testCase.input),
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
            expect(LanguageVersion.tryParse(testCase.input), isNull);
          });
        }
      });
    }
  });

  group('LanguageVersionFormatException', () {
    test('implements FormatException', () {
      expect(
        () => LanguageVersion.parse('2.x'),
        throwsA(isA<FormatException>()),
      );
    });

    test('toString formats correctly', () {
      expect(
        () => LanguageVersion.parse('2.x'),
        _throwsDescribedAs(
          'LanguageVersionFormatException: '
          'Expected digit at start of minor version (at character 3)',
        ),
      );
    });

    test('toString omits character position when source is empty', () {
      expect(
        () => LanguageVersion.parse(''),
        _throwsDescribedAs(
          "LanguageVersionFormatException: Language version can't be empty",
        ),
      );
    });

    test('toString shows correct character position (1-indexed)', () {
      expect(
        () => LanguageVersion.parse('x.5'),
        _throwsDescribedAs(
          'LanguageVersionFormatException: '
          'Expected digit at start of major version (at character 1)',
        ),
      );
      expect(
        () => LanguageVersion.parse('123456789x'),
        _throwsDescribedAs(
          'LanguageVersionFormatException: '
          'Expected "." after major version (at character 10)',
        ),
      );
    });

    test('toString shows correct character position at end of source', () {
      expect(
        () => LanguageVersion.parse('2.'),
        _throwsDescribedAs(
          'LanguageVersionFormatException: '
          'Expected digit at start of minor version (at character 3)',
        ),
      );
      expect(
        () => LanguageVersion.parse('25'),
        _throwsDescribedAs(
          'LanguageVersionFormatException: '
          'Expected "." after major version (at character 3)',
        ),
      );
    });
  });
}
