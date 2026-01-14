import 'package:cloud_firestore/cloud_firestore.dart';

class Medicion {
  final String id;
  final DateTime fecha;
  final double? ph;
  final double? cloro;
  final String? imageUrl;
  final String tipo; // 'manual' o 'automatica'
  final List<String>? recomendaciones;
  final String? estado; // 'procesando', 'completado', 'error'

  Medicion({
    required this.id,
    required this.fecha,
    this.ph,
    this.cloro,
    this.imageUrl,
    required this.tipo,
    this.recomendaciones,
    this.estado,
  });

  // Convertir a Map para Firestore
  Map<String, dynamic> toMap() {
    return {
      'fecha': Timestamp.fromDate(fecha),
      'ph': ph,
      'cloro': cloro,
      'imageUrl': imageUrl,
      'tipo': tipo,
      'recomendaciones': recomendaciones ?? [],
      'estado': estado ?? 'completado',
    };
  }

  // Crear desde documento de Firestore
  factory Medicion.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Medicion(
      id: doc.id,
      fecha: (data['fecha'] as Timestamp).toDate(),
      ph: data['ph']?.toDouble(),
      cloro: data['cloro']?.toDouble(),
      imageUrl: data['imageUrl'],
      tipo: data['tipo'] ?? 'manual',
      recomendaciones: List<String>.from(data['recomendaciones'] ?? []),
      estado: data['estado'] ?? 'completado',
    );
  }

  // Getters para evaluar estado del agua
  String get estadoPh {
    if (ph == null) return 'Desconocido';
    if (ph! < 7.0) return 'Bajo (ácido)';
    if (ph! > 7.8) return 'Alto (básico)';
    return 'Óptimo';
  }

  String get estadoCloro {
    if (cloro == null) return 'Desconocido';
    if (cloro! < 1.0) return 'Bajo';
    if (cloro! > 3.0) return 'Alto';
    return 'Óptimo';
  }

  bool get esOptimo {
    if (ph == null || cloro == null) return false;
    return ph! >= 7.0 && ph! <= 7.8 && cloro! >= 1.0 && cloro! <= 3.0;
  }
}
