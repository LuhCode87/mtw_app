import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;

void main() async {
  print('Testing API connection to admin panel...');
  
  const String baseUrl = 'https://www.touchcore.co.za/api/v1';
  
  try {
    print('Testing endpoint: $baseUrl/members');
    
    final uri = Uri.parse('$baseUrl/members').replace(queryParameters: {
      'page': '1',
      'limit': '1',
    });
    
    print('Full URL: $uri');
    
    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ).timeout(Duration(seconds: 10));
    
    print('Response Status: ${response.statusCode}');
    print('Response Headers: ${response.headers}');
    print('Response Body: ${response.body}');
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('✅ API Connection Successful!');
      print('Response Data: $data');
      
      if (data['success'] == true) {
        print('✅ API is responding correctly with success=true');
      } else {
        print('⚠️ API responded but success=false');
      }
    } else {
      print('❌ API Connection Failed with status: ${response.statusCode}');
    }
    
  } on SocketException catch (e) {
    print('❌ Network Error: $e');
    print('Check internet connection and DNS resolution');
  } on TimeoutException catch (e) {
    print('❌ Connection Timeout: $e');
    print('Server may be down or unreachable');
  } on FormatException catch (e) {
    print('❌ Invalid Response Format: $e');
    print('Server may not be returning valid JSON');
  } catch (e) {
    print('❌ Unexpected Error: $e');
  }
  
  print('\nTesting complete.');
}
