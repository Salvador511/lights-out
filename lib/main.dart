import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

void main() {
  runApp(const LightsOutApp());
}

class LightsOutApp extends StatelessWidget {
  const LightsOutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lights Out F1',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.red,
      ),
      home: const F1ReactionTest(),
    );
  }
}

enum GameState {
  ready,
  lightingUp,
  waiting,
  go,
  result,
  falseStart,
}

class F1ReactionTest extends StatefulWidget {
  const F1ReactionTest({super.key});

  @override
  State<F1ReactionTest> createState() => _F1ReactionTestState();
}

class _F1ReactionTestState extends State<F1ReactionTest> {
  GameState _gameState = GameState.ready;
  int _activeLights = 0;
  double? _reactionTime;
  Timer? _timer;
  DateTime? _lightsOutTime;

  final List<Color> _lightColors = List.filled(5, Colors.grey.shade800);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTest() {
    setState(() {
      _gameState = GameState.lightingUp;
      _activeLights = 0;
      _reactionTime = null;
      _lightColors.fillRange(0, 5, Colors.grey.shade800);
    });

    _lightUpSequence();
  }

  void _lightUpSequence() {
    _timer?.cancel();
    
    // Encender las luces una por una
    _timer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (_activeLights < 5) {
        setState(() {
          _lightColors[_activeLights] = Colors.red;
          _activeLights++;
        });
      } else {
        timer.cancel();
        _waitAndTurnOff();
      }
    });
  }

  void _waitAndTurnOff() {
    // Esperar un tiempo aleatorio entre 1-5 segundos
    final random = Random();
    final waitTime = 1000 + random.nextInt(4000);

    setState(() {
      _gameState = GameState.waiting;
    });

    _timer = Timer(Duration(milliseconds: waitTime), () {
      setState(() {
        _gameState = GameState.go;
        _lightColors.fillRange(0, 5, Colors.grey.shade800);
        _lightsOutTime = DateTime.now();
      });
    });
  }

  void _handleTap() {
    if (_gameState == GameState.ready || _gameState == GameState.result || _gameState == GameState.falseStart) {
      _startTest();
    } else if (_gameState == GameState.go) {
      // Calcular tiempo de reacción
      final reactionTime = DateTime.now().difference(_lightsOutTime!).inMilliseconds;
      setState(() {
        _reactionTime = reactionTime / 1000.0;
        _gameState = GameState.result;
      });
      _timer?.cancel();
    } else if (_gameState == GameState.lightingUp || _gameState == GameState.waiting) {
      // Salida en falso
      setState(() {
        _gameState = GameState.falseStart;
      });
      _timer?.cancel();
    }
  }

  String _getResultMessage() {
    if (_gameState == GameState.falseStart) {
      return 'FALSE START!';
    }
    
    if (_reactionTime == null) return '';
    
    if (_reactionTime! < 0.200) {
      return 'INCREDIBLE!';
    } else if (_reactionTime! < 0.300) {
      return 'EXCELLENT!';
    } else if (_reactionTime! < 0.400) {
      return 'GOOD';
    } else {
      return 'KEEP TRYING';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _handleTap,
        child: Container(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_gameState == GameState.ready) ...[
                  const Icon(Icons.touch_app, size: 40, color: Colors.white),
                  const SizedBox(height: 12),
                  const Text(
                    'TAP TO START',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ] else if (_gameState == GameState.lightingUp || 
                           _gameState == GameState.waiting) ...[
                  // Mostrar las 5 luces
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: 20,
                        height: 35,
                        decoration: BoxDecoration(
                          color: _lightColors[index],
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.grey.shade700, width: 1),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _gameState == GameState.waiting ? 'WAIT...' : '',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.yellow,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ] else if (_gameState == GameState.go) ...[
                  // Luces apagadas - momento de reaccionar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: 20,
                        height: 35,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade800,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.grey.shade700, width: 1),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'GO! GO! GO!',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ] else if (_gameState == GameState.result) ...[
                  Text(
                    '${_reactionTime!.toStringAsFixed(3)}s',
                    style: const TextStyle(
                      fontSize: 32,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getResultMessage(),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'TAP TO RETRY',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ] else if (_gameState == GameState.falseStart) ...[
                  const Icon(Icons.close, size: 50, color: Colors.red),
                  const SizedBox(height: 12),
                  const Text(
                    'FALSE START!',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Wait for lights out!',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'TAP TO RETRY',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
