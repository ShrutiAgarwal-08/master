import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;

import '../model/save_todo_response.dart';
import '../model/fetch_todo_response.dart';
import '../model/todo.dart';
import '../services/notification_service.dart';

class TodoPageRepo {
  static Future<SaveToDo> saveTodo(Todo todo, String token) async {
    //emulator
    final url = Uri.parse('http://10.91.125.93:3002/todos');
    //BIA
    // final url = Uri.parse('http://10.32.1.160:3002/todos');
    //PIA - central team
    // final url = Uri.parse('http://192.168.59.93:3002/todos');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'title': todo.title,
          'description': todo.description,
          'dueDate': todo.dueDate?.toIso8601String(),
          'category': todo.category,
          'userID': todo.userId,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        log("Todo saved: $data");

        final todo = Todo.fromJson(data);

        // ✅ Schedule notification after successful save
        if (todo.dueDate != null) {
          log('Reminder scheduled for later');
          // await NotificationService().showReminderNotification(todo);
          await NotificationService().scheduleReminderLater(todos: todo, hour: 14, minute: 27, token: token);
        }
        return SaveToDo("Todo saved successfully", todo: todo);
      } else {
        final error = json.decode(response.body);
        final message = error['message'] ?? 'Unknown error';
        return SaveToDo(message);
      }
    } catch (e) {
      log("Exception while saving todo: $e");
      return SaveToDo("Exception: $e");
    }
  }

  static Future<FetchToDo> fetchTodo(String token) async {
    //emulator
    final url = Uri.parse('http://10.91.125.93:3002/todos');
    //BIA
    // final url = Uri.parse('http://10.32.1.160:3002/todos');
    //PIA - central team
    // final url = Uri.parse('http://192.168.59.93:3002/todos');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        // If the response is a list of todos
        final List<Todo> todos = (data as List)
            .map((item) => Todo.fromJson(item))
            .toList();

        return FetchToDo("Todo fetched successfully", todoList: todos);
      } else {
        final error = json.decode(response.body);
        final message = error['message'] ?? 'Unknown error';
        return FetchToDo(message);
      }
    } catch (e) {
      log("Exception while fetching todos: $e");
      return FetchToDo("Exception: $e");
    }
  }

  static Future<SaveToDo> updateTodo(int id, String token) async {
    //emulator
    final url = Uri.parse('http://10.91.125.93:3002/todos/$id/complete');
    //BIA
    // final url = Uri.parse('http://10.32.1.160:3002/todos/$id/complete');
    //PIA - central team
    // final url = Uri.parse('http://192.168.59.93:3002/todos/$id/complete');
    try {
      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        // If the response is a list of todos
        final Todo todo = Todo.fromJson(data);
        log("Todo marked as completed: $todo");

        return SaveToDo("Todo marked as completed", todo: todo);
      } else {
        final error = json.decode(response.body);
        final message = error['message'] ?? 'Unknown error';
        return SaveToDo(message);
      }
    } catch (e) {
      log("Exception while updating todo: $e");
      return SaveToDo("Exception: $e");
    }
  }
}
