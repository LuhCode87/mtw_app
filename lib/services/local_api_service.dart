import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LocalApiService {
  // Local WAMP server URL - adjust based on your setup
  static const String baseUrl = 'http://localhost/Projects/admin/api/v1';
  
  // Get stored token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('local_auth_token');
  }
  
  // Store token
  Future<void> storeToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('local_auth_token', token);
  }
  
  // Remove token
  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('local_auth_token');
  }
  
  // Get headers with auth token
  Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
  
  // Login to local API
  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );
    
    final data = jsonDecode(response.body);
    
    if (data['success']) {
      await storeToken(data['data']['token']);
    }
    
    return data;
  }
  
  // Logout from local API
  Future<Map<String, dynamic>> logout() async {
    final headers = await getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/auth/logout'),
      headers: headers,
    );
    
    await removeToken();
    return jsonDecode(response.body);
  }
  
  // Get complaints from local API
  Future<Map<String, dynamic>> getComplaints({
    String? search,
    String? status,
    String? priority,
    String? category,
    int page = 1,
    int limit = 10,
  }) async {
    final headers = await getHeaders();
    
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      if (search != null && search.isNotEmpty) 'search': search,
      if (status != null && status.isNotEmpty) 'status': status,
      if (priority != null && priority.isNotEmpty) 'priority': priority,
      if (category != null && category.isNotEmpty) 'category': category,
    };
    
    final uri = Uri.parse('$baseUrl/complaints').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: headers);
    
    return jsonDecode(response.body);
  }
  
  // Get members from local API
  Future<Map<String, dynamic>> getMembers({
    String? search,
    String? status,
    int page = 1,
    int limit = 10,
  }) async {
    final headers = await getHeaders();
    
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      if (search != null && search.isNotEmpty) 'search': search,
      if (status != null && status.isNotEmpty) 'status': status,
    };
    
    final uri = Uri.parse('$baseUrl/members').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: headers);
    
    return jsonDecode(response.body);
  }
  
  // Get messages from local API
  Future<Map<String, dynamic>> getMessages({
    String? search,
    String? type,
    String? status,
    int page = 1,
    int limit = 10,
  }) async {
    final headers = await getHeaders();
    
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      if (search != null && search.isNotEmpty) 'search': search,
      if (type != null && type.isNotEmpty) 'type': type,
      if (status != null && status.isNotEmpty) 'status': status,
    };
    
    final uri = Uri.parse('$baseUrl/messages').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: headers);
    
    return jsonDecode(response.body);
  }
  
  // Test connection to local admin panel API
  Future<bool> checkLocalAdminPanelConnection() async {
    try {
      final uri = Uri.parse('$baseUrl/members').replace(queryParameters: {
        'page': '1',
        'limit': '1',
      });
      
      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      ).timeout(Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Connection error: $e');
      return false;
    }
  }
}
