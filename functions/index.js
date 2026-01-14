/**
 * Cloud Functions para el análisis de imágenes de pileta
 * 
 * Esta función se activa cuando se sube una imagen a Firebase Storage,
 * la envía al backend de Python para análisis con IA,
 * y guarda los resultados en Firestore.
 */

const {onObjectFinalized} = require("firebase-functions/v2/storage");
const {setGlobalOptions} = require("firebase-functions/v2");
const admin = require("firebase-admin");
const axios = require("axios");
const logger = require("firebase-functions/logger");

// Inicializar Firebase Admin
admin.initializeApp();

// Configuración global
setGlobalOptions({
  maxInstances: 10,
  region: "us-central1", // Ajusta según tu región
});

// URL del backend de Python - IMPORTANTE: Cambia esta URL a tu backend desplegado
const PYTHON_BACKEND_URL = process.env.PYTHON_BACKEND_URL || "http://localhost:8000";

/**
 * Función que se ejecuta cuando se sube una imagen a Storage
 */
exports.analizarImagenPileta = onObjectFinalized({
  bucket: "YOUR_BUCKET_NAME", // Reemplaza con tu bucket de Storage
}, async (event) => {
  const filePath = event.data.name;
  const contentType = event.data.contentType;

  // Verificar que sea una imagen en la carpeta de mediciones
  if (!filePath.startsWith("mediciones/") || !contentType.startsWith("image/")) {
    logger.info("Archivo ignorado (no es imagen de mediciones)", {filePath});
    return null;
  }

  logger.info("Nueva imagen detectada para análisis", {filePath});

  try {
    // Obtener el ID de la medición desde los metadatos
    const metadata = event.data.metadata || {};
    const medicionId = metadata.medicionId;

    if (!medicionId) {
      logger.error("No se encontró medicionId en los metadatos");
      return null;
    }

    // Obtener la URL pública de la imagen
    const bucket = admin.storage().bucket(event.data.bucket);
    const file = bucket.file(filePath);
    const [url] = await file.getSignedUrl({
      action: "read",
      expires: Date.now() + 15 * 60 * 1000, // 15 minutos
    });

    logger.info("Descargando imagen para análisis", {url});

    // Descargar la imagen
    const imageResponse = await axios.get(url, {
      responseType: "arraybuffer",
      timeout: 30000, // 30 segundos
    });

    logger.info("Enviando imagen al backend de Python");

    // Enviar al backend de Python para análisis
    // Nota: En Node.js, usamos el buffer directamente con axios
    const FormData = require("form-data");
    const formData = new FormData();
    formData.append("file", Buffer.from(imageResponse.data), {
      filename: "image.jpg",
      contentType: contentType,
    });

    const analysisResponse = await axios.post(
        `${PYTHON_BACKEND_URL}/analyze-image`,
        formData,
        {
          headers: formData.getHeaders(),
          timeout: 60000, // 60 segundos
        },
    );

    const resultado = analysisResponse.data;
    logger.info("Análisis completado", resultado);

    // Actualizar el documento en Firestore
    await admin.firestore().collection("mediciones").doc(medicionId).update({
      ph: resultado.ph,
      cloro: resultado.cloro,
      recomendaciones: resultado.recomendaciones || [],
      estado: "completado",
      procesadoEn: admin.firestore.FieldValue.serverTimestamp(),
      metodoAnalisis: resultado.metodo || "ia",
    });

    logger.info("Documento actualizado en Firestore", {medicionId});

    return {
      success: true,
      medicionId,
      resultado,
    };
  } catch (error) {
    logger.error("Error al procesar imagen", error);

    // Intentar marcar la medición como error
    try {
      const metadata = event.data.metadata || {};
      const medicionId = metadata.medicionId;
      if (medicionId) {
        await admin.firestore().collection("mediciones").doc(medicionId).update({
          estado: "error",
          error: error.message,
          errorEn: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
    } catch (updateError) {
      logger.error("Error al actualizar estado de error", updateError);
    }

    throw error;
  }
});

/**
 * Función HTTP para probar el análisis manualmente
 */
exports.testAnalisis = require("firebase-functions/v2/https").onRequest(
    async (req, res) => {
      try {
        const response = await axios.get(`${PYTHON_BACKEND_URL}/health`);
        res.json({
          message: "Backend de Python conectado",
          backend: response.data,
          backendUrl: PYTHON_BACKEND_URL,
        });
      } catch (error) {
        res.status(500).json({
          error: "No se pudo conectar al backend de Python",
          message: error.message,
          backendUrl: PYTHON_BACKEND_URL,
        });
      }
    },
);

