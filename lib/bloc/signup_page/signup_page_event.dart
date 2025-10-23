part of 'signup_page_bloc.dart';

@immutable
sealed class SignUpPageEvent {}

class RegisterButtonClicked extends SignUpPageEvent {
  final String username;
  final String password;

  RegisterButtonClicked({required this.username, required this.password});
}
