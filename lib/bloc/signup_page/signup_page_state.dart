part of 'signup_page_bloc.dart';

@immutable
sealed class SignUpPageState {}

final class SignUpPageInitial extends SignUpPageState {}
final class SignUpPageLoading extends SignUpPageState {}
final class SignUpPageSuccess extends SignUpPageState {
  final int id;
  final String username;
  SignUpPageSuccess(this.id, this.username);
}
final class SignUpPageError extends SignUpPageState {
  final String error;
   SignUpPageError(this.error);
}
