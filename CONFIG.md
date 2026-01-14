## 🔧 Configuración del Proyecto - Control de Pileta

Este archivo contiene valores y configuraciones importantes que debes actualizar antes de desplegar.

---

## 📝 Configuraciones Requeridas

### 1. Firebase Project ID
**Archivo:** `firebase.json`, `.firebaserc`
- Actualiza con tu Project ID de Firebase Console

### 2. Firebase Storage Bucket
**Archivo:** `functions/index.js` (línea 30)
```javascript
bucket: "YOUR_BUCKET_NAME"  // Reemplazar con: tu-proyecto-id.appspot.com
```

### 3. Backend Python URL
**Archivo:** `functions/index.js` (línea 24)
```javascript
const PYTHON_BACKEND_URL = "http://localhost:8000"
```

**Opciones:**
- Desarrollo: `http://localhost:8000`
- Cloud Run: `https://pool-analysis-backend-xxxxx.run.app`
- Heroku: `https://tu-app.herokuapp.com`
- Railway: `https://tu-app.up.railway.app`

**Alternativa con variable de entorno:**
```bash
firebase functions:config:set python.backend_url="https://tu-backend.com"
```

### 4. Nombre de la Aplicación
**Archivos a actualizar:**
- `flutter_application_1/pubspec.yaml`: 
  ```yaml
  name: flutter_application_1  # Cambiar a: control_pileta
  description: "App para control de calidad de agua de pileta"
  ```

- `android/app/src/main/AndroidManifest.xml`:
  ```xml
  android:label="Control Pileta"  # Ya está configurado
  ```

- iOS: `ios/Runner/Info.plist` → CFBundleName

### 5. Package Name (Android)
**Archivo:** `android/app/build.gradle.kts`
```kotlin
namespace = "com.example.flutter_application_1"  // Cambiar a: com.tuempresa.controlpileta
applicationId = "com.example.flutter_application_1"  // Cambiar a: com.tuempresa.controlpileta
```

### 6. Bundle Identifier (iOS)
**En Xcode:**
1. Abrir `ios/Runner.xcworkspace`
2. Seleccionar Runner → General
3. Bundle Identifier: `com.tuempresa.controlpileta`

---

## 🔐 Archivos Sensibles (NO compartir)

Estos archivos contienen credenciales y NO deben subirse a GitHub:

### Flutter
- ❌ `android/app/google-services.json`
- ❌ `ios/Runner/GoogleService-Info.plist`
- ❌ `lib/firebase_options.dart` (puede contener API keys)
- ❌ `android/key.properties`
- ❌ `*.keystore`, `*.jks`

### Firebase Functions
- ❌ `.env`
- ❌ `service-account-key.json`

### Python Backend
- ❌ `.env`
- ❌ `*.pem`, `*.key`

---

## ✅ Valores por Defecto Actuales

### Rangos Óptimos (Editable en código)
**Archivo:** `python_backend/main.py`

```python
# pH óptimo: 7.0 - 7.8
# Cloro óptimo: 1.0 - 3.0 ppm
```

Puedes ajustar estos valores según tus necesidades.

### Límites de Tamaño
**Archivo:** `storage.rules`
```
Max tamaño de imagen: 10MB
```

**Archivo:** `flutter_application_1/lib/screens/captura_screen.dart`
```dart
maxWidth: 1920
maxHeight: 1080
imageQuality: 85
```

### Timeout de Funciones
**Archivo:** `functions/index.js`
```javascript
timeout: 60000  // 60 segundos para análisis
```

---

## 🎨 Personalización de Colores

**Archivo:** `flutter_application_1/lib/main.dart`
```dart
colorScheme: ColorScheme.fromSeed(
  seedColor: Colors.blue,  // Cambiar a tu color principal
  brightness: Brightness.light,
),
```

---

## 📊 Calibración de Colores (Avanzado)

Los rangos de colores en `python_backend/main.py` son aproximados.

### Para calibrar con tus tiras específicas:

1. Toma fotos de tiras con valores conocidos
2. Ejecuta este código:
```python
import cv2
import numpy as np

img = cv2.imread('tu_tira.jpg')
hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)

# Región de interés (ajusta coordenadas)
roi = hsv[y1:y2, x1:x2]
avg_color = np.mean(roi, axis=(0,1))
print(f"HSV: {avg_color}")
```

3. Actualiza los rangos en `PH_COLOR_RANGES` y `CLORO_COLOR_RANGES`

---

## 🌍 Configuración Regional

### Idioma de la App
Actualmente en español. Para agregar más idiomas, usa `flutter_localizations`.

### Formato de Fecha
**Archivo:** Varias pantallas
```dart
DateFormat('dd/MM/yyyy HH:mm')  // Formato español
```

Cambiar a:
- US: `'MM/dd/yyyy hh:mm a'`
- ISO: `'yyyy-MM-dd HH:mm'`

---

## 🔄 Versiones

### App Flutter
**Archivo:** `pubspec.yaml`
```yaml
version: 1.0.0+1
# Formato: MAJOR.MINOR.PATCH+BUILD_NUMBER
```

### Backend Python
**Archivo:** `python_backend/main.py`
```python
"version": "1.0"
```

---

## 📱 Iconos y Splash Screen

### Cambiar Icono
1. Reemplaza: `android/app/src/main/res/mipmap-*/ic_launcher.png`
2. O usa `flutter_launcher_icons` package

### Cambiar Splash Screen
**Archivos:**
- Android: `android/app/src/main/res/drawable/launch_background.xml`
- iOS: `ios/Runner/Assets.xcassets/LaunchImage.imageset/`

---

## 🚀 Checklist Pre-Despliegue

- [ ] Actualizar bucket name en `functions/index.js`
- [ ] Configurar URL del backend Python
- [ ] Cambiar nombre del package (Android) y bundle ID (iOS)
- [ ] Actualizar reglas de seguridad con autenticación
- [ ] Generar keystore para firma de APK
- [ ] Configurar variables de entorno
- [ ] Actualizar privacy policy y términos
- [ ] Probar en dispositivos reales
- [ ] Revisar permisos en AndroidManifest.xml
- [ ] Configurar Firebase Analytics (opcional)

---

## 📞 Ayuda

Si necesitas ayuda con alguna configuración:
1. Revisa [GETTING_STARTED.md](GETTING_STARTED.md)
2. Consulta [DEPLOYMENT.md](DEPLOYMENT.md)
3. Revisa la documentación oficial

---

**Última actualización:** Enero 2026
