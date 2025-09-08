class AchievementsRootResponse {
  final bool success;
  final String message;
  final int code;
  final AchievementsData data;

  AchievementsRootResponse({
    required this.success,
    required this.message,
    required this.code,
    required this.data,
  });

  factory AchievementsRootResponse.fromJson(Map<String, dynamic> json) {
    return AchievementsRootResponse(
      success: json['success'],
      message: json['message'],
      code: json['code'],
      data: AchievementsData.fromJson(json['data']),
    );
  }
}

class AchievementsData {
  final List<Achievement> achievements;
  final Pagination pagination;

  AchievementsData({required this.achievements, required this.pagination});

  factory AchievementsData.fromJson(Map<String, dynamic> json) {
    return AchievementsData(
      achievements: (json['achievements'] as List)
          .map((e) => Achievement.fromJson(e))
          .toList(),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }
}

class Achievement {
  final int id;
  final String title;
  final String description;
  final String category;
  final String badgeIcon;
  final int points;
  final String criteria;
  final bool isUnlocked;
  final String? unlockedAt;
  final String createdAt;
  final String? updatedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.badgeIcon,
    required this.points,
    required this.criteria,
    required this.isUnlocked,
    this.unlockedAt,
    required this.createdAt,
    this.updatedAt,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      category: json['category'],
      badgeIcon: json['badge_icon'],
      points: json['points'],
      criteria: json['criteria'],
      isUnlocked: json['is_unlocked'] ?? false,
      unlockedAt: json['unlocked_at'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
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
