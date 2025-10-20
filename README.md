# lights_out

# 🏎️ Lights Out F1 - Test de Reflejos para WearOS

Una aplicación para WearOS que simula el test de reflejos de inicio de carrera de Fórmula 1.

## 🎯 Características

- **Secuencia de luces F1**: 5 luces rojas que se encienden progresivamente
- **Tiempo de reacción**: Mide tu velocidad de reacción en milisegundos
- **Detección de salida en falso**: Si tocas antes de tiempo, se detecta
- **Optimizado para WearOS**: Interfaz adaptada a pantallas circulares y cuadradas
- **Evaluación de rendimiento**: Califica tu tiempo de reacción

## 🎮 Cómo Jugar

1. **Toca la pantalla** para iniciar el test
2. **Observa las luces** rojas encenderse una por una
3. **Espera** a que todas las luces se apaguen
4. **Toca inmediatamente** cuando veas las luces apagarse
5. **Revisa tu tiempo** de reacción

### Evaluación de Tiempos

- **< 0.200s**: ¡INCREÍBLE! 🏆
- **0.200-0.300s**: ¡EXCELENTE! ⭐
- **0.300-0.400s**: BIEN ✓
- **> 0.400s**: SIGUE INTENTANDO 💪

## 🚀 Instalación y Configuración

### Requisitos Previos

- Flutter SDK (3.9.2 o superior)
- Android Studio con WearOS emulator o dispositivo WearOS físico
- Conocimientos básicos de Flutter

### Instalación

```bash
# Clonar el repositorio (si aplica)
git clone <tu-repo>

# Navegar al directorio
cd lights_out

# Instalar dependencias
flutter pub get

# Ejecutar en dispositivo/emulador WearOS
flutter run
```

### Configuración del Emulador WearOS

1. Abre Android Studio
2. Ve a **Device Manager**
3. Crea un nuevo dispositivo virtual:
   - Tipo: **Wear OS**
   - Dispositivo recomendado: **Wear OS Small Round** o **Wear OS Square**
   - API Level: **30 o superior**
4. Inicia el emulador

### Ejecutar en Dispositivo Real

```bash
# Conecta tu reloj WearOS vía WiFi o USB
# Habilita el modo desarrollador en el reloj
# En el reloj: Ajustes > Sistema > Información > Toca "Número de compilación" 7 veces

# Verifica que el dispositivo esté conectado
flutter devices

# Ejecutar la app
flutter run -d <device-id>
```

## 🏗️ Arquitectura del Proyecto

```
lib/
  └── main.dart          # Aplicación principal con lógica del juego
android/
  └── app/
      └── src/
          └── main/
              └── AndroidManifest.xml  # Configuración WearOS
```

### Estados del Juego

La aplicación utiliza una máquina de estados:

- `ready`: Pantalla inicial, esperando que el usuario inicie
- `lightingUp`: Encendiendo las luces progresivamente
- `waiting`: Todas las luces encendidas, esperando tiempo aleatorio
- `go`: ¡Luces apagadas! Momento de reaccionar
- `result`: Mostrando el tiempo de reacción
- `falseStart`: Usuario tocó antes de tiempo

## 🛠️ Tecnologías Utilizadas

- **Flutter**: Framework de desarrollo
- **Dart**: Lenguaje de programación
- **wear package**: Soporte específico para WearOS
- **Material Design**: Sistema de diseño de UI

## 📱 Compatibilidad

- WearOS 2.0+ (API 26+)
- Pantallas circulares y cuadradas
- Dispositivos con Ambient Mode

## 🎨 Personalización

### Cambiar colores

En `main.dart`, modifica el tema:

```dart
theme: ThemeData.dark().copyWith(
  scaffoldBackgroundColor: Colors.black,
  primaryColor: Colors.red,  // Cambia este color
),
```

### Ajustar tiempos

Modifica los valores en el método `_waitAndTurnOff()`:

```dart
final waitTime = 1000 + random.nextInt(4000); // 1-5 segundos
```

### Cambiar cantidad de luces

Ajusta el número de luces en la lista:

```dart
final List<Color> _lightColors = List.filled(5, Colors.grey.shade800); // Cambia 5 por otro número
```

## 🐛 Solución de Problemas

### La app no se instala en WearOS

- Verifica que `minSdk = 26` en `build.gradle.kts`
- Asegúrate de que el dispositivo tenga WearOS 2.0+

### Las luces no se muestran correctamente

- Verifica que el paquete `wear` esté instalado: `flutter pub get`
- Reinicia el emulador/dispositivo

### Problemas de rendimiento

- Asegúrate de estar ejecutando en modo release: `flutter run --release`

## 📝 Próximas Mejoras

- [ ] Guardar historial de mejores tiempos
- [ ] Sonidos de las luces
- [ ] Vibración al apagarse las luces
- [ ] Modo multijugador
- [ ] Estadísticas y gráficos de progreso
- [ ] Diferentes niveles de dificultad

## 📄 Licencia

Este proyecto está bajo la licencia MIT.

## 👨‍💻 Autor

Salvador Orozco

## 🙏 Agradecimientos

Inspirado en el sistema de semáforos de inicio de carrera de la Fórmula 1.
