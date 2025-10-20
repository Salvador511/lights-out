# ⌚ Configuración del Emulador WearOS

## 📋 Requisitos Previos

- Android Studio instalado (versión Arctic Fox o superior)
- Flutter SDK configurado
- Espacio en disco: ~4GB para el emulador

## 🚀 Paso a Paso: Configurar Emulador WearOS

### 1. Abrir Android Studio

Abre Android Studio (no necesitas crear un proyecto).

### 2. Acceder al Device Manager

- **Menú**: `Tools` → `Device Manager`
- O usa el icono de dispositivo en la barra de herramientas
- O presiona: **⌘+⇧+A** (Mac) / **Ctrl+Shift+A** (Windows/Linux) y escribe "Device Manager"

### 3. Crear Nuevo Dispositivo Virtual

1. Haz clic en **"Create Device"**
2. En la ventana que aparece, selecciona:
   - **Categoría**: `Wear OS`
   - **Dispositivo recomendado**: 
     - `Wear OS Small Round` (para pantallas circulares) o
     - `Wear OS Square` (para pantallas cuadradas)
   - **Resolución típica**: 384 x 384 px

3. Haz clic en **"Next"**

### 4. Seleccionar Imagen del Sistema

1. En la pestaña **"Recommended"**, selecciona:
   - **API Level 30** (Android 11 - Wear OS 3) o superior
   - Si no está descargada, haz clic en **"Download"** junto a la versión
   
2. Espera a que se descargue la imagen (puede tardar varios minutos)

3. Haz clic en **"Next"**

### 5. Verificar Configuración AVD

1. **Nombre del AVD**: Puedes dejarlo como está o cambiarlo (ej: "WearOS_Lights_Out")
2. **Startup orientation**: Portrait
3. **Configuración avanzada** (opcional):
   - **RAM**: 1GB (suficiente para desarrollo)
   - **VM heap**: 256 MB
   - **Internal Storage**: 2GB

4. Haz clic en **"Finish"**

### 6. Iniciar el Emulador

1. En Device Manager, encuentra tu emulador WearOS
2. Haz clic en el botón **▶️ Play** para iniciarlo
3. Espera a que el emulador arranque completamente (1-3 minutos)

## 🎯 Ejecutar la App en el Emulador

### Desde la Terminal

```bash
# Navegar al directorio del proyecto
cd /Users/salvadororozco/code/proyecto-flutter/lights_out

# Listar dispositivos disponibles
flutter devices

# Deberías ver algo como:
# sdk gphone64 arm64 (emulator) • emulator-5554 • android-arm64 • Android 11 (API 30)

# Ejecutar la app
flutter run

# O especifica el dispositivo si tienes varios:
flutter run -d emulator-5554
```

### Desde VS Code

1. Asegúrate de que el emulador esté corriendo
2. Abre la paleta de comandos: `⌘+⇧+P` (Mac) / `Ctrl+Shift+P` (Windows/Linux)
3. Escribe: `Flutter: Select Device`
4. Selecciona tu emulador WearOS
5. Presiona `F5` o usa el botón de **Run** en VS Code

## 🔧 Solución de Problemas

### ❌ "No devices found"

**Solución:**
```bash
# Verifica que el emulador esté corriendo
adb devices

# Si no aparece, reinicia ADB
adb kill-server
adb start-server

# Vuelve a verificar
flutter devices
```

### ❌ El emulador es muy lento

**Soluciones:**
1. Habilita **Hardware Acceleration**:
   - Mac: Instala HAXM desde Android Studio SDK Manager
   - Linux: Verifica que KVM esté habilitado
   - Windows: Instala Intel HAXM o usa Hyper-V

2. Aumenta la RAM del AVD:
   - Device Manager → Tu AVD → Edit (✏️)
   - Advanced Settings → RAM: 2048 MB

3. Usa un emulador con API más reciente (mejor optimización)

### ❌ "Gradle build failed"

