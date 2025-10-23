import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;

import '../model/medicine.dart';

class MedRepo {
  static Future<List<Medicine>> fetchMedsInfo(String name) async {
    final url = Uri.parse('http://10.91.125.93:3002/meds?name=$name');
    try {
      final response = await http.get(url);
      log("Response: ${response.body}");
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final medicines = data.map((e) => Medicine.fromJson(e)).toList();
        return medicines;
      } else {
        throw Exception('Failed to load medicines');
      }
    }
    catch (e) {
      log("Exception while fetching user info: $e");
      return [];
    }
  }
}
