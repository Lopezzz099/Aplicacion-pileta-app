# 🛠️ Comandos Útiles - Control de Pileta

Comandos frecuentes para desarrollo, testing y despliegue.

---

## 📱 Flutter App

### Setup Inicial
```bash
cd flutter_application_1

# Instalar dependencias
flutter pub get

# Verificar configuración
flutter doctor

# Limpiar caché
flutter clean
flutter pub get
```

### Desarrollo
```bash
# Ejecutar en dispositivo/emulador
flutter run

# Ejecutar con hot reload
flutter run --hot

# Ver dispositivos disponibles
flutter devices

# Ejecutar en dispositivo específico
flutter run -d <device-id>
flutter run -d chrome  # Web
flutter run -d android # Android
flutter run -d ios     # iOS (solo Mac)
```

### Debugging
```bash
# Ver logs
flutter logs

# Analizar rendimiento
flutter run --profile

# Modo release (optimizado)
flutter run --release
```

### Build
```bash
# Android APK (para testing)
flutter build apk --release

# Android App Bundle (para Play Store)
flutter build appbundle --release

# iOS (solo Mac)
flutter build ios --release

# Web
flutter build web --release
```

### Testing
```bash
# Ejecutar tests
flutter test

# Test con cobertura
flutter test --coverage

# Analizar código
flutter analyze

# Formatear código
dart format lib/
```

---

## 🐍 Backend Python

### Setup
```bash
cd python_backend

# Crear entorno virtual
python -m venv venv

# Activar (Windows)
venv\Scripts\activate

# Activar (Linux/Mac)
source venv/bin/activate

# Instalar dependencias
pip install -r requirements.txt

# Actualizar dependencias
pip install --upgrade -r requirements.txt
```

### Desarrollo
```bash
# Ejecutar servidor
python main.py

# Con auto-reload
uvicorn main:app --reload

# En puerto específico
uvicorn main:app --host 0.0.0.0 --port 8000

# Ver documentación API
# Navegar a: http://localhost:8000/docs
```

### Testing
```bash
# Test manual
python test_backend.py

# Con imagen
python test_backend.py ruta/a/imagen.jpg

# Curl test
curl http://localhost:8000/health
```

### Docker
```bash
# Construir imagen
docker build -t pool-analysis-backend .

# Ejecutar contenedor
docker run -p 8080:8080 pool-analysis-backend

# Ejecutar con logs
docker run -p 8080:8080 pool-analysis-backend --log-level debug
```

---

## 🔥 Firebase

### Setup
```bash
# Instalar CLI
npm install -g firebase-tools

# Login
firebase login

# Inicializar proyecto
firebase init

# Seleccionar proyecto
firebase use <project-id>
```

### Functions
```bash
cd functions

# Instalar dependencias
npm install

# Ejecutar localmente
firebase emulators:start --only functions

# Ver logs
firebase functions:log

# Desplegar
firebase deploy --only functions

# Desplegar función específica
firebase deploy --only functions:analizarImagenPileta
```

### Firestore
```bash
# Desplegar reglas
firebase deploy --only firestore:rules

# Backup (requiere gcloud)
gcloud firestore export gs://bucket-name/backup

# Importar
gcloud firestore import gs://bucket-name/backup
```

### Storage
```bash
# Desplegar reglas
firebase deploy --only storage:rules

# Ver archivos
gsutil ls gs://your-bucket/

# Descargar archivo
gsutil cp gs://your-bucket/file.jpg ./
```

### Hosting (opcional)
```bash
# Desplegar
firebase deploy --only hosting

# Preview antes de desplegar
firebase hosting:channel:deploy preview
```

### Completo
```bash
# Desplegar todo
firebase deploy

# Desplegar solo backend
firebase deploy --only functions,firestore:rules,storage:rules
```

---

## ☁️ Google Cloud (Backend Python)

### Cloud Run
```bash
# Autenticar
gcloud auth login

# Configurar proyecto
gcloud config set project YOUR_PROJECT_ID

# Desplegar desde código
cd python_backend
gcloud run deploy pool-analysis-backend \
  --source . \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated

# Ver servicios
gcloud run services list

# Ver logs
gcloud run services logs read pool-analysis-backend --limit 50

# Actualizar variables de entorno
gcloud run services update pool-analysis-backend \
  --set-env-vars KEY=value

# Ver URL del servicio
gcloud run services describe pool-analysis-backend \
  --format="value(status.url)"
```

