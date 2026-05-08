import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class LoginSubmitted extends AuthEvent {
  const LoginSubmitted({required this.phoneNumber, required this.password});

  final String phoneNumber;
  final String password;

  @override
  List<Object?> get props => [phoneNumber, password];
}

class RegisterSubmitted extends AuthEvent {
  const RegisterSubmitted({
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.password,
  });

  final String fullName;
  final String phoneNumber;
  final String email;
  final String password;

  @override
  List<Object?> get props => [fullName, phoneNumber, email, password];
}

class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}
