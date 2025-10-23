part of 'reminders_bloc.dart';

@immutable
sealed class RemindersEvent {}

class ScheduleReminders extends RemindersEvent {
  final List<Todo> todos;
  // final String token;
  ScheduleReminders(this.todos,);
}

class MarkTaskAsCompleted extends RemindersEvent {
  final int todoId;
  MarkTaskAsCompleted({required this.todoId});
}

class RemindLater extends RemindersEvent {
  final int todoId;
  RemindLater({required this.todoId});
}

