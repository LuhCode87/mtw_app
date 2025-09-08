import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://www.touchcore.co.za/api/v1';

  // Get stored token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Store token
  Future<void> storeToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Remove token
  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // Get headers with auth token
  Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Login
  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('https://touchcore.co.za/api/config/api-login.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    final data = jsonDecode(response.body);

    if (data['success']) {
      await storeToken(data['data']['token']);
    }

    return data;
  }

  // Logout
  Future<Map<String, dynamic>> logout() async {
    final headers = await getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/auth/logout'),
      headers: headers,
    );

    await removeToken();
    return jsonDecode(response.body);
  }

  // Get complaints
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

    final uri = Uri.parse(
      '$baseUrl/complaints',
    ).replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: headers);

    return jsonDecode(response.body);
  }

  // Get single complaint
  Future<Map<String, dynamic>> getComplaint(int id) async {
    final headers = await getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/complaints/$id'),
      headers: headers,
    );

    return jsonDecode(response.body);
  }

  // Create complaint
  Future<Map<String, dynamic>> createComplaint({
    required String title,
    required String description,
    required String category,
    required String priority,
    int? memberId,
  }) async {
    final headers = await getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/complaints'),
      headers: headers,
      body: jsonEncode({
        'title': title,
        'description': description,
        'category': category,
        'priority': priority,
        if (memberId != null) 'member_id': memberId,
      }),
    );

    return jsonDecode(response.body);
  }

  // Update complaint
  Future<Map<String, dynamic>> updateComplaint(
    int id,
    Map<String, dynamic> data,
  ) async {
    final headers = await getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/complaints/$id'),
      headers: headers,
      body: jsonEncode(data),
    );

    return jsonDecode(response.body);
  }

  // Get members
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

    final uri = Uri.parse(
      '$baseUrl/members',
    ).replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: headers);

    return jsonDecode(response.body);
  }

  // Get messages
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

    final uri = Uri.parse(
      '$baseUrl/messages',
    ).replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: headers);

    return jsonDecode(response.body);
  }

  // Get events
  Future<Map<String, dynamic>> getEvents({
    String? search,
    String? eventType,
    String? status,
    String? location,
    int page = 1,
    int limit = 10,
  }) async {
    final headers = await getHeaders();

    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      if (search != null && search.isNotEmpty) 'search': search,
      if (eventType != null && eventType.isNotEmpty) 'type': eventType,
      if (status != null && status.isNotEmpty) 'status': status,
      if (location != null && location.isNotEmpty) 'location': location,
    };

    final uri = Uri.parse('$baseUrl/events').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: headers);

    return jsonDecode(response.body);
  }

  // Get achievements
  Future<Map<String, dynamic>> getAchievements({
    String? search,
    String? category,
    bool? isUnlocked,
    int page = 1,
    int limit = 10,
  }) async {
    final headers = await getHeaders();

    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      if (search != null && search.isNotEmpty) 'search': search,
      if (category != null && category.isNotEmpty) 'category': category,
      if (isUnlocked != null) 'is_unlocked': isUnlocked.toString(),
    };

    final uri = Uri.parse('$baseUrl/achievements').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: headers);

    return jsonDecode(response.body);
  }

  // Test connection to admin panel API
  Future<bool> checkAdminPanelConnection() async {
    try {
      final headers = await getHeaders();
      final uri = Uri.parse(
        '$baseUrl/members',
      ).replace(queryParameters: {'page': '1', 'limit': '1'});
      final response = await http.get(uri, headers: headers);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
