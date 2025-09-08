class RootResponse {
  final bool success;
  final String message;
  final int code;
  final MessagesData data;

  RootResponse({
    required this.success,
    required this.message,
    required this.code,
    required this.data,
  });

  factory RootResponse.fromJson(Map<String, dynamic> json) {
    return RootResponse(
      success: json['success'],
      message: json['message'],
      code: json['code'],
      data: MessagesData.fromJson(json['data']),
    );
  }
}

class MessagesData {
  final List<Message> messages;
  final Pagination pagination;

  MessagesData({required this.messages, required this.pagination});

  factory MessagesData.fromJson(Map<String, dynamic> json) {
    return MessagesData(
      messages:
          (json['messages'] as List).map((e) => Message.fromJson(e)).toList(),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }
}

class Message {
  final int id;
  final String subject;
  final String message;
  final String messageType;
  final String recipientType;
  final List<dynamic> recipientList;
  final String status;
  final SentBy sentBy;
  final String? scheduledAt;
  final String sentAt;
  final String createdAt;
  final String? updatedAt;
  bool isRead;

  Message({
    required this.id,

    required this.subject,
    required this.message,
    required this.messageType,
    required this.recipientType,
    required this.recipientList,
    required this.status,
    required this.sentBy,
    this.scheduledAt,
    required this.sentAt,
    required this.createdAt,
    this.updatedAt,
    this.isRead = false,
  });

  factory Message.fromJson(Map<String, dynamic> json) {

    return Message(
      id: json['id'],
      subject: json['subject'],
      message: json['message'],
      messageType: json['message_type'] ?? '',
      recipientType: json['recipient_type'],
      recipientList: json['recipient_list'] ?? [],
      status: json['status'],
      sentBy: SentBy.fromJson(json['sent_by']),
      scheduledAt: json['scheduled_at'],
      sentAt: json['sent_at'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}

class SentBy {
  final int id;
  final String name;

  SentBy({required this.id, required this.name});

  factory SentBy.fromJson(Map<String, dynamic> json) {
    return SentBy(id: json['id'], name: json['name']);
  }
}

class Pagination {
  final int currentPage;
  final int totalPages;
  final int totalRecords;
  final int perPage;
  final bool hasNext;
  final bool hasPrev;

  Pagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalRecords,
    required this.perPage,
    required this.hasNext,
    required this.hasPrev,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: json['current_page'],
      totalPages: json['total_pages'],
      totalRecords: json['total_records'],
      perPage: json['per_page'],
      hasNext: json['has_next'],
      hasPrev: json['has_prev'],
    );
  }
}
