import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const PoolApp());
}

class PoolApp extends StatelessWidget {
  const PoolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Pileta',
      home: Scaffold(
        appBar: AppBar(title: const Text('Bienvenido')),
        body: const Center(child: Text('Firebase está inicializado')),
      ),
    );
  }
}

class PoolForm extends StatefulWidget {
  const PoolForm({super.key});

  @override
  State<PoolForm> createState() => _PoolFormState();
}

class _PoolFormState extends State<PoolForm> {
  final _litrosController = TextEditingController();

  @override
  void dispose() {
    _litrosController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar pileta')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _litrosController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Cantidad de litros',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final litros = int.tryParse(_litrosController.text) ?? 0;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Pileta registrada con $litros litros')),
                );
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}