import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Invalid credentials']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Record not found']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class PermissionFailure extends Failure {
  const PermissionFailure([
    super.message = 'You do not have access to this action',
  ]);
}
