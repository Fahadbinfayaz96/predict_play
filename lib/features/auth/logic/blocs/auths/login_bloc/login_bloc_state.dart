import 'package:equatable/equatable.dart';

class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object> get props => [];
}

class LoginInitialState extends LoginState {}

class LoginLoadingState extends LoginState {}

class LoginSucessfullState extends LoginState {}

class LoginLogoutState extends LoginState {}

class LoginErrorState extends LoginState {
  final String error;

  const LoginErrorState({required this.error});
  @override
  List<Object> get props => [error];
}
