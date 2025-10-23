import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:todo_bloc_app/model/signup_response.dart';


class SignUpPageRepo {

  static Future<SignUpResponse> checkSignUp(String username, String password, String fcmToken) async {
    //emulator
    // final url = Uri.parse('http://10.0.2.2:3002/auth/register');
    //BIA
    final url = Uri.parse('http://10.91.125.93:3002/auth/register');
    //PIA - central team
    // final url = Uri.parse('http://10.125.245.93:3002/auth/register');
    try{
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'username': username,
          'password': password,
          'fcm_token': fcmToken
        }),
      );

      if(response.statusCode == 200 || response.statusCode == 201){
        final data = json.decode(response.body);
        final id = data['id'];
        final username = data['username'];
        log("Registered User Id: $id");
        log("Registered Username: $username");
        return SignUpResponse(id: id, username: username);
      }else{
        final message = json.decode(response.body)['message'];
        log("Message: $message");
        return SignUpResponse(message: message);
      }
    }
    catch(e){
      log("Exception: $e");
      return SignUpResponse(message: e.toString());
    }
  }
}