import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../model/todo.dart';
import '../../repo/todo_page_repo.dart';

part 'todo_page_event.dart';
part 'todo_page_state.dart';

class TodoPageBloc extends Bloc<TodoPageEvent, TodoPageState> {
  TodoPageBloc() : super(TodoPageInitial()) {
    on<AddToDoButtonPressed>(_addToDoButtonPressed);
  }

  FutureOr<void> _addToDoButtonPressed(AddToDoButtonPressed event, Emitter<TodoPageState> emit) async {
    emit(AddToDoPageLoading());

    final response = await TodoPageRepo.saveTodo(event.todo, event.token);

    if(response.todo != null){
      emit(AddToDoPageLoadingSuccess());
    }else{
      emit(AddToDoPageLoadingFail());
    }
  }
}
