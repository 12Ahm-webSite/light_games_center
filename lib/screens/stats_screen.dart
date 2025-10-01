import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/stats_manager.dart';
import '../welcome_screen.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int coinFlips = 0;
  int diceRolls = 0;
  int ticTacToeGames = 0;
  int decisions = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    coinFlips = await StatsManager.totalCoinFlips;
    diceRolls = await StatsManager.totalDiceRolls;
    ticTacToeGames = await StatsManager.totalTicTacToeGames;
    decisions = await StatsManager.totalDecisions;
    setState(() {});
  }

  Future<void> _resetStats() async {
    await StatsManager.resetAllStats();
    _loadStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإحصائيات'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const WelcomeScreen()),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetStats,
            tooltip: 'إعادة التعيين',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          ),
        ),
        child: Column(
          children: [
            // العنوان
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'إحصائيات اللعب',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ).animate().fadeIn(duration: 500.ms),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildStatCard(
                    'رمي العملات',
                    coinFlips,
                    Icons.monetization_on,
                    Colors.amber,
                  ).animate().fadeIn(duration: 600.ms).slideX(begin: 0.5),

                  _buildStatCard(
                    'رمي النرد',
                    diceRolls,
                    Icons.casino,
                    Colors.green,
                  ).animate().fadeIn(duration: 700.ms).slideX(begin: 0.5),

                  _buildStatCard(
                    'مباريات XO',
                    ticTacToeGames,
                    Icons.grid_3x3,
                    Colors.red,
                  ).animate().fadeIn(duration: 800.ms).slideX(begin: 0.5),

                  _buildStatCard(
                    'قرارات عشوائية',
                    decisions,
                    Icons.help,
                    Colors.purple,
                  ).animate().fadeIn(duration: 900.ms).slideX(begin: 0.5),

                  // إجمالي النقاط
                  Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(
                            'الإجمالي',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[800],
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            '${coinFlips + diceRolls + ticTacToeGames + decisions}',
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          Text(
                            'نشاط كلي',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(duration: 1000.ms).slideY(begin: 0.5),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, int count, IconData icon, Color color) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 30),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            count.toString(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}