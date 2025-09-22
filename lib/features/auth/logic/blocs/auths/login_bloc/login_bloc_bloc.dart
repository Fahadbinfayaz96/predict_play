import 'dart:developer';

import 'package:bloc/bloc.dart';

import 'package:predict_play/features/auth/logic/blocs/auths/login_bloc/login_bloc_event.dart';
import 'package:predict_play/features/auth/logic/blocs/auths/login_bloc/login_bloc_state.dart';

import '../../../../domain/repository/auth_repo.dart';
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthRepository authRepository;

  LoginBloc({required this.authRepository}) : super(LoginInitialState()) {
    on<LoginWithEmailPasswordEvent>((event, emit) async {
      emit(LoginLoadingState());
      try {
        final user = await authRepository.logIn(
          event.email,
          event.password,
        );
        if (user != null) {
          emit(LoginSucessfullState());
        } else {
          emit(LoginErrorState(error: 'Login failed. Please try again.'));
        }
      } catch (error) {
        emit(LoginErrorState(error: error.toString()));
      }
    });

    on<LoggedOutEvent>((event, emit) async {
      try {
        await authRepository.logOut();
        emit(LoginLogoutState());
      } catch (error) {
        emit(LoginErrorState(error: error.toString()));
      }
    });

    on<AppStartedEvent>((event, emit) async {
      try {
        final currentUser = await authRepository.getCurrentUser();
        if (currentUser != null) {
          emit(LoginSucessfullState());
        } else {
          emit(LoginInitialState());
        }
      } catch (error) {
        emit(LoginErrorState(error: error.toString()));
      }
    });
  }
}