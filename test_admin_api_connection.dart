import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;

void main() async {
  print('Testing Admin API connection to TouchCore panel...');
  print('Target URL: https://touchcore.co.za/admin/api/v1/index.php');
  
  try {
    print('\n=== Testing Direct HTTP Connection ===');
    
    // Test direct HTTP call
    final response = await http.get(
      Uri.parse('https://touchcore.co.za/admin/api/v1/index.php'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ).timeout(Duration(seconds: 15));
    
    print('Response Status: ${response.statusCode}');
    print('Response Headers: ${response.headers}');
    
    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);
        print('✅ Connection Successful!');
        print('Response Body: ${response.body}');
        print('Parsed Data: $data');
      } catch (e) {
        print('⚠️ Connection successful but response is not JSON:');
        print('Response Body: ${response.body}');
      }
    } else {
      print('❌ Connection Failed: ${response.statusCode}');
      print('Response Body: ${response.body}');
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
  
  print('\n=== Testing Complete ===');
}
