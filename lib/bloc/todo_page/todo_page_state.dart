part of 'todo_page_bloc.dart';

@immutable
sealed class TodoPageState {}

final class TodoPageInitial extends TodoPageState {}

class AddToDoPageLoading extends TodoPageState {}
class AddToDoPageLoadingSuccess extends TodoPageState {}
class AddToDoPageLoadingFail extends TodoPageState {}
