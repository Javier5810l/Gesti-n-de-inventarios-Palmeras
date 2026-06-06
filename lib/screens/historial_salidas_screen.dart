import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class HistorialSalidasScreen extends StatelessWidget {
  const HistorialSalidasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Historial de Salidas", style: GoogleFonts.poppins()),
        backgroundColor: Colors.red[900],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('reportes_salidas')
            .orderBy('fecha', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final reportes = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: reportes.length,
            itemBuilder: (context, index) {
              final data = reportes[index].data() as Map<String, dynamic>;
              final DateTime fecha = (data['fecha'] as Timestamp).toDate();
              final bool entregado = data['estado'] == 'Entregado';

              return Card(
                child: ListTile(
                  leading: Icon(
                    entregado ? Icons.check_circle : Icons.timer,
                    color: entregado ? Colors.green : Colors.orange,
                  ),
                  title: Text("Salida: ${DateFormat('dd/MM/yyyy HH:mm').format(fecha)}"),
                  subtitle: Text("Usuario: ${data['usuario']}\nItems: ${data['cantidadItems']}"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => _verDetalle(context, data),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _verDetalle(BuildContext context, Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Detalle del Reporte"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: (data['productos'] as List).length,
            itemBuilder: (context, i) {
              final p = data['productos'][i];
              return ListTile(
                title: Text(p['productoNombre']),
                trailing: Text("Cant: ${p['cantidad']}"),
              );
            },
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cerrar"))],
      ),
    );
  }
}