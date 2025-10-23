import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_bloc_app/model/login_response.dart';
import 'package:todo_bloc_app/repo/login_page_repo.dart';
part 'login_page_event.dart';
part 'login_page_state.dart';

class LoginPageBloc extends Bloc<LoginPageEvent, LoginPageState> {
  LoginPageBloc() : super(LoginPageInitial()) {
    on<LoginButtonClicked>(_onLoginRequested);
  }

  FutureOr<void> _onLoginRequested(LoginButtonClicked event, Emitter<LoginPageState> emit) async{
    emit(LoginPageLoading());

    final response = await LoginPageRepo.checkLogin(event.username, event.password);

    if(response.token != null){
      // await Future.delayed(const Duration(seconds: 1));
      emit(LoginPageSuccess(response));
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', response.token!);
      await prefs.setInt('userID', response.userId!);
      await prefs.setString('username', event.username);
      log('Token: ${response.token}');
      log('UserID: ${response.userId}');
      log('Username: ${event.username}');
    }else{
      emit(LoginPageError(response.error ?? 'Unknown error'));
    }
  }
}
