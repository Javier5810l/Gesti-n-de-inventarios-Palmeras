import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../views/widgets/auth_button.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombresController = TextEditingController();
  final _apellidosController = TextEditingController();
  final _dniController = TextEditingController();
  final _celularController = TextEditingController();
  final _fechaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  Future<void> _registrar() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final String email = _emailController.text.trim();

        // 1. Crear usuario en Firebase Auth
        UserCredential credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: _passwordController.text.trim(),
        );

        if (credential.user != null) {
          await credential.user!.updateDisplayName(
              "${_nombresController.text.trim()} ${_apellidosController.text.trim()}");

          // 2. GUARDADO AUTOMÁTICO USANDO EL CORREO COMO ID (Opción A)
          await FirebaseFirestore.instance.collection('usuarios').doc(email).set({
            'nombres': _nombresController.text.trim(),
            'apellidos': _apellidosController.text.trim(),
            'nombre_usuario': "${_nombresController.text.trim()} ${_apellidosController.text.trim()}",
            'dni': _dniController.text.trim(),
            'celular': _celularController.text.trim(),
            'fecha_nacimiento': _fechaController.text.trim(),
            'correo': email,
            'rol': 'trabajador', // Rol por defecto
            'fecha_registro': DateTime.now(),
            'uid': credential.user!.uid,
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("¡Trabajador registrado con éxito!"), backgroundColor: Colors.green),
            );
            Navigator.pushReplacementNamed(context, '/login');
          }
        }
      } on FirebaseAuthException catch (e) {
        String msg = "Error al registrar";
        if (e.code == 'email-already-in-use') msg = "El correo ya está registrado";
        _mostrarError(msg);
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
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.green[800]!, Colors.green[50]!],
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 500),
                  padding: const EdgeInsets.all(30),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Text("Nuevo Trabajador", style: GoogleFonts.lobster(fontSize: 32, color: Colors.green[900])),
                        const Text("Sistema de Inventario - Pisco 2026", style: TextStyle(color: Colors.grey, fontSize: 13)),
                        const SizedBox(height: 25),
                        _buildTextField(controller: _nombresController, label: "Nombres", icon: Icons.person),
                        _buildTextField(controller: _apellidosController, label: "Apellidos", icon: Icons.person_outline),
                        Row(
                          children: [
                            Expanded(child: _buildTextField(controller: _dniController, label: "DNI", icon: Icons.badge, isNumber: true, length: 8)),
                            const SizedBox(width: 10),
                            Expanded(child: _buildTextField(controller: _celularController, label: "Celular", icon: Icons.phone, isNumber: true, length: 9)),
                          ],
                        ),
                        _buildTextField(controller: _fechaController, label: "Fecha Nacimiento", icon: Icons.cake, hint: "DD/MM/AAAA"),
                        _buildTextField(controller: _emailController, label: "Correo Electrónico", icon: Icons.email),
                        _buildTextField(
                          controller: _passwordController,
                          label: "Contraseña",
                          icon: Icons.lock,
                          isPassword: true,
                          obscureText: _obscurePass,
                          onSuffixIconPressed: () => setState(() => _obscurePass = !_obscurePass),
                        ),
                        _buildTextField(
                          controller: _confirmController,
                          label: "Confirmar Contraseña",
                          icon: Icons.lock_reset,
                          isPassword: true,
                          obscureText: _obscureConfirm,
                          isConfirm: true,
                          onSuffixIconPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                        ),
                        const SizedBox(height: 25),
                        _isLoading ? const CircularProgressIndicator(color: Colors.green) : AuthButton(text: "CREAR CUENTA", onPressed: _registrar),
                        TextButton(
                          onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                          child: const Text("¿Ya tienes cuenta? Inicia sesión", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                        ),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    bool obscureText = false,
    bool isNumber = false,
    int? length,
    String? hint,
    bool isConfirm = false,
    VoidCallback? onSuffixIconPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: (isNumber || label == "Fecha Nacimiento") ? TextInputType.number : TextInputType.emailAddress,
        inputFormatters: [
          if (isNumber) FilteringTextInputFormatter.digitsOnly,
          if (length != null) LengthLimitingTextInputFormatter(length),
          if (label == "Fecha Nacimiento") FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
        ],
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: Colors.green[700]),
          suffixIcon: isPassword ? IconButton(icon: Icon(obscureText ? Icons.visibility_off : Icons.visibility), onPressed: onSuffixIconPressed) : null,
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey[200]!)),
        ),
        validator: (v) {
          if (v == null || v.isEmpty) return "Obligatorio";
          if (length != null && v.length != length) return "Debe tener $length dígitos";
          if (isConfirm && v != _passwordController.text) return "Las claves no coinciden";
          return null;
        },
      ),
    );
  }
}