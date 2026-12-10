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
        const version = LanguageVersion(2, 19);
        expect(version.major, equals(2));
        expect(version.minor, equals(19));
      });

      test('creates instance with minimum values', () {
        const version = LanguageVersion(
          LanguageVersion.minValue,
          LanguageVersion.minValue,
        );
        expect(version.major, equals(0));
        expect(version.minor, equals(0));
      });

      test('creates instance with maximum values', () {
        const version = LanguageVersion(
          LanguageVersion.maxValue,
          LanguageVersion.maxValue,
        );
        expect(version.major, equals(0x7FFFFFFF));
        expect(version.minor, equals(0x7FFFFFFF));
      });

      test('creates instance with mixed min/max values', () {
        const version1 = LanguageVersion(
          LanguageVersion.minValue,
          LanguageVersion.maxValue,
        );
        expect(version1.major, equals(0));
        expect(version1.minor, equals(0x7FFFFFFF));

        const version2 = LanguageVersion(
          LanguageVersion.maxValue,
          LanguageVersion.minValue,
        );
        expect(version2.major, equals(0x7FFFFFFF));
        expect(version2.minor, equals(0));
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

      test('errors with negative major version', () {
        expect(
          () => LanguageVersion(-1, 0),
          throwsA(isA<AssertionError>()),
        );
      });

      test('error with negative minor version', () {
        expect(
          () => LanguageVersion(0, -1),
          throwsA(isA<AssertionError>()),
        );
      });

      test('errors with major version exceeding maxValue', () {
        expect(
          () => LanguageVersion(LanguageVersion.maxValue + 1, 0),
          throwsA(isA<AssertionError>()),
        );
      });

      test('errors with minor version exceeding maxValue', () {
        expect(
          () => LanguageVersion(0, LanguageVersion.maxValue + 1),
          throwsA(isA<AssertionError>()),
        );
      });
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

      // These deliberately invoke the constructor without `const`,
      // which the analyzer warns about, to test the assertion fallback.
      // With `const`, out-of-range values are compile-time errors instead.
      group('without const', () {
        test('asserts on negative major version', () {
          expect(
            // ignore: non_const_argument_for_const_parameter
            () => LanguageVersion.literal(-1, 0),
            throwsA(isA<AssertionError>()),
          );
        });

        test('asserts on negative minor version', () {
          expect(
            // ignore: non_const_argument_for_const_parameter
            () => LanguageVersion.literal(0, -1),
            throwsA(isA<AssertionError>()),
          );
        });

        test('asserts on major version exceeding maxValue', () {
          expect(
            // ignore: non_const_argument_for_const_parameter
            () => LanguageVersion.literal(LanguageVersion.maxValue + 1, 0),
            throwsA(isA<AssertionError>()),
          );
        });

        test('asserts on minor version exceeding maxValue', () {
          expect(
            // ignore: non_const_argument_for_const_parameter
            () => LanguageVersion.literal(0, LanguageVersion.maxValue + 1),
            throwsA(isA<AssertionError>()),
          );
        });
      });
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
    });

    group('equality and hashCode', () {
      test('equal versions are equal', () {
        const v1 = LanguageVersion.literal(2, 19);
        const v2 = LanguageVersion.literal(2, 19);
        expect(v1, equals(v2));
        expect(v1.hashCode, equals(v2.hashCode));
      });

      test('runtime and literal versions with same numbers are equal', () {
        // Non-constant arguments create a separate instance at runtime,
        // rather than the canonicalized constant that `const` would give.
        final (major, minor) = (2, 19);
        final runtime = LanguageVersion(major, minor);
        const literal = LanguageVersion.literal(2, 19);
        expect(runtime, isNot(same(literal)));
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
        expect(v1.hashCode, isNot(equals(v2.hashCode)));
      });

      test('versions with different minor versions are not equal', () {
        const v1 = LanguageVersion.literal(2, 19);
        const v2 = LanguageVersion.literal(2, 20);
        expect(v1, isNot(equals(v2)));
        expect(v1.hashCode, isNot(equals(v2.hashCode)));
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

    group('round-trip', () {
      test('parse and tryParse round-trip through toString', () {
        const versions = [
          LanguageVersion.literal(0, 0),
          LanguageVersion.literal(2, 19),
          LanguageVersion.literal(3, 0),
          LanguageVersion.literal(10, 5),
          LanguageVersion.literal(
            LanguageVersion.minValue,
            LanguageVersion.maxValue,
          ),
          LanguageVersion.literal(
            LanguageVersion.maxValue,
            LanguageVersion.minValue,
          ),
          _maxVersion,
        ];

        for (final version in versions) {
          final formatted = version.toString();
          expect(LanguageVersion.parse(formatted), equals(version));
          expect(LanguageVersion.tryParse(formatted), equals(version));
        }
      });
    });

    group('parsing exception export', () {
      test(
        'LanguageVersionFormatException is available from main library',
        () {
          expect(
            () => LanguageVersion.parse('invalid'),
            throwsA(isA<LanguageVersionFormatException>()),
          );
        },
      );
    });
  });
}
