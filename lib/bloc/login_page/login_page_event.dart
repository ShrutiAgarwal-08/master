part of 'login_page_bloc.dart';

@immutable
sealed class LoginPageEvent {}

class LoginButtonClicked extends LoginPageEvent {
  final String username;
  final String password;

  LoginButtonClicked({required this.username, required this.password});
}
