/// Failure — representasi error dalam lapisan domain (FP-style)
/// Digunakan oleh repository untuk return error ke presentation layer
sealed class Failure {
  const Failure(this.message);
  final String message;
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class DataFailure extends Failure {
  const DataFailure(super.message);
}

class UnknownFailure extends Failure {
  const UnknownFailure([
    super.message = 'Terjadi kesalahan yang tidak diketahui.',
  ]);
}
