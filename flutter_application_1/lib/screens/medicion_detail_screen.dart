import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/medicion.dart';
import '../services/firebase_service.dart';

class MedicionDetailScreen extends StatelessWidget {
  final String medicionId;
  final FirebaseService _firebaseService = FirebaseService();

  MedicionDetailScreen({super.key, required this.medicionId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de Medición')),
      body: StreamBuilder<Medicion?>(
        stream: _firebaseService.obtenerMedicion(medicionId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                ],
              ),
            );
          }

          final medicion = snapshot.data;
          if (medicion == null) {
            return const Center(child: Text('Medición no encontrada'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Imagen si existe
                if (medicion.imageUrl != null) ...[
                  Card(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        medicion.imageUrl!,
                        height: 250,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return SizedBox(
                            height: 250,
                            child: Center(
                              child: CircularProgressIndicator(
                                value:
                                    loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 250,
                            color: Colors.grey[300],
                            child: const Center(
                              child: Icon(Icons.error, size: 48),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Información general
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              medicion.tipo == 'manual'
                                  ? Icons.edit
                                  : Icons.camera_alt,
                              color: medicion.tipo == 'manual'
                                  ? Colors.green
                                  : Colors.blue,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              medicion.tipo == 'manual'
                                  ? 'Ingreso Manual'
                                  : 'Análisis de Foto',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          DateFormat('dd/MM/yyyy HH:mm').format(medicion.fecha),
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Estado
                if (medicion.estado == 'procesando')
                  Card(
                    color: Colors.orange[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Procesando...',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'La imagen está siendo analizada por IA',
                                  style: TextStyle(color: Colors.grey[700]),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  // Valores medidos
                  Row(
                    children: [
                      Expanded(
                        child: _ValorCard(
                          titulo: 'pH',
                          valor: medicion.ph?.toStringAsFixed(1) ?? '--',
                          estado: medicion.estadoPh,
                          color: _getColorForPh(medicion.ph),
                          icono: Icons.water_drop,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ValorCard(
                          titulo: 'Cloro',
                          valor: medicion.cloro != null
                              ? '${medicion.cloro!.toStringAsFixed(1)} ppm'
                              : '--',
                          estado: medicion.estadoCloro,
                          color: _getColorForCloro(medicion.cloro),
                          icono: Icons.bubble_chart,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Estado general
                  Card(
                    color: medicion.esOptimo
                        ? Colors.green[50]
                        : Colors.orange[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Icon(
                            medicion.esOptimo
                                ? Icons.check_circle
                                : Icons.warning,
                            color: medicion.esOptimo
                                ? Colors.green
                                : Colors.orange,
                            size: 32,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              medicion.esOptimo
                                  ? 'Agua en condiciones óptimas'
                                  : 'Requiere ajuste',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: medicion.esOptimo
                                    ? Colors.green[900]
                                    : Colors.orange[900],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Recomendaciones
                  if (medicion.recomendaciones != null &&
                      medicion.recomendaciones!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.lightbulb_outline,
                                  color: Colors.amber,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Recomendaciones',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ...medicion.recomendaciones!.map(
                              (rec) => Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      '• ',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                    Expanded(child: Text(rec)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Color _getColorForPh(double? ph) {
    if (ph == null) return Colors.grey;
    if (ph < 7.0 || ph > 7.8) return Colors.orange;
    return Colors.green;
  }

  Color _getColorForCloro(double? cloro) {
    if (cloro == null) return Colors.grey;
    if (cloro < 1.0 || cloro > 3.0) return Colors.orange;
    return Colors.green;
  }
}

class _ValorCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final String estado;
  final Color color;
  final IconData icono;

  const _ValorCard({
    required this.titulo,
    required this.valor,
    required this.estado,
    required this.color,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icono, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              titulo,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Text(
              valor,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                estado,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
