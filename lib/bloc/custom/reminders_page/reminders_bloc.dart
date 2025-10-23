import 'dart:developer';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../model/todo.dart';
import '../../../repo/todo_page_repo.dart';
import '../../../services/notification_service.dart';

part 'reminders_event.dart';
part 'reminders_state.dart';

class RemindersBloc extends Bloc<RemindersEvent, RemindersState> {
  final List<Todo> _todoList = [];
  String? _token;

  RemindersBloc() : super(RemindersInitial()) {
    on<ScheduleReminders>((event, emit) async {
      _todoList.clear();
      _todoList.addAll(event.todos);
      // _token = event.token;

      final pendingTasks = event.todos.where(
        (todo) =>
            !todo.completed &&
            todo.dueDate != null &&
            todo.dueDate!.isAfter(DateTime.now()),
      );
      log('Pending tasks: $pendingTasks');
      for (var task in pendingTasks) {
        log('Todo: $task');
        // await NotificationService().showReminderNotification(task);
      }
      emit(RemindersScheduled());
      log("Reminder scheduled");
    });

    // on<MarkTaskAsCompleted>((event, emit) async {
    //   // Mark the task completed locally and possibly in DB
    //   final task = todoList.firstWhere((t) => t.id == event.todoId);
    //   task.completed = true;
    //   await NotificationService.cancelNotification(task.id!);
    //   emit(TaskMarkedCompleted());
    // });

    on<MarkTaskAsCompleted>((event, emit) async {
      log("TodoList: $_todoList, token: $_token");
      final index = _todoList.indexWhere((t) => t.id == event.todoId);
      if (index != -1) {
        final updatedTask = _todoList[index].copyWith(completed: true);
        _todoList[index] = updatedTask;

        await NotificationService().cancelNotifications(updatedTask.id!);
        emit(TaskMarkedCompleted());

        final connectivityResult = await Connectivity().checkConnectivity();
        final hasConnection = connectivityResult.any(
          (result) => result != ConnectivityResult.none,
        );

        if (hasConnection) {
          // Online → Update server
          await TodoPageRepo.updateTodo(updatedTask.id!, _token!);
        } else {
          // Offline → Save for later sync
          await savePendingActionLocally(updatedTask.id!);
        }
      }
    });

    on<RemindLater>((event, emit) async {
      log("TodoList: $_todoList, token: $_token");
      final task = _todoList.firstWhere((t) => t.id == event.todoId);
      await NotificationService().scheduleReminderLater(todos: task, hour: 16, minute: 30, token: '');
      emit(ReminderRescheduled());
    });
  }

  Future<void> savePendingActionLocally(int todoId) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> pending = prefs.getStringList('pending_updates') ?? [];
    if (!pending.contains(todoId.toString())) {
      pending.add(todoId.toString());
      await prefs.setStringList('pending_updates', pending);
    }
  }
}
