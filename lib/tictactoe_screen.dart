import 'package:coin_flip/utils/audio_manager.dart';
import 'package:coin_flip/utils/stats_manager.dart';
import 'package:coin_flip/utils/vibration_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'welcome_screen.dart';

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({super.key});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  List<String> gameState = List.filled(9, '');
  String currentPlayer = 'X';
  bool gameActive = true;
  List<int> xHistory = [];
  List<int> oHistory = [];
  List<int>? winningCells;

  final List<List<int>> winningConditions = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8], // صفوف
    [0, 3, 6], [1, 4, 7], [2, 5, 8], // أعمدة
    [0, 4, 8], [2, 4, 6]             // أقطار
  ];

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = MediaQuery.of(context).size.height < 700;

    return Scaffold(
      appBar: AppBar(
        title: const Text('لعبة XO مع المسح'),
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
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1a2a6c), Color(0xFFb21f1f), Color(0xFFfdbb2d)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Column(
              children: [
                // العنوان
                Text(
                  'لعبة XO مع المسح',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 24 : 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ).animate().fadeIn(duration: 500.ms),

                SizedBox(height: isSmallScreen ? 10 : 20),

                // التعليمات
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'كل لاعب يمكن أن يكون لديه 3 علامات فقط. عند وضع الرابعة، تختفي أول علامة وضعها!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : 16,
                      color: Colors.white,
                    ),
                  ),
                ).animate().fadeIn(duration: 600.ms),

                SizedBox(height: isSmallScreen ? 15 : 25),

                // مؤشر اللاعبين
                _buildPlayerIndicators(isSmallScreen),

                SizedBox(height: isSmallScreen ? 15 : 25),

                // حالة اللعبة
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _getStatusMessage(),
                    style: TextStyle(
                      fontSize: isSmallScreen ? 18 : 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ).animate().fadeIn(duration: 700.ms),

                SizedBox(height: isSmallScreen ? 15 : 25),

                // لوحة اللعبة
                _buildGameBoard(isSmallScreen),

                SizedBox(height: isSmallScreen ? 20 : 30),

                // التاريخ
                _buildHistory(isSmallScreen),

                SizedBox(height: isSmallScreen ? 20 : 30),

                // زر إعادة اللعبة
                ElevatedButton(
                  onPressed: _resetGame,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmallScreen ? 30 : 40,
                      vertical: isSmallScreen ? 15 : 20,
                    ),
                    textStyle: TextStyle(
                      fontSize: isSmallScreen ? 18 : 20,
                      fontWeight: FontWeight.bold,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text('إعادة اللعبة'),
                ).animate().fadeIn(duration: 900.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerIndicators(bool isSmallScreen) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildPlayerIndicator('X', isSmallScreen),
        SizedBox(width: isSmallScreen ? 20 : 40),
        _buildPlayerIndicator('O', isSmallScreen),
      ],
    );
  }

  Widget _buildPlayerIndicator(String player, bool isSmallScreen) {
    bool isActive = currentPlayer == player && gameActive;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 16 : 20,
        vertical: isSmallScreen ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: player == 'X'
            ? Colors.red.withOpacity(isActive ? 0.3 : 0.1)
            : Colors.blue.withOpacity(isActive ? 0.3 : 0.1),
        borderRadius: BorderRadius.circular(25),
        boxShadow: isActive ? [
          BoxShadow(
            color: player == 'X'
                ? Colors.red.withOpacity(0.5)
                : Colors.blue.withOpacity(0.5),
            blurRadius: 10,
            spreadRadius: 2,
          )
        ] : [],
      ),
      child: Text(
        'لاعب $player',
        style: TextStyle(
          fontSize: isSmallScreen ? 16 : 18,
          fontWeight: FontWeight.bold,
          color: player == 'X' ? Colors.red : Colors.blue,
        ),
      ),
    );
  }

  Widget _buildGameBoard(bool isSmallScreen) {
    final double cellSize = isSmallScreen ? 80.0 : 100.0;

    return Container(
      width: cellSize * 3 + 20,
      height: cellSize * 3 + 20,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
      ),
      padding: const EdgeInsets.all(10),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemCount: 9,
        itemBuilder: (context, index) {
          return _buildGameCell(index, cellSize);
        },
      ),
    );
  }

  Widget _buildGameCell(int index, double size) {
    bool isWinningCell = winningCells?.contains(index) ?? false;

    return GestureDetector(
      onTap: () => _handleCellTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isWinningCell
              ? Colors.green.withOpacity(0.3)
              : Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              gameState[index],
              key: ValueKey('${gameState[index]}_$index'),
              style: TextStyle(
                fontSize: size * 0.4,
                fontWeight: FontWeight.bold,
                color: gameState[index] == 'X' ? Colors.red : Colors.blue,
                shadows: [
                  Shadow(
                    blurRadius: 10,
                    color: gameState[index] == 'X'
                        ? Colors.red.withOpacity(0.7)
                        : Colors.blue.withOpacity(0.7),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistory(bool isSmallScreen) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildHistorySection('X', xHistory, isSmallScreen),
        _buildHistorySection('O', oHistory, isSmallScreen),
      ],
    );
  }

  Widget _buildHistorySection(String player, List<int> history, bool isSmallScreen) {
    return Container(
      width: isSmallScreen ? 120 : 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            'تاريخ $player',
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : 16,
              fontWeight: FontWeight.bold,
              color: player == 'X' ? Colors.red : Colors.blue,
            ),
          ),
          const SizedBox(height: 8),
          ...history.asMap().entries.map((entry) {
            final index = entry.key;
            final cellIndex = entry.value;
            return Text(
              'الحركة ${index + 1}: خلية ${cellIndex + 1}',
              style: TextStyle(
                fontSize: isSmallScreen ? 12 : 14,
                color: Colors.white70,
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  void _handleCellTap(int index) {
    if (gameState[index].isNotEmpty || !gameActive) return;

    setState(() {
      _placeMark(index);

      if (_checkWin()) {
        gameActive = false;
        return;
      }

      if (_checkDraw()) {
        gameActive = false;
        return;
      }

      _changePlayer();
    });
  }

  void _placeMark(int index) {
    gameState[index] = currentPlayer;

    if (currentPlayer == 'X') {
      xHistory.add(index);
      if (xHistory.length > 3) {
        final oldestMove = xHistory.removeAt(0);
        gameState[oldestMove] = '';
      }
    } else {
      oHistory.add(index);
      if (oHistory.length > 3) {
        final oldestMove = oHistory.removeAt(0);
        gameState[oldestMove] = '';
      }
    }
  }

  void _changePlayer() {
    currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
  }

  bool _checkWin() {
    for (final condition in winningConditions) {
      final [a, b, c] = condition;
      if (gameState[a].isNotEmpty &&
          gameState[a] == gameState[b] &&
          gameState[a] == gameState[c]) {
        winningCells = condition;
        return true;
      }
    }
    return false;
  }

  bool _checkDraw() {
    return !gameState.contains('');
  }

  String _getStatusMessage() {
    if (!gameActive) {
      if (winningCells != null) {
        return 'فاز لاعب $currentPlayer!';
      }
      return 'تعادل!';
    }
    return 'دور لاعب $currentPlayer';
  }

  void _resetGame() {
    setState(() {
      gameState = List.filled(9, '');
      currentPlayer = 'X';
      gameActive = true;
      xHistory.clear();
      oHistory.clear();
      winningCells = null;
    });
    // في بداية _handleCellTap
    AudioManager.playClick();
    VibrationService.vibrate();

// عند الفوز
    AudioManager.playWin();
    VibrationService.vibrateWin();

// عند بداية اللعبة
    StatsManager.incrementTicTacToeGames();
  }
}