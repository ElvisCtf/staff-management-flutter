import 'package:flutter_test/flutter_test.dart';
import 'package:staff_management_flutter/core/result/failure.dart';
import 'package:staff_management_flutter/core/result/result.dart';

void main() {
  group('Result', () {
    test('Success exposes data and isSuccess', () {
      const Result<int> r = Success(7);
      expect(r.isSuccess, isTrue);
      expect(r.dataOrNull, 7);
      expect(r.failureOrNull, isNull);
    });

    test('FailureResult exposes failure and hides data', () {
      const Result<int> r = FailureResult(AuthFailure());
      expect(r.isSuccess, isFalse);
      expect(r.dataOrNull, isNull);
      expect(r.failureOrNull, isA<AuthFailure>());
    });

    test('map transforms Success data', () {
      const Result<int> r = Success(3);
      final mapped = r.map((v) => v * 2);
      expect(mapped.when(onSuccess: (d) => d, onFailure: (_) => -1), 6);
    });

    test('map preserves Failure untouched', () {
      const Result<int> r = FailureResult(ServerFailure());
      final mapped = r.map((v) => v * 2);
      expect(
        mapped.when(onSuccess: (d) => 'ok$d', onFailure: (f) => f.message),
        'Server Error',
      );
    });

    test('when folds both branches', () {
      const Result<String> ok = Success('hi');
      const Result<String> bad = FailureResult(NetworkFailure());
      expect(
        ok.when(onSuccess: (d) => d, onFailure: (_) => 'err'),
        'hi',
      );
      expect(
        bad.when(onSuccess: (d) => d, onFailure: (_) => 'err'),
        'err',
      );
    });
  });

  group('Failure', () {
    test('auth failure is non-retryable with login message', () {
      const f = AuthFailure();
      expect(f.message, 'Invalid email or password.');
      expect(f.isRetryable, isFalse);
    });

    test('server and network failures are retryable', () {
      expect(const ServerFailure().isRetryable, isTrue);
      expect(const NetworkFailure().isRetryable, isTrue);
      expect(const ServerFailure().message, 'Server Error');
    });
  });
}
