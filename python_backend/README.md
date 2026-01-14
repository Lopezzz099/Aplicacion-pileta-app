# Backend Python - Pool Water Analysis

API backend para análisis de imágenes de pileta usando IA y visión por computadora con FastAPI.

## 🚀 Inicio Rápido

### Desarrollo Local

```bash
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
cd python_backend
python -m venv .venv
```

### 3. Activar el Entorno Virtual

**En Windows (PowerShell):**
```powershell
.venv\Scripts\Activate.ps1
```

**En Windows (CMD):**
```cmd
.venv\Scripts\activate.bat
```

### 4. Instalar Dependencias

```bash
pip install -r requirements.txt
```

## Ejecutar el Servidor

```bash
python main.py
```

O con uvicorn directamente:
```bash
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

El servidor estará disponible en: http://localhost:8000

## Documentación de la API

Una vez el servidor esté corriendo, puedes ver la documentación automática en:
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

## Paquetes Incluidos

- **fastapi**: Framework web moderno y rápido
- **uvicorn**: Servidor ASGI para ejecutar FastAPI
- **opencv-python**: Procesamiento de imágenes y visión por computadora
- **numpy**: Computación numérica
- **requests**: Cliente HTTP para hacer peticiones

## Estructura del Proyecto

```
python_backend/
├── .venv/              # Entorno virtual (no se sube a git)
├── main.py             # Archivo principal de la aplicación
├── requirements.txt    # Dependencias del proyecto
├── .gitignore         # Archivos a ignorar por git
└── README.md          # Este archivo
```
