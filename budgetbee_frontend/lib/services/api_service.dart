import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://192.168.1.5:5000";

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/api/auth/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );

    print("========== LOGIN DEBUG ==========");
    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");

    final data = jsonDecode(response.body);

    print("DATA: $data");
    print("SUCCESS: ${data["success"]}");
    print("DATA OBJECT: ${data["data"]}");
    print("TOKEN: ${data["data"]?["token"]}");
    print("=================================");

    return data;
  }
}
