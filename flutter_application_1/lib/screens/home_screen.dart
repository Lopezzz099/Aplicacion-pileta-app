import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/medicion.dart';
import '../services/firebase_service.dart';
import 'captura_screen.dart';
import 'manual_input_screen.dart';
import 'medicion_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Control de Pileta'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Tarjetas de acción
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: _ActionCard(
                    icon: Icons.camera_alt,
                    title: 'Analizar Foto',
                    color: Colors.blue,
                    onTap: () => _navegarACaptura(),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _ActionCard(
                    icon: Icons.edit,
                    title: 'Ingreso Manual',
                    color: Colors.green,
                    onTap: () => _navegarAManual(),
                  ),
                ),
              ],
            ),
          ),

          // Lista de mediciones
          Expanded(
            child: StreamBuilder<List<Medicion>>(
              stream: _firebaseService.obtenerMediciones(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        Text('Error: ${snapshot.error}'),
                      ],
                    ),
                  );
                }

                final mediciones = snapshot.data ?? [];

                if (mediciones.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.water_drop_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No hay mediciones aún',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Comienza analizando una foto o ingresando datos',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: mediciones.length,
                  itemBuilder: (context, index) {
                    return _MedicionCard(
                      medicion: mediciones[index],
                      onTap: () => _navegarADetalle(mediciones[index]),
                      onDelete: () => _eliminarMedicion(mediciones[index]),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _navegarACaptura() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CapturaScreen()),
    );
  }

  void _navegarAManual() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ManualInputScreen()),
    );
  }

  void _navegarADetalle(Medicion medicion) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MedicionDetailScreen(medicionId: medicion.id),
      ),
    );
  }

  Future<void> _eliminarMedicion(Medicion medicion) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar medición'),
        content: const Text('¿Estás seguro de eliminar esta medición?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmado == true) {
      try {
        await _firebaseService.eliminarMedicion(medicion.id);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Medición eliminada')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MedicionCard extends StatelessWidget {
  final Medicion medicion;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _MedicionCard({
    required this.medicion,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    medicion.tipo == 'manual' ? Icons.edit : Icons.camera_alt,
                    color: medicion.tipo == 'manual'
                        ? Colors.green
                        : Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          medicion.tipo == 'manual'
                              ? 'Ingreso Manual'
                              : 'Análisis de Foto',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          dateFormat.format(medicion.fecha),
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (medicion.estado == 'procesando')
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: onDelete,
                    ),
                ],
              ),
              if (medicion.estado == 'procesando') ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
                const Text(
                  'Procesando imagen...',
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
              ] else if (medicion.ph != null && medicion.cloro != null) ...[
                const Divider(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _ValorChip(
                        label: 'pH',
                        valor: medicion.ph!.toStringAsFixed(1),
                        color: _getColorForPh(medicion.ph!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ValorChip(
                        label: 'Cloro',
                        valor: '${medicion.cloro!.toStringAsFixed(1)} ppm',
                        color: _getColorForCloro(medicion.cloro!),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getColorForPh(double ph) {
    if (ph < 7.0 || ph > 7.8) return Colors.orange;
    return Colors.green;
  }

  Color _getColorForCloro(double cloro) {
    if (cloro < 1.0 || cloro > 3.0) return Colors.orange;
    return Colors.green;
  }
}

class _ValorChip extends StatelessWidget {
  final String label;
  final String valor;
  final Color color;

  const _ValorChip({
    required this.label,
    required this.valor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
          Text(
            valor,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
