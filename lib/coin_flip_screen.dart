import 'dart:math';
import 'package:coin_flip/utils/audio_manager.dart';
import 'package:coin_flip/utils/stats_manager.dart';
import 'package:coin_flip/utils/vibration_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'welcome_screen.dart';

class CoinFlipScreen extends StatefulWidget {
  const CoinFlipScreen({super.key});

  @override
  State<CoinFlipScreen> createState() => _CoinFlipScreenState();
}

class _CoinFlipScreenState extends State<CoinFlipScreen>
    with SingleTickerProviderStateMixin {
  bool _isFlipping = false;
  bool _showResult = false;
  int _headsCount = 0;
  int _tailsCount = 0;
  String _result = '';
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _flipCoin() {
    if (_isFlipping) return;

    setState(() {
      _isFlipping = true;
      _showResult = false;
    });
    // في دالة _flipCoin بعد setState
    StatsManager.incrementCoinFlips();
    AudioManager.playCoinFlip();
    VibrationService.vibrate();
    _animationController.reset();
    _animationController.forward();

    Future.delayed(const Duration(milliseconds: 1500), () {
      final random = Random();
      final isHeads = random.nextBool();

      setState(() {
        _isFlipping = false;
        _showResult = true;
        _result = isHeads ? 'وجه' : 'علامة';

        if (isHeads) {
          _headsCount++;
        } else {
          _tailsCount++;
        }
      });
    });
  }

  void _resetStats() {
    setState(() {
      _headsCount = 0;
      _tailsCount = 0;
      _showResult = false;
      _result = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenHeight < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('رمي العملة'),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // عنوان التطبيق
                Text(
                  'رمي العملة',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 24 : 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: isSmallScreen ? 10 : 20),

                // شرح بسيط
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmallScreen ? 10 : 20,
                  ),
                  child: Text(
                    'اضغط على الزر لرمي العملة ومعرفة ما إذا كانت ستظهر وجه أم علامة',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : 16,
                      color: Colors.white70,
                    ),
                  ),
                ),
                SizedBox(height: isSmallScreen ? 20 : 40),

                // عرض العملة
                _buildCoin(isSmallScreen),
                SizedBox(height: isSmallScreen ? 20 : 40),

                // زر الرمي
                ElevatedButton(
                  onPressed: _flipCoin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmallScreen ? 30 : 40,
                      vertical: isSmallScreen ? 15 : 20,
                    ),
                    textStyle: TextStyle(
                      fontSize: isSmallScreen ? 18 : 22,
                      fontWeight: FontWeight.bold,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(_isFlipping ? 'جاري الرمي...' : 'أرمي العملة'),
                ),
                SizedBox(height: isSmallScreen ? 20 : 30),

                // النتيجة
                if (_showResult)
                  Container(
                        padding: EdgeInsets.all(isSmallScreen ? 12 : 20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'النتيجة: $_result',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 20 : 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 300.ms)
                      .slide(begin: const Offset(0, 0.2)),

                SizedBox(height: isSmallScreen ? 20 : 40),

                // الإحصائيات
                _buildStats(isSmallScreen),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCoin(bool isSmallScreen) {
    final coinSize = isSmallScreen ? 120.0 : 180.0;
    final iconSize = isSmallScreen ? 40.0 : 70.0;
    final textSize = isSmallScreen ? 16.0 : 24.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: coinSize,
      height: coinSize,
      decoration: BoxDecoration(
        color: _isFlipping ? Colors.blueGrey : Colors.amber,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: Colors.orange, width: 4),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_isFlipping)
            Icon(Icons.autorenew, size: iconSize, color: Colors.white)
                .animate(
                  onPlay: (controller) => controller.repeat(reverse: true),
                )
                .rotate(duration: 800.ms)
          else if (_showResult)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _result == 'وجه' ? Icons.face : Icons.star,
                  size: iconSize,
                  color: Colors.brown,
                ),
                SizedBox(height: isSmallScreen ? 5 : 10),
                Text(
                  _result,
                  style: TextStyle(
                    fontSize: textSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                ),
              ],
            )
          else
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.help_outline, size: iconSize, color: Colors.brown),
                SizedBox(height: isSmallScreen ? 5 : 10),
                Text(
                  '؟',
                  style: TextStyle(
                    fontSize: textSize * 1.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStats(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            'الإحصائيات',
            style: TextStyle(
              fontSize: isSmallScreen ? 18 : 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: isSmallScreen ? 8 : 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem(
                'وجه',
                _headsCount,
                Icons.face,
                Colors.green,
                isSmallScreen,
              ),
              _buildStatItem(
                'علامة',
                _tailsCount,
                Icons.star,
                Colors.orange,
                isSmallScreen,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    int count,
    IconData icon,
    Color color,
    bool isSmallScreen,
  ) {
    return Column(
      children: [
        Icon(icon, size: isSmallScreen ? 30 : 40, color: color),
        SizedBox(height: isSmallScreen ? 5 : 10),
        Text(
          label,
          style: TextStyle(fontSize: isSmallScreen ? 14 : 18, color: color),
        ),
        SizedBox(height: isSmallScreen ? 3 : 5),
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: isSmallScreen ? 20 : 28,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
