# 🎯 Guía de Inicio Rápido - Control de Pileta

Esta guía te ayudará a poner en marcha la aplicación en tu entorno local.

## ✅ Prerequisitos

Antes de comenzar, asegúrate de tener instalado:

- ✅ Flutter SDK 3.10.7+ ([Instalar](https://flutter.dev/docs/get-started/install))
- ✅ Python 3.9+ ([Instalar](https://www.python.org/downloads/))
- ✅ Node.js 24+ ([Instalar](https://nodejs.org/))
- ✅ Firebase CLI ([Instalar](https://firebase.google.com/docs/cli))
- ✅ Android Studio o Xcode (según tu plataforma)

## 🚀 Pasos de Configuración

### 1️⃣ Configurar Firebase

```bash
# Instalar Firebase CLI si no lo tienes
npm install -g firebase-tools

# Iniciar sesión
firebase login

# En la raíz del proyecto
firebase init
```

Selecciona:
- **Firestore**: Database
- **Storage**: File storage
- **Functions**: Cloud functions

### 2️⃣ Configurar Flutter App

```bash
cd flutter_application_1

# Instalar dependencias
flutter pub get

# Configurar Firebase para Flutter
# Si no tienes FlutterFire CLI:
dart pub global activate flutterfire_cli

# Configurar Firebase
flutterfire configure

# Ejecutar en emulador/dispositivo
flutter run
```

### 3️⃣ Configurar Backend Python

```bash
cd python_backend

# Crear entorno virtual
python -m venv venv

# Activar entorno virtual
# Windows:
venv\Scripts\activate
# Linux/Mac:
source venv/bin/activate

# Instalar dependencias
pip install -r requirements.txt

# Ejecutar servidor
python main.py
```

El backend estará en: http://localhost:8000

### 4️⃣ Configurar Firebase Functions (Opcional)

```bash
cd functions

# Instalar dependencias
npm install

# Ejecutar localmente (emulador)
firebase emulators:start --only functions

# O desplegar a Firebase
firebase deploy --only functions
```

## 🧪 Probar la Aplicación

### Opción 1: Testing Local Completo

1. **Iniciar Backend Python**:
   ```bash
   cd python_backend
   python main.py
   ```

2. **Iniciar App Flutter**:
   ```bash
   cd flutter_application_1
   flutter run
   ```

3. **Usar la app**:
   - Ingresa valores manualmente
   - Toma/selecciona fotos (el análisis funcionará cuando despliegues el backend)

### Opción 2: Testing con Firebase

1. **Desplegar Functions**:
   ```bash
   cd functions
   # Actualiza YOUR_BUCKET_NAME en index.js
   # Actualiza PYTHON_BACKEND_URL con tu backend
   firebase deploy --only functions
   ```

2. **Desplegar Backend Python** (ver [DEPLOYMENT.md](DEPLOYMENT.md))

3. **Ejecutar App**:
   ```bash
   flutter run
   ```

## 📋 Checklist de Configuración

### Firebase
- [ ] Proyecto creado en [Firebase Console](https://console.firebase.google.com)
- [ ] Firestore habilitado
- [ ] Storage habilitado
- [ ] google-services.json en `android/app/` (Android)
- [ ] GoogleService-Info.plist configurado (iOS)
- [ ] firebase_options.dart generado

### Flutter App
- [ ] Dependencias instaladas (`flutter pub get`)
- [ ] Firebase configurado (`flutterfire configure`)
- [ ] App compila sin errores (`flutter run`)

### Backend Python
- [ ] Entorno virtual creado
- [ ] Dependencias instaladas
- [ ] Servidor arranca correctamente
- [ ] Health check funciona: http://localhost:8000/health

### Firebase Functions (Opcional)
- [ ] Node modules instalados
- [ ] Bucket name actualizado en `index.js`
- [ ] Backend URL configurada
- [ ] Functions desplegadas o emulador corriendo

## 🎮 Uso Básico

### 1. Ingreso Manual
- Abre la app
- Toca "Ingreso Manual"
- Ingresa pH y Cloro
- Guardar
- ✅ Verás los valores y recomendaciones

### 2. Análisis de Foto
- Toca "Analizar Foto"
- Toma una foto o selecciona de galería
- Toca "Analizar Imagen"
- La imagen se sube a Firebase Storage
- Firebase Function llama al backend Python
- ✅ Recibirás resultados automáticos

## ❓ Solución de Problemas Comunes

### Error: "No Firebase App '[DEFAULT]' has been created"
**Solución:**
```bash
cd flutter_application_1
flutterfire configure
```

### Error: "Camera permission denied"
**Solución:** Los permisos ya están configurados en AndroidManifest.xml. Acepta los permisos cuando la app los solicite.

### Error: "Backend Python no responde"
**Solución:**
1. Verifica que el servidor esté corriendo: http://localhost:8000
2. Revisa logs en la terminal donde ejecutaste `python main.py`

### Error: "Firebase Functions timeout"
**Solución:**
1. Verifica que la URL del backend en `functions/index.js` sea correcta
2. Aumenta el timeout en la configuración de la función
3. Revisa logs: `firebase functions:log`

### Error al compilar en Android
**Solución:**
```bash
cd flutter_application_1
flutter clean
flutter pub get
flutter run
```

## 📱 Ejecutar en Diferentes Plataformas

### Android
```bash
flutter run -d android
```

### iOS (Solo Mac)
```bash
flutter run -d ios
```

### Emulador Web (para testing)
```bash
flutter run -d chrome
```

## 🔧 Configuración Adicional

### Cambiar nombre de la app
Edita:
- Android: `android/app/src/main/AndroidManifest.xml` → `android:label`
- iOS: `ios/Runner/Info.plist` → `CFBundleName`

### Cambiar icono de la app
1. Reemplaza los iconos en:
   - Android: `android/app/src/main/res/mipmap-*/ic_launcher.png`
   - iOS: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

O usa el paquete `flutter_launcher_icons`:
```yaml
# pubspec.yaml
dev_dependencies:
  flutter_launcher_icons: ^0.13.1

flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/icon.png"
```

```bash
flutter pub get
flutter pub run flutter_launcher_icons
```

## 📚 Recursos Adicionales

- [Documentación Completa](README.md)
- [Guía de Despliegue](DEPLOYMENT.md)
- [Firebase Docs](https://firebase.google.com/docs)
- [Flutter Docs](https://flutter.dev/docs)
- [FastAPI Docs](https://fastapi.tiangolo.com/)

## 💡 Próximos Pasos

1. ✅ Configurar todo localmente
2. 📸 Probar ingreso manual
3. 🚀 Desplegar backend a Cloud Run
4. 🔥 Desplegar Firebase Functions
5. 📱 Probar análisis de fotos end-to-end
6. 🎨 Personalizar la UI
7. 📊 Agregar más features

## 🆘 Soporte

¿Necesitas ayuda? Revisa:
1. Esta guía completa
2. Los archivos README.md en cada carpeta
3. Los logs de errores
4. Documentación oficial de cada tecnología

---

**¡Éxito con tu app! 🎉🏊‍♂️**
