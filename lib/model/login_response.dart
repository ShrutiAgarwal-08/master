class LoginResponse {
  final String? token;
  final int? userId;
  final String? error;

  LoginResponse({this.userId, this.token, this.error});
}
