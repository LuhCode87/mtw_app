import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/complaint.dart';

class ComplaintsScreen extends StatefulWidget {
  @override
  _ComplaintsScreenState createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  final ApiService _apiService = ApiService();
  List<Complaint> complaints = [];
  bool isLoading = true;
  
  @override
  void initState() {
    super.initState();
    loadComplaints();
  }
  
  Future<void> loadComplaints() async {
    setState(() => isLoading = true);
    
    try {
      final response = await _apiService.getComplaints();
      
      if (response['success']) {
        final complaintsData = response['data']['complaints'] as List;
        complaints = complaintsData.map((json) => Complaint.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error loading complaints: $e');
    }
    
    setState(() => isLoading = false);
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Complaints')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: complaints.length,
              itemBuilder: (context, index) {
                final complaint = complaints[index];
                return ListTile(
                  title: Text(complaint.title),
                  subtitle: Text(complaint.description),
                  trailing: Chip(
                    label: Text(complaint.status),
                    backgroundColor: _getStatusColor(complaint.status),
                  ),
                );
              },
            ),
    );
  }
  
  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'investigating': return Colors.blue;
      case 'resolved': return Colors.green;
      case 'closed': return Colors.grey;
      default: return Colors.grey;
    }
  }
}
