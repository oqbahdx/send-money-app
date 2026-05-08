import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.balance,
  });

  final String id;
  final String fullName;
  final String phoneNumber;
  final String email;
  final double balance;

  @override
  List<Object?> get props => [id, fullName, phoneNumber, email, balance];
}
