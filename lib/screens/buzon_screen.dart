import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminBuzonScreen extends StatelessWidget {
  const AdminBuzonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Buzón de Urgencias"),
        backgroundColor: Colors.amber[900],
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Escuchamos la colección de alertas
        stream: FirebaseFirestore.instance
            .collection('alertas_urgentes')
            .orderBy('fecha', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No hay reportes pendientes"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              var data = doc.data() as Map<String, dynamic>;
              bool leido = data['leido'] ?? false;
              DateTime fecha = (data['fecha'] as Timestamp).toDate();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                color: leido ? Colors.grey[200] : Colors.white,
                elevation: leido ? 0 : 3,
                child: ListTile(
                  leading: Icon(
                    leido ? Icons.mail_outline : Icons.priority_high,
                    color: leido ? Colors.grey : Colors.red,
                  ),
                  title: Text(
                    data['mensaje'] ?? "",
                    style: TextStyle(
                      fontWeight: leido ? FontWeight.normal : FontWeight.bold,
                      decoration: leido ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  subtitle: Text(
                    "De: ${data['usuario']}\n${DateFormat('dd/MM - HH:mm').format(fecha)}",
                  ),
                  trailing: !leido
                      ? IconButton(
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    onPressed: () => doc.reference.update({'leido': true}),
                  )
                      : const Icon(Icons.done_all, color: Colors.blue),
                ),
              );
            },
          );
        },
      ),
    );
  }
}