import '../model/todo.dart';

class FetchToDo {
  final String message;
  final List<Todo>? todoList;

  FetchToDo(this.message, {this.todoList});
}