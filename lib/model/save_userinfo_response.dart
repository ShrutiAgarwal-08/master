import 'package:todo_bloc_app/model/userinfo.dart';

class SaveUserInfo {
  final String message;
  final UserInfo? userInfo;

  SaveUserInfo(this.message, {this.userInfo});
}