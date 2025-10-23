import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:todo_bloc_app/model/fetch_userinfo_response.dart';
import 'package:todo_bloc_app/model/save_userinfo_response.dart';
import '../model/userinfo.dart';

class UserInfoPageRepo {
  static Future<SaveUserInfo> saveUserInfo(UserInfo user, String token) async {
    //BIA
    // final url = Uri.parse('http://10.32.1.160:3002/userinfo');
    //emulator
    final url = Uri.parse('http://10.91.125.93:3002/userinfo');
    //PIA - central team
    // final url = Uri.parse('http:// 192.168.188.93:3002/userinfo');
    try {
      final body = json.encode({
        "fullName": user.fullName,
        "birthYear": user.birthYear,
        "gender": user.gender,
        "mobileNumber": user.mobileNumber,
        "otp": user.otp,
        "address": user.address,
        "pinCode": user.pinCode,
        "city": user.city,
        "livingStatus": user.livingStatus,
        "availability": user.availability,
        "fromTime": user.fromTime,
        "toTime": user.toTime,
        "language": user.language,
        "imagesPdf": user.imagesPdf,
      });
      //Print exact JSON body
      log("Request body: $body");
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        log("User Info saved: $data");

        final userInfo = UserInfo.fromJson(data);
        return SaveUserInfo("UserInfo saved successfully", userInfo: userInfo);
      } else {
        final error = json.decode(response.body);
        final message = error['message'] ?? 'Unknown error';
        return SaveUserInfo(message);
      }
    } catch (e) {
      log("Exception while saving UserInfo: $e");
      return SaveUserInfo("Exception: $e");
    }
  }

  static Future<FetchUserInfo> fetchUserInfo(String token) async {
    //emulator
    // final url = Uri.parse('http://10.0.2.2:3002/userinfo');
    //BIA
    final url = Uri.parse('http://10.91.125.93:3002/userinfo');
    //PIA - central team
    // final url = Uri.parse('http:// 192.168.188.93:3002/userinfo');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      log('Response: ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        log('Response data: $responseData');
        if (responseData is List && responseData.isNotEmpty) {
          final userInfo = UserInfo.fromJson(responseData.first);
          return FetchUserInfo(
            "UserInfo fetched successfully",
            userInfo: userInfo,
          );
        } else {
          // No data found
          return FetchUserInfo("No user info found");
        }
      } else {
        final error = json.decode(response.body);
        final message = error['message'] ?? 'Unknown error';
        return FetchUserInfo(message);
      }
    } catch (e) {
      log("Exception while fetching user info: $e");
      return FetchUserInfo("Exception: $e");
    }
  }

  static Future<SaveUserInfo> updateUserInfo(
    UserInfo user,
    int id,
    String token,
  ) async {
    //emulator
    // final url = Uri.parse('http://10.0.2.2:3002/userinfo/$id');
    //BIA
    final url = Uri.parse('http://10.91.125.93:3002/userinfo/$id');
    //PIA - central team
    // final url = Uri.parse('http:// 192.168.188.93:3002/userinfo/$id');
    try {
      final body = json.encode({
        "fullName": user.fullName,
        "birthYear": user.birthYear,
        "gender": user.gender,
        "mobileNumber": user.mobileNumber,
        "otp": user.otp,
        "address": user.address,
        "pinCode": user.pinCode,
        "city": user.city,
        "livingStatus": user.livingStatus,
        "availability": user.availability,
        "fromTime": user.fromTime,
        "toTime": user.toTime,
        "language": user.language,
        // "imagesPdf": user.imagesPdf,
      });

      log("Request body: $body");
      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: body
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        // If the response is a list of userInfos
        final UserInfo userInfo = UserInfo.fromJson(data);
        log("User info updated: $userInfo");

        return SaveUserInfo("User info updated", userInfo: userInfo);
      } else {
        final error = json.decode(response.body);
        final message = error['message'] ?? 'Unknown error';
        return SaveUserInfo(message);
      }
    } catch (e) {
      log("Exception while updating user info: $e");
      return SaveUserInfo("Exception: $e");
    }
  }
}
