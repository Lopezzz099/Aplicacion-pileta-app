import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  String _getErrorMessage(dynamic error) {
    final errorCode = error.toString();
    
    if (errorCode.contains('invalid-email')) {
      return 'El formato del correo electrónico no es válido';
    } else if (errorCode.contains('user-not-found')) {
      return 'No existe una cuenta con este correo electrónico';
    } else if (errorCode.contains('wrong-password')) {
      return 'La contraseña es incorrecta';
    } else if (errorCode.contains('email-already-in-use')) {
      return 'Ya existe una cuenta con este correo electrónico';
    } else if (errorCode.contains('weak-password')) {
      return 'La contraseña es muy débil';
    } else if (errorCode.contains('network-request-failed')) {
      return 'Error de conexión. Verifica tu internet';
    } else if (errorCode.contains('too-many-requests')) {
      return 'Demasiados intentos. Intenta más tarde';
    } else if (errorCode.contains('invalid-credential')) {
      return 'Credenciales incorrectas. Verifica tu email y contraseña';
    } else {
      return 'Error al procesar la solicitud. Intenta nuevamente';
    }
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    
    if (email.isEmpty || password.isEmpty) {
      _showError('Por favor completa todos los campos', Icons.warning_amber);
      return;
    }
    
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Si llegamos aquí, el login fue exitoso
    } on FirebaseAuthException catch (e) {
      // Solo mostramos error si realmente hubo un problema de autenticación
      _showError(_getErrorMessage(e), Icons.error_outline);
    }
  }

  Future<void> _register() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    
    if (email.isEmpty || password.isEmpty) {
      _showError('Por favor completa todos los campos', Icons.warning_amber);
      return;
    }
    
    if (password.length < 6) {
      _showError('La contraseña debe tener al menos 6 caracteres', Icons.info_outline);
      return;
    }
    
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Si llegamos aquí, el registro fue exitoso
    } on FirebaseAuthException catch (e) {
      // Solo mostramos error si realmente hubo un problema de autenticación
      _showError(_getErrorMessage(e), Icons.error_outline);
    }
  }

  Future<void> _signInWithGoogle() async {
    try {
      // Cerrar sesión anterior de Google si existe
      await _googleSignIn.signOut();
      
      // Iniciar el flujo de autenticación de Google
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        // El usuario canceló el inicio de sesión
        return;
      }

      // Obtener los detalles de autenticación
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Crear credencial de Firebase
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Iniciar sesión en Firebase
      await FirebaseAuth.instance.signInWithCredential(credential);
      // Si llegamos aquí, el login fue exitoso
    } on FirebaseAuthException catch (e) {
      _showError(_getErrorMessage(e), Icons.error_outline);
    }
  }

  void _showError(String message, IconData icon) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: Icon(icon, size: 48, color: Colors.red[400]),
        title: const Text(
          'Atención',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          message,
          style: const TextStyle(fontSize: 16),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text(
              'Entendido',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Iniciar sesión")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.pool, size: 80, color: Colors.blue),
            const SizedBox(height: 16),
            const Text(
              'Pool App',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: "Email",
                prefixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: "Contraseña",
                prefixIcon: const Icon(Icons.lock),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _login,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Entrar", style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _register,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Registrarse", style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: Divider(thickness: 1)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text("o", style: TextStyle(color: Colors.grey[600])),
                ),
                Expanded(child: Divider(thickness: 1)),
              ],
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _signInWithGoogle,
              icon: Image.network(
                'https://www.google.com/favicon.ico',
                height: 24,
                width: 24,
              ),
              label: const Text("Continuar con Google", style: TextStyle(fontSize: 16)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                side: BorderSide(color: Colors.grey[400]!),
              ),
            ),
          ],
        ),
      ),
    );
  }
}