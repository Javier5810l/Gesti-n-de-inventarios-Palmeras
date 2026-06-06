import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:inventarioproject/views/widgets/auth_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> iniciarSesion() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final String email = _emailController.text.trim();

        // 1. Auth en Firebase
        UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: _passwordController.text.trim(),
        );

        // 2. Verificación de perfil por ID de Correo
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('usuarios')
            .doc(email) // Busca directamente el documento con nombre = email
            .get();

        if (userDoc.exists) {
          if (mounted) Navigator.pushReplacementNamed(context, '/home');
        } else {
          await FirebaseAuth.instance.signOut();
          _mostrarError("Acceso denegado: El usuario no tiene perfil registrado.");
        }
      } on FirebaseAuthException catch (e) {
        String errorMsg = "Error: ${e.code}";
        if (e.code == 'user-not-found') errorMsg = "Correo no registrado";
        if (e.code == 'wrong-password') errorMsg = "Contraseña incorrecta";
        _mostrarError(errorMsg);
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _mostrarError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[800]!, Colors.green[50]!],
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: Card(
                elevation: 10, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  padding: const EdgeInsets.all(30),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Icon(Icons.restaurant_menu, size: 60, color: Colors.green[800]),
                        Text("PalmerApp", style: GoogleFonts.lobster(fontSize: 40, color: Colors.green[900])),
                        const SizedBox(height: 30),
                        _buildTextField(controller: _emailController, label: "Correo", icon: Icons.email),
                        const SizedBox(height: 15),
                        _buildTextField(controller: _passwordController, label: "Contraseña", icon: Icons.lock, isPassword: true),
                        const SizedBox(height: 30),
                        _isLoading ? const CircularProgressIndicator() : AuthButton(text: "INICIAR SESIÓN", onPressed: iniciarSesion),
                        TextButton(onPressed: () => Navigator.pushNamed(context, '/register'), child: const Text("¿No tienes cuenta? Regístrate")),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String label, required IconData icon, bool isPassword = false}) {
    return TextFormField(
      controller: controller, obscureText: isPassword,
      decoration: InputDecoration(
        labelText: label, prefixIcon: Icon(icon, color: Colors.green[700]),
        filled: true, fillColor: Colors.grey[50], border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
      validator: (v) => (v == null || v.isEmpty) ? "Campo obligatorio" : null,
    );
  }
}