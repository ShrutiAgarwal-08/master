import 'package:todo_bloc_app/model/userinfo.dart';

class FetchUserInfo {
  final String message;
  final UserInfo? userInfo;

  FetchUserInfo(this.message, {this.userInfo});
}