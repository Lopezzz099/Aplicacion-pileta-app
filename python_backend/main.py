from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
import cv2
import numpy as np
from PIL import Image
import io
from typing import Dict, List

app = FastAPI(title="Pool Water Analysis API")

# Configurar CORS para permitir peticiones desde Flutter y Firebase
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # En producción, especifica los orígenes permitidos
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Rangos de colores para detección (en HSV)
# Estos son valores aproximados que deberás calibrar con tus tiras
PH_COLOR_RANGES = {
    6.2: {"lower": np.array([0, 100, 100]), "upper": np.array([10, 255, 255])},    # Amarillo/Naranja
    6.8: {"lower": np.array([15, 100, 100]), "upper": np.array([25, 255, 255])},   # Amarillo claro
    7.2: {"lower": np.array([30, 50, 150]), "upper": np.array([50, 150, 255])},    # Verde amarillento
    7.5: {"lower": np.array([50, 100, 100]), "upper": np.array([70, 255, 255])},   # Verde
    7.8: {"lower": np.array([80, 100, 100]), "upper": np.array([100, 255, 255])},  # Verde azulado
    8.4: {"lower": np.array([100, 100, 100]), "upper": np.array([120, 255, 255])}, # Azul
}

CLORO_COLOR_RANGES = {
    0.0: {"lower": np.array([0, 0, 200]), "upper": np.array([180, 30, 255])},      # Blanco
    0.5: {"lower": np.array([20, 50, 150]), "upper": np.array([40, 150, 255])},    # Amarillo muy claro
    1.0: {"lower": np.array([30, 100, 150]), "upper": np.array([50, 200, 255])},   # Amarillo
    2.0: {"lower": np.array([15, 150, 100]), "upper": np.array([35, 255, 200])},   # Amarillo/Naranja
    3.0: {"lower": np.array([0, 150, 150]), "upper": np.array([15, 255, 255])},    # Naranja
    5.0: {"lower": np.array([0, 200, 100]), "upper": np.array([10, 255, 200])},    # Rojo/Naranja
}

@app.get("/")
async def root():
    return {
        "message": "Pool Water Analysis API",
        "version": "1.0",
        "endpoints": ["/health", "/analyze-image"]
    }

@app.get("/health")
async def health_check():
    return {"status": "healthy", "service": "pool-analysis"}

