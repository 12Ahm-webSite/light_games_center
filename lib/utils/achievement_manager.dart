import 'package:shared_preferences/shared_preferences.dart';
import '../models/achievement.dart';

class AchievementManager {
  static const String _achievementsKey = 'user_achievements';

  static final List<Achievement> _allAchievements = [
    Achievement(
      id: 'first_game',
      title: 'البداية',
      description: 'العب أول لعبة',
      icon: '🎮',
      target: 1,
      currentProgress: 0,
      isUnlocked: false,
    ),
    Achievement(
      id: 'coin_master',
      title: 'ساحر العملة',
      description: 'ارمي العملة 10 مرات',
      icon: '🪙',
      target: 10,
      currentProgress: 0,
      isUnlocked: false,
    ),
    Achievement(
      id: 'dice_king',
      title: 'ملك النرد',
      description: 'ارمي النرد 15 مرة',
      icon: '🎲',
      target: 15,
      currentProgress: 0,
      isUnlocked: false,
    ),
    Achievement(
      id: 'xo_champion',
      title: 'بطل XO',
      description: 'العب 5 مباريات XO',
      icon: '⭕',
      target: 5,
      currentProgress: 0,
      isUnlocked: false,
    ),
    Achievement(
      id: 'decision_maker',
      title: 'صانع القرار',
      description: 'خذ 10 قرارات عشوائية',
      icon: '🎯',
      target: 10,
      currentProgress: 0,
      isUnlocked: false,
    ),
    Achievement(
      id: 'speed_demon',
      title: 'البرق',
      description: 'العب 3 ألعاب في أقل من دقيقة',
      icon: '⚡',
      target: 3,
      currentProgress: 0,
      isUnlocked: false,
    ),
    Achievement(
      id: 'collector',
      title: 'الجامع',
      description: 'افتح 10 إنجازات',
      icon: '🏆',
      target: 10,
      currentProgress: 0,
      isUnlocked: false,
    ),
    Achievement(
      id: 'perfectionist',
      title: 'المثالي',
      description: 'ارمي النرد وحصل على 6 في جميع النرد',
      icon: '⭐',
      target: 1,
      currentProgress: 0,
      isUnlocked: false,
    ),
  ];

  static Future<List<Achievement>> getAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getStringList(_achievementsKey);

    if (savedData == null) {
      return _allAchievements;
    }

    final updatedAchievements = _allAchievements.map((achievement) {
      final savedAchievement = savedData.firstWhere(
            (data) => data.startsWith('${achievement.id}:'),
        orElse: () => '',
      );

      if (savedAchievement.isNotEmpty) {
        final parts = savedAchievement.split(':');
        final progress = int.tryParse(parts[1]) ?? 0;
        final isUnlocked = parts[2] == 'true';
        final unlockedAt = parts.length > 3 && parts[3].isNotEmpty
            ? DateTime.tryParse(parts[3])
            : null;

        return achievement.copyWith(
          currentProgress: progress,
          isUnlocked: isUnlocked,
          unlockedAt: unlockedAt,
        );
      }
      return achievement;
    }).toList();

    return updatedAchievements;
  }

  static Future<void> updateAchievement(String id, int progress) async {
    final achievements = await getAchievements();
    final achievementIndex = achievements.indexWhere((a) => a.id == id);

    if (achievementIndex != -1) {
      final achievement = achievements[achievementIndex];
      final newProgress = achievement.currentProgress + progress;
      final isUnlocked = newProgress >= achievement.target;

      achievements[achievementIndex] = achievement.copyWith(
        currentProgress: newProgress.clamp(0, achievement.target),
        isUnlocked: isUnlocked || achievement.isUnlocked,
        unlockedAt: isUnlocked && !achievement.isUnlocked ? DateTime.now() : achievement.unlockedAt,
      );

      await _saveAchievements(achievements);
    }
  }

  static Future<void> _saveAchievements(List<Achievement> achievements) async {
    final prefs = await SharedPreferences.getInstance();
    final data = achievements.map((achievement) {
      return '${achievement.id}:${achievement.currentProgress}:${achievement.isUnlocked}:${achievement.unlockedAt?.toIso8601String() ?? ""}';
    }).toList();

    await prefs.setStringList(_achievementsKey, data);
  }

  static Future<int> getUnlockedCount() async {
    final achievements = await getAchievements();
    return achievements.where((a) => a.isUnlocked).length;
  }

  static Future<void> resetAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_achievementsKey);
  }
}