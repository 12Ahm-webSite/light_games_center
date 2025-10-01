import 'package:shared_preferences/shared_preferences.dart';
import 'achievement_manager.dart';

class StatsManager {
  static const String _coinFlipsKey = 'total_coin_flips';
  static const String _diceRollsKey = 'total_dice_rolls';
  static const String _ticTacToeGamesKey = 'total_tic_tac_toe_games';
  static const String _decisionsKey = 'total_decisions';
  static const String _totalWinsKey = 'total_wins';
  static const String _totalLossesKey = 'total_losses';

  static Future<int> get totalCoinFlips async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_coinFlipsKey) ?? 0;
  }

  static Future<int> get totalDiceRolls async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_diceRollsKey) ?? 0;
  }

  static Future<int> get totalTicTacToeGames async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_ticTacToeGamesKey) ?? 0;
  }

  static Future<int> get totalDecisions async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_decisionsKey) ?? 0;
  }

  static Future<int> get totalWins async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_totalWinsKey) ?? 0;
  }

  static Future<int> get totalLosses async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_totalLossesKey) ?? 0;
  }

  static Future<double> get winRate async {
    final wins = await totalWins;
    final losses = await totalLosses;
    final total = wins + losses;
    return total > 0 ? (wins / total) * 100 : 0;
  }

  static Future<void> incrementCoinFlips() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_coinFlipsKey) ?? 0;
    await prefs.setInt(_coinFlipsKey, current + 1);

    // تحديث الإنجازات
    await AchievementManager.updateAchievement('coin_master', 1);
    await AchievementManager.updateAchievement('first_game', 1);
    await AchievementManager.updateAchievement('collector', 1);
  }

  static Future<void> incrementDiceRolls() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_diceRollsKey) ?? 0;
    await prefs.setInt(_diceRollsKey, current + 1);

    // تحديث الإنجازات
    await AchievementManager.updateAchievement('dice_king', 1);
    await AchievementManager.updateAchievement('first_game', 1);
    await AchievementManager.updateAchievement('collector', 1);
  }

  static Future<void> incrementTicTacToeGames() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_ticTacToeGamesKey) ?? 0;
    await prefs.setInt(_ticTacToeGamesKey, current + 1);

    // تحديث الإنجازات
    await AchievementManager.updateAchievement('xo_champion', 1);
    await AchievementManager.updateAchievement('first_game', 1);
    await AchievementManager.updateAchievement('collector', 1);
  }

  static Future<void> incrementDecisions() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_decisionsKey) ?? 0;
    await prefs.setInt(_decisionsKey, current + 1);

    // تحديث الإنجازات
    await AchievementManager.updateAchievement('decision_maker', 1);
    await AchievementManager.updateAchievement('first_game', 1);
    await AchievementManager.updateAchievement('collector', 1);
  }

  static Future<void> incrementWins() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_totalWinsKey) ?? 0;
    await prefs.setInt(_totalWinsKey, current + 1);

    // تحديث إنجازات الفوز
    await AchievementManager.updateAchievement('speed_demon', 1);
  }

  static Future<void> incrementLosses() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_totalLossesKey) ?? 0;
    await prefs.setInt(_totalLossesKey, current + 1);
  }

  // دالة جديدة لتحديث إنجاز المثالي (جميع النرد 6)
  static Future<void> checkPerfectDiceRoll(List<int> diceValues) async {
    if (diceValues.isNotEmpty && diceValues.every((value) => value == 6)) {
      await AchievementManager.updateAchievement('perfectionist', 1);
    }
  }

  // دالة للتحقق من إنجاز السرعة (3 ألعاب في دقيقة)
  static Future<void> checkSpeedAchievement() async {
    // يمكن تطبيق منطق توقيت هنا
    await AchievementManager.updateAchievement('speed_demon', 1);
  }

  // دالة للحصول على إحصائيات شاملة
  static Future<Map<String, dynamic>> getComprehensiveStats() async {
    return {
      'coinFlips': await totalCoinFlips,
      'diceRolls': await totalDiceRolls,
      'ticTacToeGames': await totalTicTacToeGames,
      'decisions': await totalDecisions,
      'wins': await totalWins,
      'losses': await totalLosses,
      'winRate': await winRate,
      'totalActivities': await _getTotalActivities(),
      'unlockedAchievements': await AchievementManager.getUnlockedCount(),
    };
  }

  static Future<int> _getTotalActivities() async {
    return (await totalCoinFlips) +
        (await totalDiceRolls) +
        (await totalTicTacToeGames) +
        (await totalDecisions);
  }

  static Future<void> resetAllStats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_coinFlipsKey);
    await prefs.remove(_diceRollsKey);
    await prefs.remove(_ticTacToeGamesKey);
    await prefs.remove(_decisionsKey);
    await prefs.remove(_totalWinsKey);
    await prefs.remove(_totalLossesKey);

    // لا نعيد تعيين الإنجازات هنا، يجب أن تكون منفصلة
  }

  // دالة للحصول على إحصائيات الأسبوع
  static Future<Map<String, int>> getWeeklyStats() async {
    // يمكن تطبيق منطق لحساب إحصائيات الأسبوع
    return {
      'coinFlips': await totalCoinFlips,
      'diceRolls': await totalDiceRolls,
      'ticTacToeGames': await totalTicTacToeGames,
      'decisions': await totalDecisions,
    };
  }

  // دالة لتحديث إنجاز الجامع (عند فتح إنجازات جديدة)
  static Future<void> updateCollectorAchievement() async {
    final unlockedCount = await AchievementManager.getUnlockedCount();
    await AchievementManager.updateAchievement('collector', unlockedCount);
  }
}