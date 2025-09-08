class EventsRootResponse {
  final bool success;
  final String message;
  final int code;
  final EventsData data;

  EventsRootResponse({
    required this.success,
    required this.message,
    required this.code,
    required this.data,
  });

  factory EventsRootResponse.fromJson(Map<String, dynamic> json) {
    return EventsRootResponse(
      success: json['success'],
      message: json['message'],
      code: json['code'],
      data: EventsData.fromJson(json['data']),
    );
  }
}

class EventsData {
  final List<Event> events;
  final Pagination pagination;

  EventsData({required this.events, required this.pagination});

  factory EventsData.fromJson(Map<String, dynamic> json) {
    return EventsData(
      events: (json['events'] as List).map((e) => Event.fromJson(e)).toList(),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }
}

class Event {
  final int id;
  final String title;
  final String description;
  final String location;
  final String startDate;
  final String endDate;
  final String status;
  final String eventType;
  final String? imageUrl;
  final String createdAt;
  final String? updatedAt;
  final CreatedBy createdBy;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.eventType,
    this.imageUrl,
    required this.createdAt,
    this.updatedAt,
    required this.createdBy,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      location: json['location'],
      startDate: json['start_date'],
      endDate: json['end_date'],
      status: json['status'],
      eventType: json['event_type'],
      imageUrl: json['image_url'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      createdBy: CreatedBy.fromJson(json['created_by']),
    );
  }
}

class CreatedBy {
  final int id;
  final String name;

  CreatedBy({required this.id, required this.name});

  factory CreatedBy.fromJson(Map<String, dynamic> json) {
    return CreatedBy(id: json['id'], name: json['name']);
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
