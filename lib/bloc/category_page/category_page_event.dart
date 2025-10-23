part of 'category_page_bloc.dart';

@immutable
sealed class CategoryPageEvent {}

class FetchTodos extends CategoryPageEvent {
  final int userId;
  final String token;
  FetchTodos(this.userId, this.token);
}

class OnDemandFetchTodos extends CategoryPageEvent {
  final int userId;
  final String token;
  OnDemandFetchTodos(this.userId, this.token);
}