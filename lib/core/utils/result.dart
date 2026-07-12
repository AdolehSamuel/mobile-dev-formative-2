sealed class Result<T> {
  const Result();

  R when<R>({
    required R Function(T value) success,
    required R Function(String message) failure,
  }) {
    final Result<T> self = this;
    if (self is Success<T>) {
      return success(self.value);
    }
    return failure((self as Failure<T>).message);
  }

  bool get isSuccess => this is Success<T>;
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.message);

  final String message;
}
