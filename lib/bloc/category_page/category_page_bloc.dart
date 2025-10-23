import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../model/todo.dart';
import '../../repo/todo_page_repo.dart';
import '../../services/notification_service.dart';

part 'category_page_event.dart';
part 'category_page_state.dart';

class CategoryPageBloc extends Bloc<CategoryPageEvent, CategoryPageState> {
  CategoryPageBloc() : super(CategoryPageInitial()) {
    on<FetchTodos>(_onCategoryCardTap);
    on<OnDemandFetchTodos>(_onRemindersBtnTap);
  }

  FutureOr<void> _onCategoryCardTap(
    FetchTodos event,
    Emitter<CategoryPageState> emit,
  ) async {
    emit(CategoryPageLoading());
    // await Future.delayed(const Duration(seconds: 2));
    final response = await TodoPageRepo.fetchTodo(event.token);
    if (response.todoList != null) {
      // Filter todos by logged-in user
      final userTodos = response.todoList!
          .where((todo) => todo.userId == event.userId)
          // .where((todo) => todo.userId == event.userId && todo.completed == false)
          .toList();

      // Take only 5
      // final limitedTodos = userTodos.take(5).toList();
      emit(CategoryPageSuccess(userTodos));
    } else {
      emit(CategoryPageError(response.message));
    }
  }

  FutureOr<void> _onRemindersBtnTap(OnDemandFetchTodos event, Emitter<CategoryPageState> emit) async{
    emit(CategoryPageLoading());
    final response = await TodoPageRepo.fetchTodo(event.token);
    if (response.todoList != null) {
      // Filter todos by logged-in user
      final userTodos = response.todoList!
      .where((todo) => todo.userId == event.userId && todo.completed == false)
          .toList();

      // Take only 5
      final limitedTodos = userTodos.take(5).toList();

      // Schedule a reminder for each todo
      // for (final todo in limitedTodos) {
        await NotificationService().scheduleReminderLater(
          todos: limitedTodos,
          hour: 12,
          minute: 23,
          token: event.token,
        );
      // }

      emit(CategoryPageSuccess(limitedTodos));
    } else {
      emit(CategoryPageError(response.message));
    }
  }
}
