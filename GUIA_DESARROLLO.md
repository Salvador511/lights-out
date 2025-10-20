# 📚 Guía de Desarrollo - Lights Out F1 WearOS

## 🎯 Visión General del Proyecto

Has creado una aplicación de test de reflejos inspirada en el sistema de semáforos de Fórmula 1, optimizada para dispositivos WearOS.

## 🏗️ Arquitectura de la Aplicación

### 1. Estructura de Widgets

```
LightsOutApp (MaterialApp)
    └── WatchScreen (WatchShape)
        └── F1ReactionTest (StatefulWidget)
```

#### **LightsOutApp**
- Widget raíz de la aplicación
- Configura el tema oscuro (fondo negro, color primario rojo)
- Define el título de la app

#### **WatchScreen**
- Envuelve la app con `WatchShape` del paquete `wear`
- Adapta la UI a pantallas circulares o cuadradas automáticamente
- Detecta el tipo de reloj y ajusta el diseño

#### **F1ReactionTest**
- Widget principal con toda la lógica del juego
- Maneja estados, timers y la interfaz de usuario

### 2. Estados del Juego

```dart
enum GameState {
  ready,        // Listo para comenzar
  lightingUp,   // Encendiendo luces
  waiting,      // Esperando tiempo aleatorio
  go,           // ¡Momento de reaccionar!
  result,       // Mostrando resultado
  falseStart,   // Salida en falso
}
```

### 3. Variables Clave

```dart
GameState _gameState          // Estado actual del juego
int _activeLights            // Número de luces encendidas (0-5)
double? _reactionTime        // Tiempo de reacción en segundos
Timer? _timer                // Timer para secuencias
DateTime? _lightsOutTime     // Momento cuando se apagan las luces
List<Color> _lightColors     // Colores de las 5 luces
```

## 🔄 Flujo de Ejecución

### Inicio del Test (`_startTest`)
1. Resetea el estado a `lightingUp`
2. Limpia variables anteriores
3. Apaga todas las luces (gris oscuro)
4. Inicia la secuencia de encendido

### Secuencia de Encendido (`_lightUpSequence`)
1. Usa `Timer.periodic` con 800ms de intervalo
2. Enciende una luz roja cada iteración
3. Después de 5 luces, cancela el timer
4. Llama a `_waitAndTurnOff()`

### Espera y Apagado (`_waitAndTurnOff`)
1. Genera tiempo aleatorio entre 1-5 segundos
2. Cambia estado a `waiting`
3. Después del tiempo aleatorio:
   - Apaga todas las luces
   - Marca el tiempo actual (`_lightsOutTime`)
   - Cambia estado a `go`

### Manejo de Taps (`_handleTap`)
Comportamiento según el estado:

| Estado | Acción |
|--------|--------|
| `ready`, `result`, `falseStart` | Inicia nuevo test |
| `go` | Calcula tiempo de reacción, muestra resultado |
| `lightingUp`, `waiting` | Marca como salida en falso |

## 🎨 Diseño de UI por Estado

### Ready (Listo)
```
┌─────────────┐
│   👆 ICON   │
│             │
│TAP TO START │
└─────────────┘
```

### Lighting Up / Waiting (Encendiendo/Esperando)
```
┌─────────────┐
│ ⬛⬛⬛⬛⬛  │ (Luces grises)
│ 🟥🟥🟥⬛⬛  │ (Luces rojas)
│   WAIT...   │
└─────────────┘
```

### Go (¡Adelante!)
```
┌─────────────┐
│ ⬛⬛⬛⬛⬛  │ (Todas apagadas)
│             │
│ GO! GO! GO! │
└─────────────┘
```

### Result (Resultado)
```
┌─────────────┐
│  0.235s     │ (Grande, verde)
│             │
│ EXCELLENT!  │
│             │
│TAP TO RETRY │
└─────────────┘
```

### False Start (Salida en Falso)
```
┌─────────────┐
│     ❌      │
│             │
│FALSE START! │
│Wait for...  │
│             │
│TAP TO RETRY │
└─────────────┘
```

## 🎯 Lógica de Evaluación

```dart
String _getResultMessage() {
  if (_reactionTime < 0.200) return 'INCREDIBLE!';
  if (_reactionTime < 0.300) return 'EXCELLENT!';
  if (_reactionTime < 0.400) return 'GOOD';
  return 'KEEP TRYING';
}
```

### Benchmarks de Reacción

| Tiempo | Evaluación | Contexto |
|--------|-----------|----------|
| < 0.100s | Imposible | Probablemente anticipación |
| 0.100-0.200s | Excepcional | Nivel de piloto F1 profesional |
| 0.200-0.300s | Excelente | Muy buenos reflejos |
| 0.300-0.400s | Bueno | Reflejos normales |
| > 0.400s | Mejorable | Necesita práctica |

