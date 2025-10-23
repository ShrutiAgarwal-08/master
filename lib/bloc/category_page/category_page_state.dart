part of 'category_page_bloc.dart';

@immutable
sealed class CategoryPageState {}

final class CategoryPageInitial extends CategoryPageState {}
final class CategoryPageLoading extends CategoryPageState {}
final class CategoryPageSuccess extends CategoryPageState {
  final List<Todo> todos;
  CategoryPageSuccess(this.todos);
}
final class CategoryPageError extends CategoryPageState {
  final String error;
  CategoryPageError(this.error);
}
