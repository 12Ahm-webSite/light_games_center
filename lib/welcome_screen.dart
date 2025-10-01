import 'package:coin_flip/screens/achievements_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'coin_flip_screen.dart';
import 'dice_screen.dart';
import 'tictactoe_screen.dart';
import 'random_decision_screen.dart';
import 'package:coin_flip/screens/stats_screen.dart';
import '../utils/audio_manager.dart';
import '../utils/vibration_service.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مركز الألعاب'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.leaderboard),
            onPressed: () {
              AudioManager.playClick();
              Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const StatsScreen())
              );
            },
            tooltip: 'الإحصائيات',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              AudioManager.playClick();
              _showSettingsDialog(context);
            },
            tooltip: 'الإعدادات',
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
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // شعار التطبيق
              const Icon(Icons.casino, size: 100, color: Colors.white)
                  .animate(onPlay: (controller) => controller.repeat())
                  .shake(duration: 2000.ms, hz: 2),

              const SizedBox(height: 20),

              // عنوان التطبيق
              const Text(
                'مركز الألعاب',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ).animate().fadeIn(duration: 800.ms).slideY(begin: -0.5),

              const SizedBox(height: 10),

              // وصف التطبيق
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  'اختر لعبة للبدأ',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: Colors.white70),
                ),
              ).animate().fadeIn(duration: 1000.ms),

              const SizedBox(height: 50),

              // قائمة الخيارات
              _buildGameOption(
                context,
                icon: Icons.monetization_on,
                title: 'رمي العملة',
                subtitle: 'وجه أم علامة؟',
                onTap: () {
                  AudioManager.playClick();
                  VibrationService.vibrate();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CoinFlipScreen(),
                    ),
                  );
                },
              ).animate().fadeIn(duration: 1200.ms).slideX(begin: 0.5),
              // أضف هذا في قائمة الألعاب
              _buildGameOption(
                context,
                icon: Icons.emoji_events,
                title: 'الإنجازات',
                subtitle: 'شاهد إنجازاتك وتحدياتك',
                onTap: () {
                  AudioManager.playClick();
                  VibrationService.vibrate();
                  Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AchievementsScreen())
                  );
                },
              ).animate().fadeIn(duration: 2200.ms).slideX(begin: 0.5),
              _buildGameOption(
                context,
                icon: Icons.casino,
                title: 'رمي النرد',
                subtitle: 'رمي نرد رقمي مع خيارات متعددة',
                onTap: () {
                  AudioManager.playClick();
                  VibrationService.vibrate();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const DiceScreen()),
                  );
                },
              ).animate().fadeIn(duration: 1400.ms).slideX(begin: 0.5),

              _buildGameOption(
                context,
                icon: Icons.grid_3x3,
                title: 'لعبة XO',
                subtitle: 'لعبة XO مع إمكانية المسح',
                onTap: () {
                  AudioManager.playClick();
                  VibrationService.vibrate();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TicTacToeScreen(),
                    ),
                  );
                },
              ).animate().fadeIn(duration: 1600.ms).slideX(begin: 0.5),

              _buildGameOption(
                context,
                icon: Icons.help,
                title: 'القرار العشوائي',
                subtitle: 'عجلة الحظ واقتباسات عشوائية',
                onTap: () {
                  AudioManager.playClick();
                  VibrationService.vibrate();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RandomDecisionScreen(),
                    ),
                  );
                },
              ).animate().fadeIn(duration: 1800.ms).slideX(begin: 0.5),

              // إحصائيات
              _buildGameOption(
                context,
                icon: Icons.leaderboard,
                title: 'الإحصائيات',
                subtitle: 'شاهد إحصائيات لعبك',
                onTap: () {
                  AudioManager.playClick();
                  VibrationService.vibrate();
                  Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const StatsScreen())
                  );
                },
              ).animate().fadeIn(duration: 2000.ms).slideX(begin: 0.5),
            ],
          ),
        ),
      ),
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('الإعدادات'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: const Text('الصوت'),
              value: true,
              onChanged: (value) {
                AudioManager.toggleSound(value);
                if (value) AudioManager.playClick();
              },
            ),
            SwitchListTile(
              title: const Text('الاهتزاز'),
              value: true,
              onChanged: (value) {
                VibrationService.toggleVibration(value);
                if (value) VibrationService.vibrate();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              AudioManager.playClick();
              Navigator.pop(context);
            },
            child: const Text('تم'),
          ),
        ],
      ),
    );
  }

  Widget _buildGameOption(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required Function() onTap,
      }) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 30, color: Colors.blue),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 20, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}