---

## 🔍 Debugging y Monitoreo

### Firebase Console
```bash
# Abrir consola
firebase open

# Ver logs en tiempo real
firebase functions:log --only analizarImagenPileta

# Shell interactivo
firebase functions:shell
```

### Logs de Cloud Run
```bash
# Logs en tiempo real
gcloud run services logs tail pool-analysis-backend

# Últimos 100 logs
gcloud run services logs read pool-analysis-backend --limit 100

# Filtrar por nivel
gcloud run services logs read pool-analysis-backend \
  --log-filter="severity=ERROR"
```

### Flutter DevTools
```bash
# Abrir DevTools
flutter pub global activate devtools
flutter pub global run devtools

# Mientras la app corre
flutter run --observatory-port=9200
# Luego abrir: http://localhost:9100
```

---

## 📊 Análisis y Optimización

### Flutter
```bash
# Analizar tamaño de build
flutter build apk --analyze-size

# Profiling
flutter run --profile --trace-startup

# Check dependencies
flutter pub outdated

# Actualizar dependencias
flutter pub upgrade
```

### Python
```bash
# Ver dependencias instaladas
pip list

# Ver dependencias desactualizadas
pip list --outdated

# Generar requirements
pip freeze > requirements.txt

# Análisis de código
pylint main.py

# Formatear código
black main.py
```

---

## 🧹 Limpieza

### Flutter
```bash
cd flutter_application_1

# Limpiar build
flutter clean

# Limpiar pub cache
flutter pub cache clean

# Reparar pub cache
flutter pub cache repair
```

### Python
```bash
cd python_backend

# Eliminar archivos compilados
find . -type d -name __pycache__ -exec rm -rf {} +
find . -name "*.pyc" -delete

# Recrear venv
rm -rf venv/
python -m venv venv
```

### Node/Firebase
```bash
cd functions

# Limpiar node_modules
rm -rf node_modules/
npm install

# Limpiar cache
npm cache clean --force
```

---

## 🚀 Despliegue Rápido

### Todo el Stack
```bash
# 1. Backend Python a Cloud Run
cd python_backend
gcloud run deploy pool-analysis-backend --source .

# 2. Firebase Functions
cd ../functions
firebase deploy --only functions

# 3. Build Flutter
cd ../flutter_application_1
flutter build apk --release

# URLs importantes
# Cloud Run: Ver salida del deploy
# Functions: https://console.firebase.google.com/project/_/functions
# APK: build/app/outputs/flutter-apk/app-release.apk
```

---

## 📝 Variables de Entorno

### Firebase Functions
```bash
# Configurar
firebase functions:config:set python.backend_url="https://..."

# Ver configuración
firebase functions:config:get

# Usar en código
functions.config().python.backend_url
```

### Cloud Run
```bash
# Configurar
gcloud run services update pool-analysis-backend \
  --set-env-vars "KEY1=value1,KEY2=value2"

# Ver configuración
gcloud run services describe pool-analysis-backend
```

---

## 🆘 Solución Rápida de Problemas

### Flutter no compila
```bash
flutter clean
flutter pub get
flutter doctor
flutter run
```

### Backend Python no inicia
```bash
# Verificar Python
python --version

# Verificar dependencies
pip install -r requirements.txt

# Ver errores
python main.py
```

### Firebase Functions falla
```bash
# Ver logs
firebase functions:log

# Test local
firebase emulators:start --only functions

# Reinstalar
cd functions
rm -rf node_modules
npm install
```

---

## 📚 Recursos Útiles

### Documentación
- Flutter: https://flutter.dev/docs
- Firebase: https://firebase.google.com/docs
- FastAPI: https://fastapi.tiangolo.com
- Cloud Run: https://cloud.google.com/run/docs

### Consolas
- Firebase Console: https://console.firebase.google.com
- Google Cloud Console: https://console.cloud.google.com
- Play Console: https://play.google.com/console
- App Store Connect: https://appstoreconnect.apple.com

---

**💡 Tip:** Guarda este archivo como referencia rápida durante el desarrollo.
