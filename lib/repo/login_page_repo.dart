import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:todo_bloc_app/model/login_response.dart';


class LoginPageRepo {

  static Future<LoginResponse> checkLogin(String username, String password) async {
    //emulator
    // final url = Uri.parse('http://10.0.2.2:3002/auth/login');
    //BIA
    final url = Uri.parse('http://10.91.125.93:3002/auth/login');
    //PIA - central team
    // final url = Uri.parse('http:// 192.168.188.93:3002/auth/login');
    try{
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'username': username,
          'password': password,
        }),
      );

      if(response.statusCode == 200){
        final data = json.decode(response.body);
        final token = data['token'];
        final userId = data['userId'];
        log("Generated Token: $token");
        return LoginResponse(token: token, userId: userId);
      }else{
        final error = json.decode(response.body)['message'];
        log("Error: $error");
        return LoginResponse(error: error);
      }
    }
    catch(e){
      log("Exception: $e");
      return LoginResponse(error: e.toString());
    }
  }
}