import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReportFaltantesScreen extends StatelessWidget {
  const ReportFaltantesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final noteCtrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text("Reportar Faltante Urgente"), backgroundColor: Colors.amber[900]),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.warning_amber_rounded, size: 80, color: Colors.amber),
            const Text("¿Qué falta en el restaurante?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              controller: noteCtrl,
              maxLines: 5,
              decoration: const InputDecoration(hintText: "Ej: Se acabó el gas de la cocina secundaria...", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[900], minimumSize: const Size(double.infinity, 50)),
              onPressed: () async {
                if (noteCtrl.text.isEmpty) return;
                await FirebaseFirestore.instance.collection('alertas_urgentes').add({
                  'mensaje': noteCtrl.text,
                  'usuario': FirebaseAuth.instance.currentUser?.email,
                  'fecha': DateTime.now(),
                  'leido': false
                });
                Navigator.pop(context);
              },
              child: const Text("ENVIAR AVISO AL ADMIN", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }
}