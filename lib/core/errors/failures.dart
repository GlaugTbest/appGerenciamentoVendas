abstract class Failure {
  final String message;
  const Failure({required this.message});
}

class ServerFailure extends Failure {
  const ServerFailure({required super.message});
}

class CacheFailure extends Failure {
  const CacheFailure({required super.message});
}

class AuthFailure extends Failure {
  const AuthFailure({required super.message});
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'Sem conexão com a internet'});
}

class ValidationFailure extends Failure {
  const ValidationFailure({required super.message});
}

class PixFailure extends Failure {
  const PixFailure({required super.message});
}

class UnknownFailure extends Failure {
  const UnknownFailure({super.message = 'Erro desconhecido'});
}