@app.post("/analyze-image")
async def analyze_image(file: UploadFile = File(...)) -> Dict:
    """
    Analiza una imagen de tira reactiva o agua de pileta.
    Retorna valores estimados de pH y cloro.
    """
    try:
        # Leer la imagen
        contents = await file.read()
        nparr = np.frombuffer(contents, np.uint8)
        img = cv2.imdecode(nparr, cv2.IMREAD_COLOR)
        
        if img is None:
            raise HTTPException(status_code=400, detail="No se pudo leer la imagen")
        
        # Analizar la imagen
        ph_value = detect_ph_value(img)
        cloro_value = detect_cloro_value(img)
        
        # Generar recomendaciones
        recomendaciones = generate_recommendations(ph_value, cloro_value)
        
        return {
            "success": True,
            "ph": round(ph_value, 1),
            "cloro": round(cloro_value, 1),
            "recomendaciones": recomendaciones,
            "metodo": "analisis_visual_ia"
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error al procesar imagen: {str(e)}")

def detect_ph_value(img: np.ndarray) -> float:
    """
    Detecta el valor de pH basándose en el color de la imagen.
    Usa visión por computadora para identificar el color dominante.
    """
    # Convertir a HSV para mejor detección de colores
    hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
    
    # Reducir ruido
    hsv = cv2.GaussianBlur(hsv, (5, 5), 0)
    
    # Buscar coincidencias con los rangos de color de pH
    best_match = None
    max_pixels = 0
    
    for ph, color_range in PH_COLOR_RANGES.items():
        mask = cv2.inRange(hsv, color_range["lower"], color_range["upper"])
        pixel_count = cv2.countNonZero(mask)
        
        if pixel_count > max_pixels:
            max_pixels = pixel_count
            best_match = ph
    
    # Si no se encuentra coincidencia, estimar por el color promedio
    if best_match is None or max_pixels < 100:
        best_match = estimate_ph_from_average_color(hsv)
    
    return best_match

def detect_cloro_value(img: np.ndarray) -> float:
    """
    Detecta el valor de cloro basándose en el color de la imagen.
    """
    # Convertir a HSV
    hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
    
    # Reducir ruido
    hsv = cv2.GaussianBlur(hsv, (5, 5), 0)
    
    # Buscar coincidencias con los rangos de color de cloro
    best_match = None
    max_pixels = 0
    
    for cloro, color_range in CLORO_COLOR_RANGES.items():
        mask = cv2.inRange(hsv, color_range["lower"], color_range["upper"])
        pixel_count = cv2.countNonZero(mask)
        
        if pixel_count > max_pixels:
            max_pixels = pixel_count
            best_match = cloro
    
    # Si no se encuentra coincidencia, estimar por el color promedio
    if best_match is None or max_pixels < 100:
        best_match = estimate_cloro_from_average_color(hsv)
    
    return best_match

def estimate_ph_from_average_color(hsv: np.ndarray) -> float:
    """
    Estima el pH basándose en el color promedio de la imagen.
    """
    # Calcular el color promedio
    avg_hue = np.mean(hsv[:, :, 0])
    
    # Mapear Hue a pH (aproximación)
    # Rojo/Naranja (0-30) = pH bajo (6.0-6.8)
    # Verde/Amarillo (30-60) = pH neutro (7.0-7.5)
    # Azul/Verde (60-120) = pH alto (7.6-8.5)
    
    if avg_hue < 20:
        return 6.5
    elif avg_hue < 40:
        return 7.0
    elif avg_hue < 70:
        return 7.4
    elif avg_hue < 100:
        return 7.8
    else:
        return 8.2

def estimate_cloro_from_average_color(hsv: np.ndarray) -> float:
    """
    Estima el cloro basándose en el color promedio y la saturación.
    """
    # Calcular color y saturación promedio
    avg_hue = np.mean(hsv[:, :, 0])
    avg_sat = np.mean(hsv[:, :, 1])
    
    # Blanco/muy claro = poco cloro
    if avg_sat < 50:
        return 0.5
    # Amarillo claro = cloro bajo
    elif avg_hue < 40 and avg_sat < 150:
        return 1.0
    # Amarillo/Naranja = cloro medio
    elif avg_hue < 40:
        return 2.0
    # Naranja/Rojo = cloro alto
    elif avg_hue < 20:
        return 3.5
    else:
        return 1.5

def generate_recommendations(ph: float, cloro: float) -> List[str]:
    """
    Genera recomendaciones basadas en los valores de pH y cloro.
    """
    recomendaciones = []
    
    # Recomendaciones de pH
    if ph < 6.8:
        recomendaciones.append("⚠️ pH MUY BAJO: Agregar carbonato de sodio o bicarbonato. Riesgo de corrosión.")
    elif ph < 7.0:
        recomendaciones.append("⚠️ pH bajo: Agregar carbonato de sodio para elevar el pH")
    elif ph > 8.0:
        recomendaciones.append("⚠️ pH MUY ALTO: Agregar ácido muriático con precaución. Riesgo de irritación.")
    elif ph > 7.8:
        recomendaciones.append("⚠️ pH alto: Agregar ácido muriático o reductor de pH")
    else:
        recomendaciones.append("✅ pH en rango óptimo (7.0-7.8)")
    
    # Recomendaciones de cloro
    if cloro < 0.5:
        recomendaciones.append("⚠️ CLORO MUY BAJO: Agregar cloro urgentemente. Riesgo de contaminación.")
    elif cloro < 1.0:
        recomendaciones.append("⚠️ Cloro bajo: Agregar cloro granulado o líquido")
    elif cloro > 4.0:
        recomendaciones.append("⚠️ CLORO MUY ALTO: No usar la pileta. Esperar dilución natural.")
    elif cloro > 3.0:
        recomendaciones.append("⚠️ Cloro alto: Reducir dosificación, esperar dilución natural")
    else:
        recomendaciones.append("✅ Cloro en rango óptimo (1.0-3.0 ppm)")
    
    # Recomendaciones adicionales
    if ph < 7.0 and cloro < 1.0:
        recomendaciones.append("📌 Primero corregir el pH, luego agregar cloro para mayor efectividad")
    
    if ph > 7.8 and cloro > 3.0:
        recomendaciones.append("📌 Agua muy básica con alto cloro: ajustar pH antes de usar la pileta")
    
    return recomendaciones

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)

