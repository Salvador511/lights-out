# 🔮 Mejoras Futuras y Features Avanzados

## 🎯 Roadmap de Features

### Fase 1: Básico ✅ (COMPLETADO)
- [x] Secuencia de 5 luces
- [x] Detección de reacción
- [x] Cálculo de tiempo
- [x] Detección de salida en falso
- [x] UI básica para WearOS

### Fase 2: Experiencia Mejorada 🎨
- [ ] Sonidos y efectos de audio
- [ ] Vibración táctil
- [ ] Animaciones suaves
- [ ] Diferentes temas visuales
- [ ] Modo noche/día

### Fase 3: Persistencia de Datos 💾
- [ ] Guardar mejor tiempo personal
- [ ] Historial de intentos
- [ ] Estadísticas detalladas
- [ ] Exportar datos

### Fase 4: Gamificación 🏆
- [ ] Sistema de logros
- [ ] Niveles de dificultad
- [ ] Desafíos diarios
- [ ] Rankings locales

### Fase 5: Social 👥
- [ ] Compartir resultados
- [ ] Tabla de clasificación online
- [ ] Desafiar amigos
- [ ] Modo multijugador

## 💡 Implementaciones Detalladas

### 1. Sonidos y Vibración

#### Agregar dependencias
```yaml
# pubspec.yaml
dependencies:
  audioplayers: ^5.2.1
  vibration: ^1.8.4
```

#### Implementación
```dart
import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';

class F1ReactionTestWithSound extends StatefulWidget {
  // ... código existente ...
  
  final player = AudioPlayer();
  
  // Reproducir sonido al encender cada luz
  void _playLightSound() async {
    await player.play(AssetSource('sounds/beep_high.mp3'));
  }
  
  // Reproducir sonido cuando se apagan todas
  void _playGoSound() async {
    await player.play(AssetSource('sounds/beep_go.mp3'));
  }
  
  // Vibrar cuando se apagan las luces
  void _vibrateGo() async {
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 100, amplitude: 255);
    }
  }
  
  // Integrar en el código existente
  void _lightUpSequence() {
    _timer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (_activeLights < 5) {
        setState(() {
          _lightColors[_activeLights] = Colors.red;
          _activeLights++;
        });
        _playLightSound(); // 👈 NUEVO
      } else {
        timer.cancel();
        _waitAndTurnOff();
      }
    });
  }
  
  void _waitAndTurnOff() {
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
      _playGoSound();    // 👈 NUEVO
      _vibrateGo();      // 👈 NUEVO
    });
  }
}
```

#### Assets necesarios
```yaml
# pubspec.yaml
flutter:
  assets:
    - assets/sounds/beep_high.mp3
    - assets/sounds/beep_go.mp3
```

### 2. Persistencia con SharedPreferences

#### Agregar dependencia
```yaml
dependencies:
  shared_preferences: ^2.2.2
```

#### Modelo de datos
```dart
class GameStats {
  double? bestTime;
  int totalAttempts;
  int falseStarts;
  List<double> last10Times;
  
  GameStats({
    this.bestTime,
    this.totalAttempts = 0,
    this.falseStarts = 0,
    this.last10Times = const [],
  });
  
  // Serialización
  Map<String, dynamic> toJson() => {
    'bestTime': bestTime,
    'totalAttempts': totalAttempts,
    'falseStarts': falseStarts,
    'last10Times': last10Times,
  };
  
  // Deserialización
  factory GameStats.fromJson(Map<String, dynamic> json) => GameStats(
    bestTime: json['bestTime'] as double?,
    totalAttempts: json['totalAttempts'] as int,
    falseStarts: json['falseStarts'] as int,
    last10Times: (json['last10Times'] as List).cast<double>(),
  );
}
```

#### Service de persistencia
```dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StatsService {
  static const String _statsKey = 'game_stats';
  
  // Guardar estadísticas
  Future<void> saveStats(GameStats stats) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(stats.toJson());
    await prefs.setString(_statsKey, jsonString);
  }
  
  // Cargar estadísticas
  Future<GameStats> loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_statsKey);
    
    if (jsonString == null) {
      return GameStats();
    }
    
    return GameStats.fromJson(jsonDecode(jsonString));
  }
  
  // Actualizar con nuevo intento
  Future<void> recordAttempt(double reactionTime, bool isFalseStart) async {
    final stats = await loadStats();
    
    stats.totalAttempts++;
    
    if (isFalseStart) {
      stats.falseStarts++;
    } else {
      // Actualizar mejor tiempo
      if (stats.bestTime == null || reactionTime < stats.bestTime!) {
        stats.bestTime = reactionTime;
      }
      
      // Agregar a últimos 10
      stats.last10Times.insert(0, reactionTime);
      if (stats.last10Times.length > 10) {
        stats.last10Times.removeLast();
      }
    }
    
    await saveStats(stats);
  }
}
```

