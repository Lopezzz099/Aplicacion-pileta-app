import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/medicion.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Colección de mediciones
  CollectionReference get _medicionesRef => _firestore.collection('mediciones');

  // Guardar medición manual
  Future<String> guardarMedicionManual({
    required double ph,
    required double cloro,
  }) async {
    try {
      DocumentReference doc = await _medicionesRef.add({
        'fecha': FieldValue.serverTimestamp(),
        'ph': ph,
        'cloro': cloro,
        'tipo': 'manual',
        'estado': 'completado',
        'recomendaciones': _generarRecomendaciones(ph, cloro),
      });
      return doc.id;
    } catch (e) {
      throw Exception('Error al guardar medición: $e');
    }
  }

  // Subir imagen y crear medición para procesamiento
  Future<String> procesarImagenPileta(File imageFile) async {
    try {
      // 1. Crear documento en Firestore (estado: procesando)
      DocumentReference docRef = await _medicionesRef.add({
        'fecha': FieldValue.serverTimestamp(),
        'tipo': 'automatica',
        'estado': 'procesando',
      });

      // 2. Subir imagen a Storage
      String fileName =
          '${docRef.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      Reference storageRef = _storage.ref().child('mediciones/$fileName');

      await storageRef.putFile(
        imageFile,
        SettableMetadata(customMetadata: {'medicionId': docRef.id}),
      );

      String imageUrl = await storageRef.getDownloadURL();

      // 3. Actualizar documento con URL de imagen
      await docRef.update({'imageUrl': imageUrl});

      return docRef.id;
    } catch (e) {
      throw Exception('Error al procesar imagen: $e');
    }
  }

  // Obtener stream de mediciones ordenadas por fecha
  Stream<List<Medicion>> obtenerMediciones({int limit = 50}) {
    return _medicionesRef
        .orderBy('fecha', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Medicion.fromFirestore(doc))
              .toList();
        });
  }

  // Obtener una medición específica
  Stream<Medicion?> obtenerMedicion(String id) {
    return _medicionesRef.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Medicion.fromFirestore(doc);
    });
  }

  // Eliminar medición
  Future<void> eliminarMedicion(String id) async {
    try {
      // Obtener la medición para eliminar la imagen si existe
      DocumentSnapshot doc = await _medicionesRef.doc(id).get();
      if (doc.exists) {
        Map<String, dynamic>? data = doc.data() as Map<String, dynamic>?;
        String? imageUrl = data?['imageUrl'];

        // Eliminar imagen de Storage si existe
        if (imageUrl != null) {
          try {
            Reference imageRef = _storage.refFromURL(imageUrl);
            await imageRef.delete();
          } catch (e) {
            print('Error al eliminar imagen: $e');
          }
        }
      }

      // Eliminar documento
      await _medicionesRef.doc(id).delete();
    } catch (e) {
      throw Exception('Error al eliminar medición: $e');
    }
  }

  // Generar recomendaciones básicas
  List<String> _generarRecomendaciones(double ph, double cloro) {
    List<String> recomendaciones = [];

    // Recomendaciones de pH
    if (ph < 7.0) {
      recomendaciones.add(
        '⚠️ pH bajo: Agregar carbonato de sodio o bicarbonato',
      );
    } else if (ph > 7.8) {
      recomendaciones.add(
        '⚠️ pH alto: Agregar ácido muriático o reductor de pH',
      );
    } else {
      recomendaciones.add('✅ pH en rango óptimo (7.0-7.8)');
    }

    // Recomendaciones de cloro
    if (cloro < 1.0) {
      recomendaciones.add('⚠️ Cloro bajo: Agregar cloro granulado o líquido');
    } else if (cloro > 3.0) {
      recomendaciones.add(
        '⚠️ Cloro alto: Reducir dosificación, esperar dilución natural',
      );
    } else {
      recomendaciones.add('✅ Cloro en rango óptimo (1.0-3.0 ppm)');
    }

    return recomendaciones;
  }

  // Obtener estadísticas
  Future<Map<String, dynamic>> obtenerEstadisticas() async {
    try {
      QuerySnapshot snapshot = await _medicionesRef
          .orderBy('fecha', descending: true)
          .limit(30)
          .get();

      List<double> phValues = [];
      List<double> cloroValues = [];

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        if (data['ph'] != null) phValues.add(data['ph'].toDouble());
        if (data['cloro'] != null) cloroValues.add(data['cloro'].toDouble());
      }

      return {
        'totalMediciones': snapshot.docs.length,
        'phPromedio': phValues.isEmpty
            ? 0.0
            : phValues.reduce((a, b) => a + b) / phValues.length,
        'cloroPromedio': cloroValues.isEmpty
            ? 0.0
            : cloroValues.reduce((a, b) => a + b) / cloroValues.length,
        'ultimaMedicion': snapshot.docs.isEmpty
            ? null
            : Medicion.fromFirestore(snapshot.docs.first),
      };
    } catch (e) {
      throw Exception('Error al obtener estadísticas: $e');
    }
  }
}
