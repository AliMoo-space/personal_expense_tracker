/// Typed failures returned by repositories/use cases. UI layers map these
/// to localized messages; no amounts or transaction details are logged.
abstract class Failure implements Exception {
  const Failure(this.message);
  final String message;
}

class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

class FileFailure extends Failure {
  const FileFailure(super.message);
}
