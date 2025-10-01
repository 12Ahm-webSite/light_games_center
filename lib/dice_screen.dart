import 'dart:math';
import 'package:coin_flip/utils/audio_manager.dart';
import 'package:coin_flip/utils/stats_manager.dart';
import 'package:coin_flip/utils/vibration_service.dart';
import 'package:flutter/material.dart';

class DiceScreen extends StatefulWidget {
  const DiceScreen({super.key});

  @override
  State<DiceScreen> createState() => _DiceScreenState();
}

class _DiceScreenState extends State<DiceScreen>
    with SingleTickerProviderStateMixin {
  final List<Color> _diceColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.pink,
    Colors.amber,
  ];

  final List<Color> _dotColors = [
    Colors.white,
    Colors.black,
    Colors.yellow,
    Colors.blueAccent,
    Colors.greenAccent,
  ];

  int _numberOfDice = 1;
  int _selectedColorIndex = 0;
  int _selectedDotColorIndex = 0;
  List<int> _diceValues = [1];
  int _total = 1;
  bool _isRolling = false;
  late AnimationController _controller;
  final List<Animation<double>> _diceAnimations = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // تهيئة الأنيميشن للنرد
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _diceAnimations.clear();
    for (int i = 0; i < 6; i++) {
      _diceAnimations.add(
        Tween<double>(begin: 0, end: 2 * pi).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(i * 0.1, 1.0, curve: Curves.easeOut),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _rollDice() {
    if (_isRolling) return;

    setState(() {
      _isRolling = true;
    });
    // في دالة _rollDice بعد setState
    StatsManager.incrementDiceRolls();
    StatsManager.checkPerfectDiceRoll(_diceValues); 
    AudioManager.playDiceRoll();
    VibrationService.vibrate();

    _controller.reset();
    _controller.forward();

    // محاكاة عملية الرمي مع أنيميشن
    Future.delayed(const Duration(milliseconds: 1200), () {
      final newValues = List<int>.generate(
        _numberOfDice,
        (index) => _random.nextInt(6) + 1,
      );
      final newTotal = newValues.fold(0, (sum, value) => sum + value);

      setState(() {
        _diceValues = newValues;
        _total = newTotal;
        _isRolling = false;
      });
    });
  }

  void _changeNumberOfDice(int count) {
    if (count < 1 || count > 6) return;

    setState(() {
      _numberOfDice = count;
      _diceValues = List<int>.generate(count, (index) => 1);
      _total = count;
      _initializeAnimations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = MediaQuery.of(context).size.height < 700;

    return Scaffold(
      appBar: AppBar(
        title: const Text('رمي النرد'),
        centerTitle: true,
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(isSmallScreen ? 12.0 : 16.0),
          child: Column(
            children: [
              // خيارات التخصيص
              _buildCustomizationPanel(isSmallScreen),

              SizedBox(height: isSmallScreen ? 15 : 20),

              // عرض النرد
              _buildDiceDisplay(isSmallScreen),

              SizedBox(height: isSmallScreen ? 15 : 20),

              // المجموع
              _buildTotalDisplay(isSmallScreen),

              SizedBox(height: isSmallScreen ? 20 : 30),

              // زر الرمي
              _buildRollButton(isSmallScreen),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomizationPanel(bool isSmallScreen) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: EdgeInsets.all(isSmallScreen ? 12.0 : 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'تخصيص النرد',
              style: TextStyle(
                fontSize: isSmallScreen ? 16 : 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue[700],
              ),
            ),
            SizedBox(height: isSmallScreen ? 10 : 15),

            // عدد النرد
            Row(
              children: [
                Text(
                  'عدد النرد:',
                  style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                ),
                SizedBox(width: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.remove, size: isSmallScreen ? 18 : 20),
                        onPressed: () => _changeNumberOfDice(_numberOfDice - 1),
                      ),
                      Text(
                        _numberOfDice.toString(),
                        style: TextStyle(
                          fontSize: isSmallScreen ? 16 : 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.add, size: isSmallScreen ? 18 : 20),
                        onPressed: () => _changeNumberOfDice(_numberOfDice + 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: isSmallScreen ? 10 : 15),

            // لون النرد
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: isSmallScreen ? 5 : 8),
                  child: Text(
                    'لون النرد:',
                    style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: List.generate(_diceColors.length, (index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedColorIndex = index;
                          });
                        },
                        child: Container(
                          width: isSmallScreen ? 25 : 30,
                          height: isSmallScreen ? 25 : 30,
                          decoration: BoxDecoration(
                            color: _diceColors[index],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _selectedColorIndex == index
                                  ? Colors.black
                                  : Colors.grey[300]!,
                              width: _selectedColorIndex == index ? 3 : 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 2,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),

            SizedBox(height: isSmallScreen ? 10 : 15),

            // لون النقاط
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: isSmallScreen ? 5 : 8),
                  child: Text(
                    'لون النقاط:',
                    style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: List.generate(_dotColors.length, (index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedDotColorIndex = index;
                          });
                        },
                        child: Container(
                          width: isSmallScreen ? 25 : 30,
                          height: isSmallScreen ? 25 : 30,
                          decoration: BoxDecoration(
                            color: _dotColors[index],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _selectedDotColorIndex == index
                                  ? Colors.black
                                  : Colors.grey[300]!,
                              width: _selectedDotColorIndex == index ? 3 : 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 2,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiceDisplay(bool isSmallScreen) {
    final double diceSize = isSmallScreen ? 65 : 80;

    return Container(
      height: isSmallScreen ? 120 : 150,
      child: _isRolling
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  SizedBox(height: isSmallScreen ? 8 : 10),
                  Text(
                    'جاري رمي النرد...',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _numberOfDice,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmallScreen ? 6.0 : 8.0,
                  ),
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateX(_diceAnimations[index % 6].value)
                          ..rotateY(_diceAnimations[index % 6].value),
                        alignment: Alignment.center,
                        child: _buildSingleDie(_diceValues[index], diceSize),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }

  Widget _buildSingleDie(int value, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _diceColors[_selectedColorIndex],
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: _buildDiceDots(value),
    );
  }

  Widget _buildDiceDots(int value) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double dotSize = constraints.maxWidth / 6;

          // تخطيط النقاط لكل وجه من أوجه النرد
          switch (value) {
            case 1:
              return Center(child: _buildDot(dotSize));
            case 2:
              return Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: _buildDot(dotSize),
                  ),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: _buildDot(dotSize),
                  ),
                ],
              );
            case 3:
              return Stack(
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: _buildDot(dotSize),
                  ),
                  Align(alignment: Alignment.center, child: _buildDot(dotSize)),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: _buildDot(dotSize),
                  ),
                ],
              );
            case 4:
              return Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [_buildDot(dotSize), _buildDot(dotSize)],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [_buildDot(dotSize), _buildDot(dotSize)],
                  ),
                ],
              );
            case 5:
              return Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [_buildDot(dotSize), _buildDot(dotSize)],
                  ),
                  Center(child: _buildDot(dotSize)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [_buildDot(dotSize), _buildDot(dotSize)],
                  ),
                ],
              );
            case 6:
              return Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [_buildDot(dotSize), _buildDot(dotSize)],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [_buildDot(dotSize), _buildDot(dotSize)],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [_buildDot(dotSize), _buildDot(dotSize)],
                  ),
                ],
              );
            default:
              return Center(
                child: Text(
                  value.toString(),
                  style: TextStyle(
                    fontSize: dotSize * 2,
                    fontWeight: FontWeight.bold,
                    color: _dotColors[_selectedDotColorIndex],
                  ),
                ),
              );
          }
        },
      ),
    );
  }

  Widget _buildDot(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _dotColors[_selectedDotColorIndex],
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildTotalDisplay(bool isSmallScreen) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.white.withOpacity(0.9),
      child: Padding(
        padding: EdgeInsets.all(isSmallScreen ? 12.0 : 16.0),
        child: Column(
          children: [
            Text(
              'المجموع',
              style: TextStyle(
                fontSize: isSmallScreen ? 16 : 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue[700],
              ),
            ),
            SizedBox(height: isSmallScreen ? 8 : 10),
            Text(
              _total.toString(),
              style: TextStyle(
                fontSize: isSmallScreen ? 28 : 32,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
            SizedBox(height: isSmallScreen ? 5 : 8),
            Text(
              _diceValues.join(' + '),
              style: TextStyle(
                fontSize: isSmallScreen ? 14 : 16,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRollButton(bool isSmallScreen) {
    return ElevatedButton(
      onPressed: _rollDice,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.amber[700],
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 30 : 40,
          vertical: isSmallScreen ? 12 : 15,
        ),
        textStyle: TextStyle(
          fontSize: isSmallScreen ? 18 : 20,
          fontWeight: FontWeight.bold,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 5,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _isRolling ? Icons.autorenew : Icons.casino,
            size: isSmallScreen ? 20 : 24,
          ),
          SizedBox(width: 8),
          Text(_isRolling ? 'جاري الرمي...' : 'أرمي النرد'),
        ],
      ),
    );
  }
}
