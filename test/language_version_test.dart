import 'package:language_version/language_version.dart';
import 'package:test/test.dart';

const _minVersion = LanguageVersion.literal(
  LanguageVersion.minValue,
  LanguageVersion.minValue,
);

const _maxVersion = LanguageVersion.literal(
  LanguageVersion.maxValue,
  LanguageVersion.maxValue,
);

/// Matches a [RangeError] for the version number named [name]
/// being the out-of-range [invalidValue].
Matcher _throwsRangeErrorFor(String name, int invalidValue) => throwsA(
  isA<RangeError>()
      .having((e) => e.name, 'name', equals(name))
      .having((e) => e.invalidValue, 'invalidValue', equals(invalidValue))
      .having((e) => e.start, 'start', equals(LanguageVersion.minValue))
      .having((e) => e.end, 'end', equals(LanguageVersion.maxValue)),
);

/// Matches an [AssertionError] for the version number labeled [label]
/// being the out-of-range [invalidValue].
Matcher _throwsAssertionErrorFor(String label, int invalidValue) => throwsA(
  isA<AssertionError>().having(
    (e) => e.message,
    'message',
    equals(
      '$label version must be between '
      '${LanguageVersion.minValue} and ${LanguageVersion.maxValue}, inclusive, '
      'but was $invalidValue',
    ),
  ),
);

