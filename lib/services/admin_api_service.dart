import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mtw/models/message.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminApiService {
  static const String baseUrl = 'https://touchcore.co.za/admin/api/v1';

  // Get stored token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('admin_token');
  }

  // Store token
  Future<void> storeToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('admin_token', token);
  }

  // Remove token
  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_token');
  }

  // Get headers with auth token
  Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Admin login
  Future<Map<String, dynamic>> adminLogin(
    String username,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('https://touchcore.co.za/api/config/api-login.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    final data = jsonDecode(response.body);

    if (data['success'] == true) {
      await storeToken(data['data']['token']);
    }

    return data;
  }

  // Messages
  Future<RootResponse?> fetchMessages() async {
    try {
      final token = await getToken();

      if (token == null || token.isEmpty) {
        throw Exception('Session expired. Please log in again.');
      }

      final response = await http.get(
        Uri.parse('https://touchcore.co.za/api/v1/messages/index.php'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return RootResponse.fromJson(jsonResponse);
      } else {
        throw Exception('Failed to load messages.');
      }
    } catch (e) {
      throw Exception('Error fetching messages: $e');
    }
  }

  // Test connection to admin panel
  Future<Map<String, dynamic>> testConnection() async {
    try {
      final headers = await getHeaders();
      final response = await http
          .get(Uri.parse('$baseUrl/index.php'), headers: headers)
          .timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'statusCode': response.statusCode,
          'data': data,
          'message': 'Connection successful',
        };
      } else {
        return {
          'success': false,
          'statusCode': response.statusCode,
          'message': 'Connection failed with status: ${response.statusCode}',
        };
      }
    } on Exception catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // Get admin dashboard data
  Future<Map<String, dynamic>> getDashboardData() async {
    try {
      final headers = await getHeaders();
      final response = await http
          .get(Uri.parse('$baseUrl/dashboard'), headers: headers)
          .timeout(Duration(seconds: 10));

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to fetch dashboard data: $e',
      };
    }
  }
}
