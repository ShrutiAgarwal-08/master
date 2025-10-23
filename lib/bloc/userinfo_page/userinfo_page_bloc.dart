import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_bloc_app/model/userinfo.dart';
import 'package:todo_bloc_app/repo/userinfo_page_repo.dart';

part 'userinfo_page_event.dart';
part 'userinfo_page_state.dart';

class UserinfoPageBloc extends Bloc<UserinfoPageEvent, UserinfoPageState> {
  UserinfoPageBloc() : super(UserinfoPageInitial()) {
    on<FetchUserInfo>(_fetchUserInfo);
    on<SaveButtonPressed>(_saveUserInfo);
    on<UpdateButtonPressed>(_updateUserInfo);
  }

  FutureOr<void> _saveUserInfo(
    SaveButtonPressed event,
    Emitter<UserinfoPageState> emit,
  ) async {
    emit(SaveUserinfoPageLoading());

    final response = await UserInfoPageRepo.saveUserInfo(
      event.userInfo,
      event.token,
    );
    log('Response on saving: ${response.userInfo}');
    if (response.userInfo != null) {
      emit(SaveUserinfoPageLoadingSuccess(response.userInfo!));
    } else {
      emit(SaveUserinfoPageLoadingFail(response.message));
    }
  }

  FutureOr<void> _fetchUserInfo(
    FetchUserInfo event,
    Emitter<UserinfoPageState> emit,
  ) async {
    emit(FetchUserinfoPageLoading());
    final response = await UserInfoPageRepo.fetchUserInfo(event.token);
    if (response.userInfo != null) {
      emit(FetchUserinfoPageLoadingSuccess(response.userInfo!));
    } else {
      emit(FetchUserinfoPageLoadingError(response.message));
    }
  }

  FutureOr<void> _updateUserInfo(UpdateButtonPressed event, Emitter<UserinfoPageState> emit) async{
    emit(UpdateUserinfoPageLoading());

    final response = await UserInfoPageRepo.updateUserInfo(
      event.userInfo,
      event.id,
      event.token,
    );
    log('Response on updating: $response');
    if (response.userInfo != null) {
      emit(UpdateUserinfoPageLoadingSuccess(response.userInfo!));
    } else {
      emit(UpdateUserinfoPageLoadingFail(response.message));
    }

  }
}
