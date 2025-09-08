import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ComplaintsDataScreen extends StatefulWidget {
  const ComplaintsDataScreen({Key? key}) : super(key: key);

  @override
  State<ComplaintsDataScreen> createState() => _ComplaintsDataScreenState();
}

class _ComplaintsDataScreenState extends State<ComplaintsDataScreen> {
  List<dynamic> complaints = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchComplaints();
  }

  Future<void> fetchComplaints() async {
    try {
      final response = await http.get(
        Uri.parse('https://www.touchcore.co.za/admin/api/v2/complaints'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          setState(() {
            complaints = data['data']['data'];
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = 'Failed to load complaints';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e';
        isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'resolved':
        return Colors.green;
      case 'in_progress':
        return Colors.blue;
      case 'closed':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complaints Data'),
        backgroundColor: const Color(0xFFEA7E48),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
              ? Center(child: Text(errorMessage))
              : ListView.builder(
                  itemCount: complaints.length,
                  itemBuilder: (context, index) {
                    final complaint = complaints[index];
                    return Card(
                      child: ListTile(
                        title: Text(complaint['title']),
                        subtitle: Text(complaint['description']),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getStatusColor(complaint['status']),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            complaint['status'],
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
