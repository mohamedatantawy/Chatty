part of 'auth_bloc.dart';

@immutable
sealed class AuthEvent {}

class AuthSignUpRequested extends AuthEvent {
  final String email;
  final String password;
  final String? phone;
  final String? name;
  final String? image;

  AuthSignUpRequested({required this.email, required this.password,  this.phone,  this.name,  this.image});
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  AuthLoginRequested(this.email, this.password);
}
