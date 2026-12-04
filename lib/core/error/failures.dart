import 'package:equatable/equatable.dart';

/// Domain-level failure. [code] maps to a localized message in the UI.
class Failure extends Equatable implements Exception {
  const Failure(this.code, [this.details]);

  final String code;
  final String? details;

  static const network = Failure('network');
  static const unknown = Failure('unknown');

  @override
  List<Object?> get props => [code, details];

  @override
  String toString() => 'Failure($code${details == null ? '' : ': $details'})';
}

/// Lightweight Either: a repository call either succeeds with [T] or fails.
sealed class Result<T> {
  const Result();
  R when<R>({required R Function(T data) ok, required R Function(Failure f) err});
}

final class Ok<T> extends Result<T> {
  const Ok(this.data);
  final T data;
  @override
  R when<R>({required R Function(T data) ok, required R Function(Failure f) err}) => ok(data);
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
  @override
  R when<R>({required R Function(T data) ok, required R Function(Failure f) err}) =>
      err(failure);
}

/// Runs [body] and converts any thrown error into an [Err].
Future<Result<T>> guard<T>(Future<T> Function() body,
    {Failure Function(Object e)? map}) async {
  try {
    return Ok(await body());
  } on Failure catch (f) {
    return Err(f);
  } catch (e) {
    return Err(map?.call(e) ?? Failure('unknown', e.toString()));
  }
}
