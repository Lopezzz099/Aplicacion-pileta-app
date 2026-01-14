#!/usr/bin/env python3
"""
Script de prueba para el backend de análisis de pileta.
Prueba el endpoint de análisis con una imagen de ejemplo.
"""

import requests
import sys
from pathlib import Path

# URL del backend (cambia según tu configuración)
BACKEND_URL = "http://localhost:8000"

def test_health():
    """Prueba el endpoint de health check"""
    print("🔍 Probando health check...")
    try:
        response = requests.get(f"{BACKEND_URL}/health")
        response.raise_for_status()
        print("✅ Health check exitoso:", response.json())
        return True
    except Exception as e:
        print(f"❌ Error en health check: {e}")
        return False

def test_analyze_image(image_path):
    """Prueba el endpoint de análisis de imagen"""
    print(f"\n🔍 Analizando imagen: {image_path}")
    
    if not Path(image_path).exists():
        print(f"❌ Archivo no encontrado: {image_path}")
        return False
    
    try:
        with open(image_path, 'rb') as f:
            files = {'file': ('test_image.jpg', f, 'image/jpeg')}
            response = requests.post(
                f"{BACKEND_URL}/analyze-image",
                files=files,
                timeout=30
            )
            response.raise_for_status()
            
        result = response.json()
        print("✅ Análisis completado:")
        print(f"   pH: {result.get('ph', 'N/A')}")
        print(f"   Cloro: {result.get('cloro', 'N/A')} ppm")
        print(f"\n   Recomendaciones:")
        for rec in result.get('recomendaciones', []):
            print(f"   - {rec}")
        
        return True
        
    except requests.exceptions.Timeout:
        print("❌ Timeout: El servidor tardó demasiado en responder")
        return False
    except requests.exceptions.RequestException as e:
        print(f"❌ Error en la petición: {e}")
        return False
    except Exception as e:
        print(f"❌ Error inesperado: {e}")
        return False

def main():
    print("=" * 60)
    print("🧪 TEST DEL BACKEND DE ANÁLISIS DE PILETA")
    print("=" * 60)
    
    # Test 1: Health check
    if not test_health():
        print("\n❌ El servidor no está respondiendo.")
        print(f"   Asegúrate de que el backend esté corriendo en {BACKEND_URL}")
        sys.exit(1)
    
    # Test 2: Análisis de imagen (si se proporciona)
    if len(sys.argv) > 1:
        image_path = sys.argv[1]
        test_analyze_image(image_path)
    else:
        print("\n💡 Para probar el análisis de imagen, ejecuta:")
        print("   python test_backend.py ruta/a/imagen.jpg")
    
    print("\n" + "=" * 60)
    print("✅ Tests completados")
    print("=" * 60)

if __name__ == "__main__":
    main()
