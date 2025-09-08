class Complaint {
  final int id;
  final String complaintId;
  final String title;
  final String description;
  final String category;
  final String priority;
  final String status;
  final Member? member;
  final String? assignedTo;
  final DateTime createdAt;
  final DateTime updatedAt;

  Complaint({
    required this.id,
    required this.complaintId,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    this.member,
    this.assignedTo,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id: json['id'],
      complaintId: json['complaint_id'],
      title: json['title'],
      description: json['description'],
      category: json['category'],
      priority: json['priority'],
      status: json['status'],
      member: json['member'] != null ? Member.fromJson(json['member']) : null,
      assignedTo: json['assigned_to'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}

class Member {
  final String name;
  final String? email;
  final String? phone;

  Member({required this.name, this.email, this.phone});

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
    );
  }
}