void main() {
  group('LanguageVersion', () {
    group('constants', () {
      test('minValue is 0', () {
        expect(LanguageVersion.minValue, equals(0));
      });

      test('maxValue is 0x7FFFFFFF', () {
        expect(LanguageVersion.maxValue, equals(0x7FFFFFFF));
      });
    });

    group('unnamed constructor', () {
      test('creates instance with valid major and minor versions', () {
        final version = LanguageVersion(2, 19);
        expect(version.major, equals(2));
        expect(version.minor, equals(19));
      });

      test('creates instance at minValue and maxValue boundaries', () {
        for (final (major, minor) in [
          (LanguageVersion.minValue, LanguageVersion.minValue),
          (LanguageVersion.maxValue, LanguageVersion.maxValue),
          (LanguageVersion.minValue, LanguageVersion.maxValue),
          (LanguageVersion.maxValue, LanguageVersion.minValue),
        ]) {
          final version = LanguageVersion(major, minor);
          expect(version.major, equals(major));
          expect(version.minor, equals(minor));
        }
      });

      test('throws RangeError naming major when major is below minValue', () {
        expect(
          () => LanguageVersion(LanguageVersion.minValue - 1, 0),
          _throwsRangeErrorFor('major', LanguageVersion.minValue - 1),
        );
      });

      test('throws RangeError naming major when major exceeds maxValue', () {
        expect(
          () => LanguageVersion(LanguageVersion.maxValue + 1, 0),
          _throwsRangeErrorFor('major', LanguageVersion.maxValue + 1),
        );
      });

      test('throws RangeError naming minor when minor is below minValue', () {
        expect(
          () => LanguageVersion(0, LanguageVersion.minValue - 1),
          _throwsRangeErrorFor('minor', LanguageVersion.minValue - 1),
        );
      });

      test('throws RangeError naming minor when minor exceeds maxValue', () {
        expect(
          () => LanguageVersion(0, LanguageVersion.maxValue + 1),
          _throwsRangeErrorFor('minor', LanguageVersion.maxValue + 1),
        );
      });

      test(
        'throws RangeError naming major first when both are below minValue',
        () {
          expect(
            () => LanguageVersion(
              LanguageVersion.minValue - 1,
              LanguageVersion.minValue - 1,
            ),
            _throwsRangeErrorFor('major', LanguageVersion.minValue - 1),
          );
        },
      );

      test(
        'throws RangeError naming major first when both exceed maxValue',
        () {
          expect(
            () => LanguageVersion(
              LanguageVersion.maxValue + 1,
              LanguageVersion.maxValue + 1,
            ),
            _throwsRangeErrorFor('major', LanguageVersion.maxValue + 1),
          );
        },
      );
    });

    group('literal constructor', () {
      test('creates instance with valid major and minor versions', () {
        const version = LanguageVersion.literal(2, 19);
        expect(version.major, equals(2));
        expect(version.minor, equals(19));
      });

      test('creates instance with minimum values', () {
        const version = LanguageVersion.literal(
          LanguageVersion.minValue,
          LanguageVersion.minValue,
        );
        expect(version.major, equals(0));
        expect(version.minor, equals(0));
      });

      test('creates instance with maximum values', () {
        const version = LanguageVersion.literal(
          LanguageVersion.maxValue,
          LanguageVersion.maxValue,
        );
        expect(version.major, equals(0x7FFFFFFF));
        expect(version.minor, equals(0x7FFFFFFF));
      });

      test('creates instance with mixed min/max values', () {
        const version1 = LanguageVersion.literal(
          LanguageVersion.minValue,
          LanguageVersion.maxValue,
        );
        expect(version1.major, equals(0));
        expect(version1.minor, equals(0x7FFFFFFF));

        const version2 = LanguageVersion.literal(
          LanguageVersion.maxValue,
          LanguageVersion.minValue,
        );
        expect(version2.major, equals(0x7FFFFFFF));
        expect(version2.minor, equals(0));
      });

      test('canonicalizes identical constant instances', () {
        expect(
          identical(
            const LanguageVersion.literal(3, 5),
            const LanguageVersion.literal(3, 5),
          ),
          isTrue,
        );
      });

      // These deliberately invoke the constructor without `const`,
      // which the analyzer warns about, to test the assertion fallback.
      // With `const`, out-of-range values are compile-time errors instead.
      group('without const', () {
        test('asserts on negative major version', () {
          expect(
            // ignore: non_const_argument_for_const_parameter
            () => LanguageVersion.literal(-1, 0),
            _throwsAssertionErrorFor('Major', -1),
          );
        });

        test('asserts on negative minor version', () {
          expect(
            // ignore: non_const_argument_for_const_parameter
            () => LanguageVersion.literal(0, -1),
            _throwsAssertionErrorFor('Minor', -1),
          );
        });

        test('asserts on major version exceeding maxValue', () {
          expect(
            // ignore: non_const_argument_for_const_parameter
            () => LanguageVersion.literal(LanguageVersion.maxValue + 1, 0),
            _throwsAssertionErrorFor('Major', LanguageVersion.maxValue + 1),
          );
        });

        test('asserts on minor version exceeding maxValue', () {
          expect(
            // ignore: non_const_argument_for_const_parameter
            () => LanguageVersion.literal(0, LanguageVersion.maxValue + 1),
            _throwsAssertionErrorFor('Minor', LanguageVersion.maxValue + 1),
          );
        });
      });
    });

    test('normalizes negative zero in either version number', () {
      // When compiled to JavaScript, negating an integer `0` produces `-0`.
      // Parsing keeps the compiler from folding it into a constant.
      final negativeZero = -int.parse('0');
      final pairs = [
        (
          LanguageVersion(negativeZero, 5),
          const LanguageVersion.literal(0, 5),
        ),
        (
          LanguageVersion(3, negativeZero),
          const LanguageVersion.literal(3, 0),
        ),
        (
          const LanguageVersion.literal(-0, -0),
          const LanguageVersion.literal(0, 0),
        ),
      ];

      for (final (version, expected) in pairs) {
        expect(version.major.isNegative, isFalse);
        expect(version.minor.isNegative, isFalse);
        expect(version, equals(expected));
        expect(version.toString(), equals(expected.toString()));
        expect(LanguageVersion.parse(version.toString()), equals(version));
        expect(version.compareTo(expected), isZero);
        expect(expected.compareTo(version), isZero);
        expect(version > expected, isFalse);
        expect(expected < version, isFalse);
      }
    });

    group('toString', () {
      test('formats version as major.minor', () {
        expect(const LanguageVersion.literal(2, 19).toString(), equals('2.19'));
        expect(const LanguageVersion.literal(3, 0).toString(), equals('3.0'));
        expect(const LanguageVersion.literal(0, 0).toString(), equals('0.0'));
        expect(const LanguageVersion.literal(10, 5).toString(), equals('10.5'));
      });

      test('formats edge case values correctly', () {
        expect(_maxVersion.toString(), equals('2147483647.2147483647'));
      });
    });

    group('compareTo', () {
      test('returns 0 for equal versions', () {
        const v1 = LanguageVersion.literal(2, 19);
        const v2 = LanguageVersion.literal(2, 19);
        expect(v1.compareTo(v2), equals(0));
      });

      test('compares by major version first', () {
        const v1 = LanguageVersion.literal(3, 0);
        const v2 = LanguageVersion.literal(2, 19);
        expect(v1.compareTo(v2), isPositive);
        expect(v2.compareTo(v1), isNegative);
      });

      test('compares by minor version when major versions are equal', () {
        const v1 = LanguageVersion.literal(2, 20);
        const v2 = LanguageVersion.literal(2, 19);
        expect(v1.compareTo(v2), isPositive);
        expect(v2.compareTo(v1), isNegative);
      });

      test('handles edge cases correctly', () {
        expect(_minVersion.compareTo(_maxVersion), isNegative);
        expect(_maxVersion.compareTo(_minVersion), isPositive);
        expect(_minVersion.compareTo(_minVersion), isZero);
        expect(_maxVersion.compareTo(_maxVersion), isZero);
      });

      test('supports sorting lists with Comparable', () {
        final versions = [
          const LanguageVersion.literal(3, 5),
          const LanguageVersion.literal(2, 12),
          const LanguageVersion.literal(3, 0),
          const LanguageVersion.literal(2, 19),
        ];
        versions.sort();
        expect(
          versions,
          equals([
            const LanguageVersion.literal(2, 12),
            const LanguageVersion.literal(2, 19),
            const LanguageVersion.literal(3, 0),
            const LanguageVersion.literal(3, 5),
          ]),
        );
      });
    });

    group('equality and hashCode', () {
      test('equal versions are equal', () {
        const v1 = LanguageVersion.literal(2, 19);
        const v2 = LanguageVersion.literal(2, 19);
        expect(v1, equals(v2));
        expect(v1.hashCode, equals(v2.hashCode));
      });

      test('runtime and literal versions with same numbers are equal', () {
        final runtime = LanguageVersion(2, 19);
        const literal = LanguageVersion.literal(2, 19);
        expect(runtime, equals(literal));
        expect(runtime.hashCode, equals(literal.hashCode));
      });

      test('identical instances are equal', () {
        const v1 = LanguageVersion.literal(2, 19);
        expect(v1, equals(v1));
      });

      test('versions with different major versions are not equal', () {
        const v1 = LanguageVersion.literal(2, 19);
        const v2 = LanguageVersion.literal(3, 19);
        expect(v1, isNot(equals(v2)));
      });

      test('versions with different minor versions are not equal', () {
        const v1 = LanguageVersion.literal(2, 19);
        const v2 = LanguageVersion.literal(2, 20);
        expect(v1, isNot(equals(v2)));
      });

      test('deduplicates equal versions in Sets', () {
        final versions = {
          LanguageVersion(3, 5),
          const LanguageVersion.literal(3, 5),
          LanguageVersion.parse('3.5'),
          const LanguageVersion.literal(3, 6),
        };
        expect(versions, hasLength(2));
        expect(versions, contains(const LanguageVersion.literal(3, 5)));
        expect(versions, contains(const LanguageVersion.literal(3, 6)));
      });

      test('supports Map key lookup across construction methods', () {
        final labels = {
          const LanguageVersion.literal(2, 12): 'null safety',
          LanguageVersion(3, 0): 'Dart 3',
        };
        expect(labels[LanguageVersion(2, 12)], equals('null safety'));
        expect(labels[LanguageVersion.parse('2.12')], equals('null safety'));
        expect(labels[const LanguageVersion.literal(3, 0)], equals('Dart 3'));
        expect(labels[const LanguageVersion.literal(3, 5)], isNull);
      });

      test('version is not equal to non-LanguageVersion objects', () {
        const version = LanguageVersion.literal(2, 19);
        expect(version, isNot(equals('2.19')));
        expect(version, isNot(equals(219)));
        expect(version, isNot(equals(null)));
      });
    });

    group('comparison operators', () {
      const v1_0 = LanguageVersion.literal(1, 0);
      const v1_5 = LanguageVersion.literal(1, 5);
      const v2_0 = LanguageVersion.literal(2, 0);
      const v2_5 = LanguageVersion.literal(2, 5);

      group('< operator', () {
        test('returns true when less than', () {
          expect(v1_0 < v2_0, isTrue);
          expect(v1_0 < v1_5, isTrue);
          expect(v1_5 < v2_0, isTrue);
        });

        test('returns false when equal or greater', () {
          expect(v2_0 < v1_0, isFalse);
          expect(v1_0 < v1_0, isFalse);
          expect(v2_5 < v2_0, isFalse);
        });
      });

      group('<= operator', () {
        test('returns true when less than or equal', () {
          expect(v1_0 <= v2_0, isTrue);
          expect(v1_0 <= v1_5, isTrue);
          expect(v1_0 <= v1_0, isTrue);
        });

        test('returns false when greater', () {
          expect(v2_0 <= v1_0, isFalse);
          expect(v2_5 <= v2_0, isFalse);
        });
      });

      group('> operator', () {
        test('returns true when greater than', () {
          expect(v2_0 > v1_0, isTrue);
          expect(v1_5 > v1_0, isTrue);
          expect(v2_0 > v1_5, isTrue);
        });

        test('returns false when equal or less', () {
          expect(v1_0 > v2_0, isFalse);
          expect(v1_0 > v1_0, isFalse);
          expect(v2_0 > v2_5, isFalse);
        });
      });

      group('>= operator', () {
        test('returns true when greater than or equal', () {
          expect(v2_0 >= v1_0, isTrue);
          expect(v1_5 >= v1_0, isTrue);
          expect(v1_0 >= v1_0, isTrue);
        });

        test('returns false when less', () {
          expect(v1_0 >= v2_0, isFalse);
          expect(v2_0 >= v2_5, isFalse);
        });
      });

      test('operators work with edge values', () {
        expect(_minVersion < _maxVersion, isTrue);
        expect(_minVersion <= _maxVersion, isTrue);
        expect(_maxVersion > _minVersion, isTrue);
        expect(_maxVersion >= _minVersion, isTrue);

        expect(_minVersion >= _minVersion, isTrue);
        expect(_minVersion <= _minVersion, isTrue);
        expect(_maxVersion >= _maxVersion, isTrue);
        expect(_maxVersion <= _maxVersion, isTrue);
      });
    });

    group('pattern matching', () {
      test('supports object destructuring', () {
        final LanguageVersion(:major, :minor) = LanguageVersion.parse('3.5');
        expect(major, equals(3));
        expect(minor, equals(5));
      });

      test('supports switch constant and object patterns', () {
        String describe(LanguageVersion version) => switch (version) {
          const LanguageVersion.literal(2, 12) => 'null safety',
          LanguageVersion(major: 3, minor: >= 5) => 'Dart 3.5+',
          LanguageVersion(:final major) when major < 2 => 'pre-Dart 2',
          _ => 'other',
        };

        expect(describe(LanguageVersion(2, 12)), equals('null safety'));
        expect(
          describe(const LanguageVersion.literal(3, 5)),
          equals('Dart 3.5+'),
        );
        expect(describe(LanguageVersion.parse('3.13')), equals('Dart 3.5+'));
        expect(
          describe(const LanguageVersion.literal(1, 24)),
          equals('pre-Dart 2'),
        );
        expect(describe(const LanguageVersion.literal(3, 4)), equals('other'));
      });
    });

    group('round-trip', () {
      test('parse and tryParse round-trip through toString', () {
        const versions = <LanguageVersion>[
          .literal(0, 0),
          .literal(2, 19),
          .literal(3, 0),
          .literal(10, 5),
          .literal(LanguageVersion.minValue, LanguageVersion.maxValue),
          .literal(LanguageVersion.maxValue, LanguageVersion.minValue),
          _maxVersion,
        ];

        for (final version in versions) {
          final formatted = version.toString();
          expect(LanguageVersion.parse(formatted), equals(version));
          expect(LanguageVersion.tryParse(formatted), equals(version));
        }
      });
    });
  });
}