## 🔧 Configuración Técnica WearOS

### AndroidManifest.xml

```xml
<!-- Indica que es una app para relojes -->
<uses-feature android:name="android.hardware.type.watch" />

<!-- App standalone (no requiere teléfono) -->
<meta-data
    android:name="com.google.android.wearable.standalone"
    android:value="true" />

<!-- Soporte para ambient mode -->
<meta-data
    android:name="android.support.wearable.activity.wearableActivity"
    android:value="true" />
```

### build.gradle.kts

```kotlin
minSdk = 26  // WearOS 2.0+ requiere API 26
```

## 🚀 Mejoras Futuras Sugeridas

### 1. Persistencia de Datos
```dart
// Usar shared_preferences o hive
dependencies:
  shared_preferences: ^2.2.2

// Guardar mejor tiempo
void _saveBestTime(double time) async {
  final prefs = await SharedPreferences.getInstance();
  final bestTime = prefs.getDouble('best_time');
  if (bestTime == null || time < bestTime) {
    await prefs.setDouble('best_time', time);
  }
}
```

### 2. Vibración
```dart
dependencies:
  vibration: ^1.8.4

// Vibrar cuando se apagan las luces
import 'package:vibration/vibration.dart';

void _waitAndTurnOff() {
  // ... código existente ...
  Vibration.vibrate(duration: 100);
}
```

### 3. Sonidos
```dart
dependencies:
  audioplayers: ^5.2.1

// Reproducir sonido de cada luz
import 'package:audioplayers/audioplayers.dart';

final player = AudioPlayer();

void _playLightSound() {
  player.play(AssetSource('sounds/beep.mp3'));
}
```

### 4. Historial de Intentos
```dart
class Attempt {
  final DateTime timestamp;
  final double reactionTime;
  final bool wasFalseStart;
  
  Attempt({
    required this.timestamp,
    required this.reactionTime,
    required this.wasFalseStart,
  });
}

List<Attempt> _attempts = [];
```

### 5. Gráfico de Progreso
```dart
dependencies:
  fl_chart: ^0.68.0

// Mostrar gráfico de últimos 10 intentos
Widget _buildProgressChart() {
  // Implementar LineChart con fl_chart
}
```

### 6. Ambient Mode
```dart
// Modo de pantalla siempre encendida con UI simplificada
import 'package:wear/wear.dart';

@override
Widget build(BuildContext context) {
  return AmbientMode(
    builder: (context, mode, child) {
      return mode == WearMode.active 
        ? _buildActiveUI() 
        : _buildAmbientUI();
    },
  );
}
```

## 🧪 Testing

### Tests Unitarios Sugeridos

```dart
// test/main_test.dart
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('F1ReactionTest', () {
    test('Initial state should be ready', () {
      // Test estado inicial
    });
    
    test('False start detected correctly', () {
      // Test detección de salida en falso
    });
    
    test('Reaction time calculated correctly', () {
      // Test cálculo de tiempo
    });
  });
}
```

## 📱 Debugging en WearOS

### Ver logs en tiempo real
```bash
flutter logs
```

### Inspeccionar UI
```bash
flutter run --observatory-port=8888
# Abrir DevTools en navegador
```

### Performance profiling
```bash
flutter run --profile
```

## 🎓 Conceptos Aprendidos

1. **StatefulWidget**: Manejo de estado mutable
2. **Timer**: Programación de eventos asíncronos
3. **GestureDetector**: Detección de interacciones del usuario
4. **Enum**: Definición de estados del juego
5. **WearOS**: Adaptación a dispositivos wearables
6. **Material Design**: Principios de diseño en Flutter

## 📖 Recursos Adicionales

- [Flutter WearOS Documentation](https://pub.dev/packages/wear)
- [WearOS Developer Guide](https://developer.android.com/training/wearables)
- [Flutter State Management](https://flutter.dev/docs/development/data-and-backend/state-mgmt)
- [Dart Timer Class](https://api.dart.dev/stable/dart-async/Timer-class.html)

## 💡 Tips de Desarrollo

1. **Usa Hot Reload**: `r` en la terminal para recargar cambios rápidamente
2. **Debug con prints**: Usa `print()` para depurar el flujo
3. **Prueba en dispositivo real**: El emulador puede no reflejar el rendimiento real
4. **Optimiza el tamaño**: Las luces deben ser visibles en pantallas pequeñas
5. **Considera la batería**: Cancela timers en `dispose()`

---

¡Feliz desarrollo! 🚀🏎️
