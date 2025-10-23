part of 'todo_page_bloc.dart';

@immutable
sealed class TodoPageEvent {}

class AddToDoButtonPressed extends TodoPageEvent {
  final Todo todo;
  final String token;

  AddToDoButtonPressed({required this.todo, required this.token});
}
