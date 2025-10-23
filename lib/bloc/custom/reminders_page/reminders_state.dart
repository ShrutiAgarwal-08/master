part of 'reminders_bloc.dart';

@immutable
sealed class RemindersState {}

class RemindersInitial extends RemindersState {}

class RemindersScheduled extends RemindersState {}

class TaskMarkedCompleted extends RemindersState {}

class ReminderRescheduled extends RemindersState {}

