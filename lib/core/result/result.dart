import 'failure.dart';

/// A functional result wrapper: every fallible operation returns [Result]
/// instead of throwing, so the UI layer can branch on state without try/catch.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;

  /// Returns the data when successful, otherwise `null`.
  T? get dataOrNull => this is Success<T> ? (this as Success<T>).data : null;

  /// Returns the failure when unsuccessful, otherwise `null`.
  Failure? get failureOrNull =>
      this is FailureResult<T> ? (this as FailureResult<T>).failure : null;

  /// Transforms the wrapped data, preserving failures untouched.
  Result<R> map<R>(R Function(T data) transform) => switch (this) {
        Success<T>(:final data) => Success(transform(data)),
        FailureResult<T>(:final failure) => FailureResult<R>(failure),
      };

  /// Folds both cases into a single value (exhaustiveness enforced by switch).
  R when<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onFailure,
  }) =>
      switch (this) {
        Success<T>(:final data) => onSuccess(data),
        FailureResult<T>(:final failure) => onFailure(failure),
      };
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);
  final Failure failure;
}