**Solución:**
```bash
# Limpia el proyecto
cd android
./gradlew clean

# Vuelve al directorio raíz
cd ..

# Ejecuta nuevamente
flutter run
```

### ❌ La app se instala pero no se abre

**Solución:**
1. Verifica que el emulador haya terminado de arrancar completamente
2. Busca la app manualmente en el drawer de aplicaciones del emulador
3. Intenta:
```bash
flutter run --verbose
```
Para ver logs detallados del error

## 📱 Alternativa: Usar Dispositivo WearOS Real

### Requisitos
- Reloj con WearOS 2.0 o superior
- Cable USB o conexión WiFi

### Habilitar Modo Desarrollador

1. En el reloj, ve a: **Ajustes** → **Sistema** → **Acerca de**
2. Toca **"Número de compilación"** 7 veces
3. Aparecerá un mensaje: "Ahora eres desarrollador"
4. Vuelve a Ajustes → **Opciones para desarrolladores**
5. Activa:
   - ✅ **Depuración por ADB**
   - ✅ **Depuración vía WiFi** (si usarás WiFi)

### Conectar por WiFi

1. En el reloj, en **Opciones para desarrolladores**:
   - Nota la dirección IP (ej: 192.168.1.100)
   
2. En tu computadora:
```bash
# Conectar al reloj (reemplaza con tu IP)
adb connect 192.168.1.100:5555

# Verificar conexión
adb devices

# Ejecutar la app
flutter run
```

### Conectar por USB (si tu reloj lo soporta)

1. Conecta el reloj con cable USB
2. Acepta la depuración USB en el reloj
3. Verifica:
```bash
adb devices
```
4. Ejecuta:
```bash
flutter run
```

## 🎨 Consejos para Probar la App

### Prueba Diferentes Tamaños

Crea múltiples AVDs para probar en:
- Pantalla circular pequeña (320x320)
- Pantalla circular grande (454x454)
- Pantalla cuadrada (280x280)

### Simula Condiciones Reales

1. **Batería baja**: 
   - Device Manager → AVD → Settings → Battery → 15%
   
2. **Diferentes DPI**:
   - Prueba en dispositivos con diferentes densidades de píxeles

3. **Modo Ambiente**:
   - Después de unos segundos sin interacción, el reloj entra en ambient mode

## 📊 Monitoreo de Performance

### Ver Logs en Tiempo Real
```bash
flutter logs
```

### Profiling de Performance
```bash
flutter run --profile
```

### DevTools
```bash
flutter pub global activate devtools
flutter pub global run devtools
```

## 🎯 Atajos Útiles del Emulador

Mientras la app está corriendo en la terminal:

| Atajo | Acción |
|-------|--------|
| `r` | Hot reload (recarga rápida) |
| `R` | Hot restart (reinicio completo) |
| `h` | Lista todos los atajos disponibles |
| `q` | Detener la app |
| `d` | Detach (mantener app corriendo) |

## 🔄 Actualizar la App

Después de hacer cambios en el código:

```bash
# Si la app está corriendo, simplemente presiona:
r

# Para cambios más profundos (cambios en assets, etc.):
R

# O detén y vuelve a ejecutar:
q
flutter run
```

## 📚 Recursos Adicionales

- [Android Studio Setup](https://developer.android.com/studio)
- [WearOS Emulator Guide](https://developer.android.com/training/wearables/get-started/creating)
- [Flutter Device Testing](https://docs.flutter.dev/testing/integration-tests)
- [ADB Commands Reference](https://developer.android.com/studio/command-line/adb)

## ✅ Checklist de Verificación

Antes de empezar a desarrollar, verifica:

- [ ] Android Studio instalado
- [ ] Flutter SDK configurado (`flutter doctor`)
- [ ] Emulador WearOS creado
- [ ] Emulador puede iniciar correctamente
- [ ] `flutter devices` muestra el emulador
- [ ] La app se instala sin errores
- [ ] Puedes ver la interfaz en el emulador

---

¡Listo para desarrollar! 🚀⌚
