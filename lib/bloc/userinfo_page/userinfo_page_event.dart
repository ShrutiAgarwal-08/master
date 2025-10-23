part of 'userinfo_page_bloc.dart';

@immutable
sealed class UserinfoPageEvent {}

class SaveButtonPressed extends UserinfoPageEvent {
  final UserInfo userInfo;
  final String token;

  SaveButtonPressed({required this.userInfo, required this.token});
}

class UpdateButtonPressed extends UserinfoPageEvent {
  final UserInfo userInfo;
  final int id;
  final String token;

  UpdateButtonPressed({required this.userInfo, required this.token, required this.id});
}

class FetchUserInfo extends UserinfoPageEvent {
  final int userId;
  final String token;
  FetchUserInfo(this.userId, this.token);
}
