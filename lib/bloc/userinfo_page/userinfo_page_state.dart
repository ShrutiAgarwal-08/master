part of 'userinfo_page_bloc.dart';

@immutable
sealed class UserinfoPageState {}

final class UserinfoPageInitial extends UserinfoPageState {}

//Fetch user info
class FetchUserinfoPageLoading extends UserinfoPageState{}
class FetchUserinfoPageLoadingSuccess extends UserinfoPageState{
  final UserInfo userInfo;
  FetchUserinfoPageLoadingSuccess(this.userInfo);
}
class FetchUserinfoPageLoadingError extends UserinfoPageState{
  final String error;
  FetchUserinfoPageLoadingError(this.error);
}

//Save user info
class SaveUserinfoPageLoading extends UserinfoPageState {}
class SaveUserinfoPageLoadingSuccess extends UserinfoPageState {
  final UserInfo userInfo;
  SaveUserinfoPageLoadingSuccess(this.userInfo);
}
class SaveUserinfoPageLoadingFail extends UserinfoPageState {
  final String error;
  SaveUserinfoPageLoadingFail(this.error);
}

//Update user info
class UpdateUserinfoPageLoading extends UserinfoPageState {}
class UpdateUserinfoPageLoadingSuccess extends UserinfoPageState {
  final UserInfo userInfo;
  UpdateUserinfoPageLoadingSuccess(this.userInfo);
}
class UpdateUserinfoPageLoadingFail extends UserinfoPageState {
  final String error;
  UpdateUserinfoPageLoadingFail(this.error);
}


