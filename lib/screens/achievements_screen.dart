import 'package:flutter/material.dart';
import 'package:mtw/models/achievement.dart';
import 'package:mtw/services/api_service.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({Key? key}) : super(key: key);

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  List<Achievement> achievements = [];
  bool isLoading = true;
  String errorMessage = '';
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    fetchAchievements();
  }

  Future<void> fetchAchievements() async {
    try {
      final response = await apiService.getAchievements();
      
      if (response['success'] == true) {
        final achievementsData = AchievementsRootResponse.fromJson(response);
        setState(() {
          achievements = achievementsData.data.achievements;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = response['message'] ?? 'Failed to load achievements';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching achievements: $e';
        isLoading = false;
      });
    }
  }

  Future<void> refreshAchievements() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });
    await fetchAchievements();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
        backgroundColor: Colors.amber,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: refreshAchievements,
          ),
        ],
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : errorMessage.isNotEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(errorMessage),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: refreshAchievements,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            : achievements.isEmpty
            ? const Center(
                child: Text('No achievements found'),
              )
            : ListView.builder(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 12,
                  bottom: MediaQuery.of(context).padding.bottom + 12,
                ),
                physics: const BouncingScrollPhysics(),
                itemCount: achievements.length,
                itemBuilder: (context, index) {
                  final achievement = achievements[index];
                  return AchievementCard(achievement: achievement);
                },
              ),
      ),
    );
  }
}

class AchievementCard extends StatelessWidget {
  final Achievement achievement;

  const AchievementCard({Key? key, required this.achievement}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: achievement.isUnlocked ? Colors.white : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AchievementDetailsScreen(achievement: achievement),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: achievement.isUnlocked 
                        ? _getCategoryColor(achievement.category)
                        : Colors.grey[300],
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Icon(
                    _getIconForBadge(achievement.badgeIcon),
                    size: 30,
                    color: achievement.isUnlocked ? Colors.white : Colors.grey,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        achievement.title,
                        style: TextStyle(
                          fontWeight: achievement.isUnlocked 
                              ? FontWeight.bold 
                              : FontWeight.normal,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        achievement.description,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getCategoryColor(achievement.category)
                                  .withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              achievement.category,
                              style: TextStyle(
                                fontSize: 11,
                                color: _getCategoryColor(achievement.category),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${achievement.points} pts',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.amber,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (achievement.isUnlocked)
                  const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 24,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getIconForBadge(String badgeIcon) {
    switch (badgeIcon.toLowerCase()) {
      case 'star':
        return Icons.star;
      case 'trophy':
        return Icons.emoji_events;
      case 'medal':
        return Icons.military_tech;
      case 'certificate':
        return Icons.card_membership;
      case 'badge':
        return Icons.workspace_premium;
      default:
        return Icons.emoji_events;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'education':
        return Colors.blue;
      case 'community':
        return Colors.green;
      case 'leadership':
        return Colors.purple;
      case 'volunteer':
        return Colors.orange;
      case 'performance':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class AchievementDetailsScreen extends StatelessWidget {
  final Achievement achievement;

  const AchievementDetailsScreen({Key? key, required this.achievement}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(achievement.title),
        backgroundColor: Colors.amber,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: achievement.isUnlocked 
                      ? _getCategoryColor(achievement.category)
                      : Colors.grey[300],
                  borderRadius: BorderRadius.circular(60),
                ),
                child: Icon(
                  _getIconForBadge(achievement.badgeIcon),
                  size: 60,
                  color: achievement.isUnlocked ? Colors.white : Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              achievement.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getCategoryColor(achievement.category),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  achievement.category.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (achievement.isUnlocked)
              Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 48,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Unlocked on ${achievement.unlockedAt ?? achievement.createdAt}',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            _buildDetailRow(Icons.description, 'Description', achievement.description),
            _buildDetailRow(Icons.assignment, 'Criteria', achievement.criteria),
            _buildDetailRow(Icons.star, 'Points', '${achievement.points} points'),
            _buildDetailRow(Icons.calendar_today, 'Created', achievement.createdAt),
            if (achievement.isUnlocked && achievement.unlockedAt != null)
              _buildDetailRow(Icons.lock_open, 'Unlocked', achievement.unlockedAt!),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForBadge(String badgeIcon) {
    switch (badgeIcon.toLowerCase()) {
      case 'star':
        return Icons.star;
      case 'trophy':
        return Icons.emoji_events;
      case 'medal':
        return Icons.military_tech;
      case 'certificate':
        return Icons.card_membership;
      case 'badge':
        return Icons.workspace_premium;
      default:
        return Icons.emoji_events;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'education':
        return Colors.blue;
      case 'community':
        return Colors.green;
      case 'leadership':
        return Colors.purple;
      case 'volunteer':
        return Colors.orange;
      case 'performance':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
