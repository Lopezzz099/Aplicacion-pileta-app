import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/firebase_service.dart';

class ManualInputScreen extends StatefulWidget {
  const ManualInputScreen({super.key});

  @override
  State<ManualInputScreen> createState() => _ManualInputScreenState();
}

class _ManualInputScreenState extends State<ManualInputScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final _formKey = GlobalKey<FormState>();
  final _phController = TextEditingController();
  final _cloroController = TextEditingController();
  bool _guardando = false;

  @override
  void dispose() {
    _phController.dispose();
    _cloroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ingreso Manual')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Icon(Icons.science, size: 48, color: Colors.green[700]),
                      const SizedBox(height: 16),
                      const Text(
                        'Ingresa los valores medidos',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Valores óptimos:\n'
                        'pH: 7.0 - 7.8\n'
                        'Cloro: 1.0 - 3.0 ppm',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Campo pH
              TextFormField(
                controller: _phController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                decoration: InputDecoration(
                  labelText: 'pH',
                  hintText: 'Ej: 7.2',
                  prefixIcon: const Icon(Icons.water_drop),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.blue[50],
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa un valor de pH';
                  }
                  final ph = double.tryParse(value);
                  if (ph == null) {
                    return 'Valor inválido';
                  }
                  if (ph < 0 || ph > 14) {
                    return 'El pH debe estar entre 0 y 14';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Campo Cloro
              TextFormField(
                controller: _cloroController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                decoration: InputDecoration(
                  labelText: 'Cloro (ppm)',
                  hintText: 'Ej: 2.0',
                  prefixIcon: const Icon(Icons.bubble_chart),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.green[50],
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa un valor de cloro';
                  }
                  final cloro = double.tryParse(value);
                  if (cloro == null) {
                    return 'Valor inválido';
                  }
                  if (cloro < 0 || cloro > 10) {
                    return 'El cloro debe estar entre 0 y 10 ppm';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 32),

              // Botón guardar
              FilledButton.icon(
                onPressed: _guardando ? null : _guardarMedicion,
                icon: _guardando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save),
                label: Text(_guardando ? 'Guardando...' : 'Guardar Medición'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _guardarMedicion() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _guardando = true;
    });

    try {
      final ph = double.parse(_phController.text);
      final cloro = double.parse(_cloroController.text);

      await _firebaseService.guardarMedicionManual(ph: ph, cloro: cloro);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medición guardada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }
}
