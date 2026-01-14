# Guía de Despliegue - Aplicación Control de Pileta

Esta guía te ayudará a desplegar la aplicación completa en producción.

## 📦 Componentes a Desplegar

1. **App Flutter**: Google Play Store / Apple App Store
2. **Backend Python**: Cloud Run, AWS Lambda, Heroku, etc.
3. **Firebase Functions**: Firebase Hosting
4. **Firebase**: Firestore + Storage (ya en la nube)

---

## 1️⃣ Desplegar Backend Python en Google Cloud Run

### Prerequisitos
- Cuenta de Google Cloud Platform
- gcloud CLI instalado

### Pasos

#### a) Crear Dockerfile

Crea `python_backend/Dockerfile`:
```dockerfile
FROM python:3.11-slim

WORKDIR /app

# Instalar dependencias del sistema para OpenCV
RUN apt-get update && apt-get install -y \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libgomp1 \
    libgl1-mesa-glx \
    && rm -rf /var/lib/apt/lists/*

# Copiar requirements e instalar
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copiar código
COPY . .

# Exponer puerto
EXPOSE 8080

# Comando de inicio
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8080"]
```

#### b) Crear .dockerignore

Crea `python_backend/.dockerignore`:
```
__pycache__/
*.pyc
*.pyo
*.pyd
.Python
venv/
.env
.git/
.gitignore
README.md
```

#### c) Desplegar a Cloud Run

```bash
cd python_backend

# Autenticar
gcloud auth login

# Configurar proyecto
gcloud config set project TU_PROJECT_ID

# Desplegar
gcloud run deploy pool-analysis-backend \
  --source . \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated \
  --memory 2Gi \
  --cpu 2 \
  --timeout 60 \
  --max-instances 10
```

#### d) Obtener URL del servicio

```bash
gcloud run services describe pool-analysis-backend \
  --region us-central1 \
  --format="value(status.url)"
```

Guarda esta URL, la necesitarás para Firebase Functions.

---

## 2️⃣ Configurar y Desplegar Firebase Functions

### a) Actualizar configuración

Edita `functions/index.js`:

```javascript
// Reemplaza YOUR_BUCKET_NAME con tu bucket real
bucket: "tu-proyecto-id.appspot.com"

// Configura la URL del backend
const PYTHON_BACKEND_URL = "https://pool-analysis-backend-xxxxx.run.app";
```

### b) Configurar variable de entorno (opcional)

```bash
firebase functions:config:set \
  python.backend_url="https://pool-analysis-backend-xxxxx.run.app"
```

Luego actualiza `index.js`:
```javascript
const PYTHON_BACKEND_URL = 
  functions.config().python?.backend_url || 
  "http://localhost:8000";
```

### c) Instalar dependencias

```bash
cd functions
npm install
```

### d) Desplegar

```bash
firebase deploy --only functions
```

### e) Verificar

```bash
# Listar funciones desplegadas
firebase functions:list

# Ver logs
firebase functions:log --only analizarImagenPileta
```

---

## 3️⃣ Configurar Firestore y Storage

### Reglas de Firestore

Actualiza `firestore.rules`:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Reglas para mediciones
    match /mediciones/{medicionId} {
      // Permitir lectura/escritura a todos (en producción, usa auth)
      allow read, write: if true;
      
      // Para producción con autenticación:
      // allow read, write: if request.auth != null;
    }
  }
}
```

### Reglas de Storage

Actualiza `storage.rules`:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Reglas para imágenes de mediciones
    match /mediciones/{fileName} {
      // Permitir lectura/escritura a todos (en producción, usa auth)
      allow read, write: if true;
      
      // Limitar tamaño de imagen a 10MB
      allow write: if request.resource.size < 10 * 1024 * 1024;
      
      // Solo imágenes
      allow write: if request.resource.contentType.matches('image/.*');
      
      // Para producción con autenticación:
      // allow read, write: if request.auth != null;
    }
  }
}
```

### Desplegar reglas

```bash
firebase deploy --only firestore:rules
firebase deploy --only storage:rules
```

---

## 4️⃣ Compilar y Publicar App Flutter

### Android (Google Play Store)

#### a) Configurar signing

Crea `flutter_application_1/android/key.properties`:
```properties
storePassword=tu_password
keyPassword=tu_password
keyAlias=upload
storeFile=/ruta/a/tu/keystore.jks
```

Genera keystore:
```bash
keytool -genkey -v -keystore upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload
```

#### b) Actualizar build.gradle

Ya está configurado en tu proyecto.

#### c) Compilar APK/Bundle

