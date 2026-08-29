import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class SignInRequested extends AuthEvent {
  const SignInRequested(this.mobile, this.otp);
  final String mobile;
  final String otp;
  @override
  List<Object?> get props => [mobile, otp];
}

class SignedOut extends AuthEvent {}
