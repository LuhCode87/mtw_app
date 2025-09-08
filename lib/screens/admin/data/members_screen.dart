import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MembersDataScreen extends StatefulWidget {
  const MembersDataScreen({Key? key}) : super(key: key);

  @override
  State<MembersDataScreen> createState() => _MembersDataScreenState();
}

class _MembersDataScreenState extends State<MembersDataScreen> {
  List<dynamic> members = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchMembers();
  }

  Future<void> fetchMembers() async {
    try {
      final response = await http.get(
        Uri.parse('https://www.touchcore.co.za/admin/api/v2/members'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          setState(() {
            members = data['data']['data'];
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = 'Failed to load members';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Members Data'),
        backgroundColor: const Color(0xFFEA7E48),
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : errorMessage.isNotEmpty
              ? Center(child: Text(errorMessage))
              : ListView.builder(
                itemCount: members.length,
                itemBuilder: (context, index) {
                  final member = members[index];
                  return Card(
                    child: ListTile(
                      title: Text(member['name']),
                      subtitle: Text(member['email']),
                      trailing: Text(member['status']),
                      onTap: () {
                        // Navigate to member details
                      },
                    ),
                  );
                },
              ),
    );
  }
}
