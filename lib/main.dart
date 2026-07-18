import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Required for HapticFeedback

void main() => runApp(const BoxBreathingApp());

class BoxBreathingApp extends StatelessWidget {
  const BoxBreathingApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: const BreathingScreen(),
    );
  }
}

enum BreatheState {
  inhale('Inhale'),
  holdIn('Hold'),
  exhale('Exhale'),
  holdOut('Hold');

  final String title;
  const BreatheState(this.title);
}

class BreathingScreen extends StatefulWidget {
  const BreathingScreen({Key? key}) : super(key: key);

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen> with SingleTickerProviderStateMixin {
  BreatheState _currentState = BreatheState.inhale;
  late AnimationController _animationController;
  Timer? _timer;
  
  // User-adjustable box settings
  int _boxDuration = 4; 
  int _secondsLeft = 4;
  bool _isActive = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: _boxDuration),
    );
  }

  void _startCycle() {
    // Heavy vibration initialization hint to the user
    HapticFeedback.heavyImpact(); 
    
    setState(() {
      _isActive = true;
      _secondsLeft = _boxDuration;
      _currentState = BreatheState.inhale;
      _animationController.duration = Duration(seconds: _boxDuration);
    });
    _runStep();
  }

  void _runStep() {
    // Trigger a distinct medium thud vibration on every state transition
    HapticFeedback.heavyImpact();

    if (_currentState == BreatheState.inhale) {
      _animationController.forward(from: 0.0);
    } else if (_currentState == BreatheState.exhale) {
      _animationController.reverse(from: 1.0);
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsLeft > 1) {
          _secondsLeft--;
          // Optional: Light tick vibration every second countdown
          // HapticFeedback.selectionClick(); 
        } else {
          _secondsLeft = _boxDuration;
          int nextIndex = (_currentState.index + 1) % BreatheState.values.length;
          _currentState = BreatheState.values[nextIndex];
          _timer?.cancel();
          _runStep();
        }
      });
    });
  }

  void _stopCycle() {
    _timer?.cancel();
    _animationController.stop();
    HapticFeedback.lightImpact();
    setState(() {
      _isActive = false;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Main Interactive Breathing Area
          Positioned.fill(
            child: GestureDetector(
              onTap: _isActive ? _stopCycle : _startCycle,
              behavior: HitTestBehavior.opaque,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      double scale = 1.0 + (_animationController.value * 1.0);
                      if (_currentState == BreatheState.holdIn) scale = 2.0;
                      if (_currentState == BreatheState.holdOut) scale = 1.0;

                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.tealAccent.withOpacity(0.25),
                            border: Border.all(color: Colors.tealAccent, width: 2),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 80),
                  Text(
                    _isActive ? _currentState.title : 'Box Breathing',
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w300, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _isActive ? '$_secondsLeft s' : 'Tap anywhere to start',
                    style: TextStyle(fontSize: 18, color: Colors.white.withOpacity(0.5)),
                  ),
                ],
              ),
            ),
          ),
          
          // Custom Duration Selector (Hidden during active breathing session to maintain zero UI)
          if (!_isActive)
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Text(
                    'Box Size: $_boxDuration seconds',
                    style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [3, 4, 5, 6, 7, 8].map((size) {
                      final isSelected = _boxDuration == size;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: ChoiceChip(
                          label: Text('$size s'),
                          selected: isSelected,
                          selectedColor: Colors.tealAccent.withOpacity(0.3),
                          onSelected: (bool selected) {
                            if (selected) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _boxDuration = size;
                                _secondsLeft = size;
                              });
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
