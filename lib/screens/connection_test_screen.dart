import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../services/api_service.dart';

class ConnectionTestScreen extends StatefulWidget {
  @override
  _ConnectionTestScreenState createState() => _ConnectionTestScreenState();
}

class _ConnectionTestScreenState extends State<ConnectionTestScreen> {
  final ApiService _apiService = ApiService();

  void _testConnection() async {
    try {
      bool connected = await _apiService.checkAdminPanelConnection();
      if (connected) {
        Fluttertoast.showToast(
          msg: "✅ Connected successfully to admin panel",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
      } else {
        Fluttertoast.showToast(
          msg: "❌ Connection failed - Admin panel unreachable",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      String errorMessage = "❌ Connection failed";
      
      // Provide specific error messages based on exception type
      if (e.toString().contains('SocketException')) {
        errorMessage = "❌ Network error - Check internet connection";
      } else if (e.toString().contains('TimeoutException')) {
        errorMessage = "❌ Connection timeout - Server may be down";
      } else if (e.toString().contains('HttpException')) {
        errorMessage = "❌ Server error - Admin panel not responding";
      } else if (e.toString().contains('FormatException')) {
        errorMessage = "❌ Invalid response - Server configuration issue";
      } else {
        errorMessage = "❌ Connection failed: ${e.toString().substring(0, 50)}...";
      }
      
      Fluttertoast.showToast(
        msg: errorMessage,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Test Admin Panel Connection'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: _testConnection,
          child: Text('Test Connection'),
        ),
      ),
    );
  }
}