#### Integración en el juego
```dart
class _F1ReactionTestState extends State<F1ReactionTest> {
  final StatsService _statsService = StatsService();
  GameStats _stats = GameStats();
  
  @override
  void initState() {
    super.initState();
    _loadStats();
  }
  
  Future<void> _loadStats() async {
    final stats = await _statsService.loadStats();
    setState(() {
      _stats = stats;
    });
  }
  
  void _handleTap() {
    // ... código existente ...
    
    if (_gameState == GameState.go) {
      final reactionTime = DateTime.now().difference(_lightsOutTime!).inMilliseconds;
      setState(() {
        _reactionTime = reactionTime / 1000.0;
        _gameState = GameState.result;
      });
      
      // 👇 NUEVO: Guardar estadísticas
      _statsService.recordAttempt(_reactionTime!, false);
      _loadStats(); // Recargar para actualizar UI
      
      _timer?.cancel();
    } else if (_gameState == GameState.lightingUp || _gameState == GameState.waiting) {
      setState(() {
        _gameState = GameState.falseStart;
      });
      
      // 👇 NUEVO: Registrar salida en falso
      _statsService.recordAttempt(0, true);
      _loadStats();
      
      _timer?.cancel();
    }
  }
}
```

### 3. Pantalla de Estadísticas

```dart
class StatsScreen extends StatelessWidget {
  final GameStats stats;
  
  const StatsScreen({super.key, required this.stats});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Estadísticas')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatCard(
              'Mejor Tiempo',
              stats.bestTime != null 
                ? '${stats.bestTime!.toStringAsFixed(3)}s'
                : 'N/A',
              Icons.timer,
              Colors.green,
            ),
            const SizedBox(height: 12),
            _buildStatCard(
              'Total Intentos',
              '${stats.totalAttempts}',
              Icons.repeat,
              Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildStatCard(
              'Salidas en Falso',
              '${stats.falseStarts}',
              Icons.warning,
              Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Últimos 10 Intentos',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: stats.last10Times.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: Text('#${index + 1}'),
                    title: Text('${stats.last10Times[index].toStringAsFixed(3)}s'),
                    trailing: _getTimeIcon(stats.last10Times[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 10)),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _getTimeIcon(double time) {
    if (time < 0.200) return const Icon(Icons.star, color: Colors.yellow);
    if (time < 0.300) return const Icon(Icons.check_circle, color: Colors.green);
    if (time < 0.400) return const Icon(Icons.check, color: Colors.blue);
    return const Icon(Icons.arrow_forward, color: Colors.grey);
  }
}
```

### 4. Niveles de Dificultad

```dart
enum Difficulty {
  easy,    // 2-6 segundos de espera
  normal,  // 1-5 segundos
  hard,    // 0.5-3 segundos
  extreme, // 0.2-2 segundos
}

class _F1ReactionTestState extends State<F1ReactionTest> {
  Difficulty _difficulty = Difficulty.normal;
  
  (int min, int max) _getWaitTimeRange() {
    switch (_difficulty) {
      case Difficulty.easy:
        return (2000, 6000);
      case Difficulty.normal:
        return (1000, 5000);
      case Difficulty.hard:
        return (500, 3000);
      case Difficulty.extreme:
        return (200, 2000);
    }
  }
  
  void _waitAndTurnOff() {
    final random = Random();
    final (minWait, maxWait) = _getWaitTimeRange();
    final waitTime = minWait + random.nextInt(maxWait - minWait);
    
    // ... resto del código
  }
}

// Widget selector de dificultad
Widget _buildDifficultySelector() {
  return DropdownButton<Difficulty>(
    value: _difficulty,
    items: Difficulty.values.map((d) {
      return DropdownMenuItem(
        value: d,
        child: Text(d.name.toUpperCase()),
      );
    }).toList(),
    onChanged: (value) {
      setState(() {
        _difficulty = value!;
      });
    },
  );
}
```

### 5. Gráfico de Progreso

#### Agregar dependencia
```yaml
dependencies:
  fl_chart: ^0.68.0
```

#### Implementación
```dart
import 'package:fl_chart/fl_chart.dart';

class ProgressChart extends StatelessWidget {
  final List<double> times;
  
  const ProgressChart({super.key, required this.times});
  
  @override
  Widget build(BuildContext context) {
    return LineChart(
      LineChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        minY: 0,
        maxY: times.reduce((a, b) => a > b ? a : b) * 1.2,
        lineBarsData: [
          LineChartBarData(
            spots: times.asMap().entries.map((e) {
              return FlSpot(e.key.toDouble(), e.value);
            }).toList(),
            isCurved: true,
            color: Colors.blue,
            barWidth: 3,
            dotData: FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.blue.withOpacity(0.3),
            ),
          ),
        ],
      ),
    );
  }
}
```

### 6. Sistema de Logros