```bash
cd flutter_application_1

# Para testing (APK)
flutter build apk --release

# Para Play Store (Bundle)
flutter build appbundle --release
```

El archivo estará en:
- APK: `build/app/outputs/flutter-apk/app-release.apk`
- Bundle: `build/app/outputs/bundle/release/app-release.aab`

#### d) Subir a Play Console

1. Ve a [Google Play Console](https://play.google.com/console)
2. Crea una nueva aplicación
3. Sube el `.aab` en "Versiones" → "Producción"
4. Completa la ficha de la tienda
5. Envía para revisión

### iOS (Apple App Store)

#### a) Abrir en Xcode

```bash
cd flutter_application_1
open ios/Runner.xcworkspace
```

#### b) Configurar signing

En Xcode:
1. Selecciona el proyecto Runner
2. En "Signing & Capabilities"
3. Selecciona tu Team
4. Configura el Bundle Identifier único

#### c) Compilar

```bash
flutter build ios --release
```

#### d) Archivar y subir

En Xcode:
1. Product → Archive
2. Distribute App
3. App Store Connect
4. Upload

#### e) Publicar en App Store Connect

1. Ve a [App Store Connect](https://appstoreconnect.apple.com)
2. Crea una nueva app
3. Completa la información
4. Selecciona el build subido
5. Envía para revisión

---

## 5️⃣ Monitoreo y Mantenimiento

### Logs de Firebase Functions

```bash
# Ver logs en tiempo real
firebase functions:log --only analizarImagenPileta

# Ver logs en consola
# https://console.firebase.google.com → Functions → Logs
```

### Logs de Cloud Run

```bash
# Ver logs
gcloud run services logs read pool-analysis-backend \
  --region us-central1 \
  --limit 50
```

### Métricas

- **Firebase Console**: https://console.firebase.google.com
  - Firestore: Uso, lecturas, escrituras
  - Storage: Almacenamiento, descargas
  - Functions: Invocaciones, errores, duración

- **Google Cloud Console**: https://console.cloud.google.com
  - Cloud Run: Requests, latencia, errores
  - Costos por servicio

### Alertas

Configura alertas en Google Cloud:
```bash
# Alerta si Cloud Run tiene >5% de errores
gcloud alpha monitoring policies create \
  --notification-channels=TU_CHANNEL_ID \
  --display-name="Pool Backend Errors" \
  --condition-display-name="Error rate > 5%" \
  --condition-threshold-value=5 \
  --condition-threshold-duration=300s
```

---

## 💰 Costos Estimados (uso moderado)

- **Firebase Firestore**: ~$1-5/mes (50k lecturas/día)
- **Firebase Storage**: ~$2-5/mes (10GB almacenamiento)
- **Firebase Functions**: ~$5-15/mes (10k invocaciones/día)
- **Cloud Run**: ~$10-30/mes (según uso)
- **Total estimado**: $18-55/mes

Plan gratuito cubre:
- Firestore: 50k lecturas/día
- Storage: 5GB
- Functions: 2M invocaciones/mes
- Cloud Run: 2M requests/mes

---

## 🔒 Seguridad para Producción

### 1. Autenticación

Implementa Firebase Auth:

```dart
// En Flutter
import 'package:firebase_auth/firebase_auth.dart';

final user = await FirebaseAuth.instance.signInAnonymously();
```

### 2. Actualizar reglas

```javascript
// firestore.rules
allow read, write: if request.auth != null;

// storage.rules
allow read, write: if request.auth != null;
```

### 3. Validación en Functions

```javascript
// functions/index.js
const {onCall} = require("firebase-functions/v2/https");

exports.analizarImagen = onCall(async (request) => {
  // Verificar autenticación
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Usuario no autenticado');
  }
  // ... resto del código
});
```

### 4. Rate Limiting

Implementa rate limiting en Cloud Run:

```python
# main.py
from slowapi import Limiter
from slowapi.util import get_remote_address

limiter = Limiter(key_func=get_remote_address)

@app.post("/analyze-image")
@limiter.limit("10/minute")  # Max 10 requests por minuto
async def analyze_image(...):
    ...
```

---

## 📞 Soporte

Para problemas de despliegue:
1. Revisa los logs
2. Verifica las configuraciones
3. Consulta la documentación oficial:
   - [Firebase Docs](https://firebase.google.com/docs)
   - [Flutter Docs](https://flutter.dev/docs)
   - [Cloud Run Docs](https://cloud.google.com/run/docs)

---

**¡Tu aplicación está lista para producción! 🚀**
