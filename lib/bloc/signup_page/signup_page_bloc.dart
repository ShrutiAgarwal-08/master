import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_bloc_app/repo/signup_page_repo.dart';
part 'signup_page_event.dart';
part 'signup_page_state.dart';

class SignUpPageBloc extends Bloc<SignUpPageEvent, SignUpPageState> {
  SignUpPageBloc() : super(SignUpPageInitial()) {
    on<RegisterButtonClicked>(_onSignUpRequested);
  }

  FutureOr<void> _onSignUpRequested(RegisterButtonClicked event, Emitter<SignUpPageState> emit) async{
    emit(SignUpPageLoading());

    final prefs = await SharedPreferences.getInstance();
    final fcmToken = prefs.getString('fcm_token');
    final response = await SignUpPageRepo.checkSignUp(event.username, event.password, fcmToken!);

    if(response.id != null && response.username != null){
      emit(SignUpPageSuccess(response.id!, response.username!));
    }else{
      emit(SignUpPageError(response.message ?? 'Unknown error'));
    }
  }
}