```dart
enum Achievement {
  firstAttempt('Primer Intento', 'Completa tu primera prueba', Icons.start),
  speedDemon('Demonio de Velocidad', 'Tiempo < 0.200s', Icons.flash_on),
  consistent('Consistente', '5 intentos < 0.300s seguidos', Icons.trending_up),
  dedicated('Dedicado', '100 intentos completados', Icons.military_tech),
  perfectionist('Perfeccionista', '0 salidas en falso en 20 intentos', Icons.verified);
  
  final String name;
  final String description;
  final IconData icon;
  
  const Achievement(this.name, this.description, this.icon);
}

class AchievementChecker {
  static List<Achievement> checkAchievements(GameStats stats) {
    List<Achievement> unlocked = [];
    
    // Primer intento
    if (stats.totalAttempts >= 1) {
      unlocked.add(Achievement.firstAttempt);
    }
    
    // Demonio de velocidad
    if (stats.bestTime != null && stats.bestTime! < 0.200) {
      unlocked.add(Achievement.speedDemon);
    }
    
    // Consistente
    if (stats.last10Times.length >= 5 &&
        stats.last10Times.take(5).every((t) => t < 0.300)) {
      unlocked.add(Achievement.consistent);
    }
    
    // Dedicado
    if (stats.totalAttempts >= 100) {
      unlocked.add(Achievement.dedicated);
    }
    
    // Perfeccionista
    if (stats.totalAttempts >= 20 && stats.falseStarts == 0) {
      unlocked.add(Achievement.perfectionist);
    }
    
    return unlocked;
  }
}

// Widget para mostrar logros
class AchievementCard extends StatelessWidget {
  final Achievement achievement;
  final bool unlocked;
  
  const AchievementCard({
    super.key,
    required this.achievement,
    required this.unlocked,
  });
  
  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: unlocked ? 1.0 : 0.4,
      child: Card(
        child: ListTile(
          leading: Icon(
            achievement.icon,
            color: unlocked ? Colors.yellow : Colors.grey,
            size: 32,
          ),
          title: Text(achievement.name),
          subtitle: Text(achievement.description),
          trailing: unlocked 
            ? const Icon(Icons.check_circle, color: Colors.green)
            : const Icon(Icons.lock, color: Colors.grey),
        ),
      ),
    );
  }
}
```

### 7. Compartir Resultados

#### Agregar dependencia
```yaml
dependencies:
  share_plus: ^7.2.1
  screenshot: ^2.1.0
```

#### Implementación
```dart
import 'package:share_plus/share_plus.dart';

void shareResult(double reactionTime, GameStats stats) {
  final text = '''
🏎️ Lights Out F1 - Test de Reflejos

⏱️ Tiempo de Reacción: ${reactionTime.toStringAsFixed(3)}s
🏆 Mejor Tiempo: ${stats.bestTime?.toStringAsFixed(3) ?? 'N/A'}s
📊 Total Intentos: ${stats.totalAttempts}

¿Puedes superarme?
  ''';
  
  Share.share(text, subject: 'Mi resultado en Lights Out F1');
}

// Botón para compartir
IconButton(
  icon: const Icon(Icons.share),
  onPressed: () => shareResult(_reactionTime!, _stats),
)
```

## 🎨 Temas Personalizables

```dart
class AppThemes {
  static final ThemeData f1RedTheme = ThemeData.dark().copyWith(
    scaffoldBackgroundColor: Colors.black,
    primaryColor: Colors.red,
    colorScheme: const ColorScheme.dark(
      primary: Colors.red,
      secondary: Colors.white,
    ),
  );
  
  static final ThemeData mercTheme = ThemeData.dark().copyWith(
    scaffoldBackgroundColor: Colors.black,
    primaryColor: Colors.cyan,
    colorScheme: const ColorScheme.dark(
      primary: Colors.cyan,
      secondary: Colors.silver,
    ),
  );
  
  static final ThemeData ferrariTheme = ThemeData.dark().copyWith(
    scaffoldBackgroundColor: const Color(0xFF1A0000),
    primaryColor: const Color(0xFFDC0000),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFFDC0000),
      secondary: Colors.yellow,
    ),
  );
}
```

## 📱 UI Mejorada para Pantallas Pequeñas

```dart
class AdaptiveUI {
  static double getFontSize(BuildContext context, double baseSize) {
    final width = MediaQuery.of(context).size.width;
    if (width < 300) return baseSize * 0.8;
    if (width > 400) return baseSize * 1.2;
    return baseSize;
  }
  
  static double getLightSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width < 300 ? 15.0 : 20.0;
  }
}
```

## 🔐 Próximos Pasos Recomendados

1. **Implementar vibración** (más fácil)
2. **Agregar persistencia de datos** (fundamental)
3. **Crear pantalla de estadísticas** (visual)
4. **Añadir sonidos** (experiencia)
5. **Sistema de logros** (engagement)
6. **Gráficos de progreso** (analytics)
7. **Compartir resultados** (viral)

---

¡Elige una feature y comienza a implementar! 🚀
