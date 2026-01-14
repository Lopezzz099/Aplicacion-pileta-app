# Aplicación de Control de Pileta 🏊‍♂️

Aplicación móvil multiplataforma (Android/iOS) para medir y controlar la calidad del agua de piletas usando análisis de imágenes con IA.

## 🌟 Características

- **Análisis con IA**: Toma una foto de la tira reactiva y obtén valores automáticos de pH y cloro
- **Ingreso Manual**: Registra valores manualmente si prefieres
- **Recomendaciones Inteligentes**: Recibe sugerencias automáticas sobre qué productos agregar
- **Historial Completo**: Visualiza la evolución de tu pileta a lo largo del tiempo
- **Procesamiento en la Nube**: Todo el análisis se realiza en servidores, sin consumir recursos del dispositivo

## 🏗️ Arquitectura

```
┌─────────────────┐
│  App Flutter    │ (Android/iOS)
│  - UI/UX        │
│  - Captura foto │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Firebase        │
│ - Storage       │ (Almacenamiento de imágenes)
│ - Firestore     │ (Base de datos)
│ - Functions     │ (Procesamiento)
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Backend Python  │
│ - FastAPI       │
│ - OpenCV        │ (Análisis de colores)
│ - TensorFlow    │ (IA)
└─────────────────┘
```

## 📋 Requisitos

### Para Flutter (App móvil)
- Flutter SDK 3.10.7 o superior
- Dart SDK
- Android Studio / Xcode (según plataforma)
- Cuenta de Firebase

### Para Backend Python
- Python 3.9 o superior
- pip
- Virtualenv (recomendado)

### Para Firebase Functions
- Node.js 24 o superior
- npm
- Firebase CLI

## 🚀 Instalación

### 1. Configurar Firebase

```bash
# Instalar Firebase CLI
npm install -g firebase-tools

# Iniciar sesión
firebase login

# En la carpeta raíz del proyecto
firebase init
```

Selecciona:
- Firestore
- Storage
- Functions

### 2. Configurar Flutter App

```bash
cd flutter_application_1

# Instalar dependencias
flutter pub get

# Configurar Firebase (si no está configurado)
# Sigue las instrucciones en FIREBASE_SETUP.md

# Ejecutar en emulador/dispositivo
flutter run
```

### 3. Configurar Backend Python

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

El backend estará disponible en `http://localhost:8000`

### 4. Desplegar Firebase Functions

```bash
cd functions

# Instalar dependencias
npm install

# Configurar la URL del backend Python
# Edita functions/index.js y actualiza:
# - YOUR_BUCKET_NAME con tu bucket de Storage
# - PYTHON_BACKEND_URL con la URL de tu backend desplegado

# Desplegar
firebase deploy --only functions
```

## 📱 Uso de la Aplicación

### Análisis con Foto

1. Abre la app y toca **"Analizar Foto"**
2. Toma una foto de la tira reactiva o selecciona una de la galería
3. Asegúrate de que la iluminación sea buena
4. Toca **"Analizar Imagen"**
5. Espera el procesamiento (15-30 segundos)
6. Visualiza los resultados y recomendaciones

### Ingreso Manual

1. Toca **"Ingreso Manual"**
2. Ingresa los valores de pH y cloro
3. Toca **"Guardar Medición"**
4. Los resultados se guardan con recomendaciones

### Ver Historial

- En la pantalla principal verás todas tus mediciones
- Toca cualquier medición para ver detalles completos
- Desliza para eliminar mediciones antiguas

## 🎨 Calibración del Análisis de Colores

Los rangos de colores en `python_backend/main.py` son aproximados. Para mejorar la precisión:

1. Toma fotos de tiras reactivas con valores conocidos
2. Usa herramientas como OpenCV para analizar los valores HSV
3. Ajusta los rangos en `PH_COLOR_RANGES` y `CLORO_COLOR_RANGES`

Ejemplo de análisis de colores:
```python
import cv2
import numpy as np

# Cargar imagen
img = cv2.imread('tira_reactiva.jpg')
hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)

# Obtener color promedio de una región
region = hsv[100:200, 100:200]  # Ajusta según tu tira
avg_color = np.mean(region, axis=(0,1))
print(f"HSV promedio: {avg_color}")
```

## 🔧 Configuración Avanzada

### Variables de Entorno (Firebase Functions)

Configura la URL del backend:
```bash
firebase functions:config:set python.backend_url="https://tu-backend.com"
```

Luego actualiza `index.js`:
```javascript
const PYTHON_BACKEND_URL = functions.config().python.backend_url;
```

### Desplegar Backend Python

Opciones recomendadas:
- **Google Cloud Run**: Fácil integración con Firebase
- **AWS Lambda**: Con API Gateway
- **Heroku**: Despliegue simple
- **Railway**: Alternativa moderna

### Reglas de Seguridad

Actualiza [firestore.rules](firestore.rules) y [storage.rules](storage.rules) para producción.

## 📊 Valores Óptimos

- **pH**: 7.0 - 7.8
- **Cloro**: 1.0 - 3.0 ppm

## 🐛 Solución de Problemas

### La app no se conecta a Firebase
- Verifica que `google-services.json` (Android) esté en `android/app/`
- Verifica que `GoogleService-Info.plist` (iOS) esté configurado
- Revisa `firebase_options.dart`

### El análisis de imagen no funciona
- Verifica que el backend Python esté corriendo
- Revisa los logs de Firebase Functions: `firebase functions:log`
- Asegúrate de que la URL del backend esté correcta

### Los valores son incorrectos
- Calibra los rangos de colores según tus tiras reactivas
- Mejora la iluminación al tomar fotos
- Mantén la tira en posición horizontal

## 📝 Próximas Mejoras

- [ ] Entrenar modelo de ML con TensorFlow para mejor precisión
- [ ] Agregar gráficos de evolución temporal
- [ ] Notificaciones cuando los valores estén fuera de rango
- [ ] Soporte para más parámetros (alcalinidad, dureza, etc.)
- [ ] Modo offline con sincronización posterior
- [ ] Múltiples piletas por usuario

## 📄 Licencia

Este proyecto es de código abierto. Úsalo y modifícalo libremente.

## 🤝 Contribuciones

Las contribuciones son bienvenidas! Por favor:
1. Haz fork del proyecto
2. Crea una rama para tu feature
3. Commit tus cambios
4. Push a la rama
5. Abre un Pull Request

## 📧 Contacto

Para preguntas o sugerencias, abre un issue en el repositorio.

---

**¡Disfruta de tu pileta con agua perfecta! 🏊‍♂️💧**
