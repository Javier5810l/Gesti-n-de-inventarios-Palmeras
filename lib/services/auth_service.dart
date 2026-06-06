import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Obtener rol usando el correo como ID
  Future<String> obtenerRol(String email) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('usuarios').doc(email).get();
      if (doc.exists) {
        return doc['rol'] ?? 'trabajador';
      }
      return 'trabajador';
    } catch (e) {
      return 'trabajador';
    }
  }

  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }
}