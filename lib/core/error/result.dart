import 'failures.dart';

class Result<T> {
  const Result._({this.data, this.failure});

  final T? data;
  final Failure? failure;

  bool get isSuccess => data != null && failure == null;

  static Result<T> success<T>(T data) => Result<T>._(data: data);

  static Result<T> error<T>(Failure failure) => Result<T>._(failure: failure);
}
