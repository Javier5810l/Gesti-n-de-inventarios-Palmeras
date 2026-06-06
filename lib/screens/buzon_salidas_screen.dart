import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class BuzonSalidasScreen extends StatelessWidget {
  const BuzonSalidasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Pedidos por Despachar", style: GoogleFonts.poppins()),
        backgroundColor: Colors.orange[700],
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Consulta filtrada por estado Pendiente y ordenada por fecha
        stream: FirebaseFirestore.instance
            .collection('reportes_salidas')
            .where('estado', isEqualTo: 'Pendiente')
            .orderBy('fecha', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          // 1. Manejo de Errores (Si falta el índice, aquí aparecerá el mensaje)
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 60),
                    const SizedBox(height: 10),
                    Text(
                      "Error de consulta:\n${snapshot.error}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 10),
                    const Text("Asegúrate de haber creado el Índice en Firestore."),
                  ],
                ),
              ),
            );
          }

          // 2. Estado de Carga
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 3. Si no hay datos
          final reportes = snapshot.data!.docs;
          if (reportes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 10),
                  Text("No hay pedidos pendientes",
                      style: GoogleFonts.poppins(color: Colors.grey, fontSize: 16)),
                ],
              ),
            );
          }

          // 4. Lista de Pedidos
          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: reportes.length,
            itemBuilder: (context, index) {
              final reporte = reportes[index];
              final data = reporte.data() as Map<String, dynamic>;

              // Mapeo seguro de datos
              final List productos = data['productos'] ?? [];
              final DateTime fecha = (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now();
              final String solicitadoPor = data['usuario'] ?? "Desconocido";

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ExpansionTile(
                  leading: const Icon(Icons.pending_actions, color: Colors.orange),
                  title: Text(
                    "Pedido: ${DateFormat('HH:mm - dd/MM').format(fecha)}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("Solicitado por: $solicitadoPor"),
                  children: [
                    const Divider(),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text("LISTA DE PRODUCTOS",
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                    ),
                    // Lista interna de productos
                    ...productos.map((p) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.label_important_outline, size: 18),
                      title: Text(p['productoNombre'] ?? "Sin nombre"),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(10)
                        ),
                        child: Text(
                          "Cant: ${p['cantidad']}",
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                      ),
                    )).toList(),

                    // Botón de Confirmación
                    Padding(
                      padding: const EdgeInsets.all(15),
                      child: SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green[700],
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                          ),
                          onPressed: () => _completarDespacho(context, reporte.id),
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text("MARCAR COMO ENTREGADO"),
                        ),
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Función para actualizar el estado en Firebase
  Future<void> _completarDespacho(BuildContext context, String id) async {
    try {
      await FirebaseFirestore.instance.collection('reportes_salidas').doc(id).update({
        'estado': 'Entregado',
        'fechaEntrega': DateTime.now(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("Insumos entregados y stock actualizado"),
              backgroundColor: Colors.green[800],
              behavior: SnackBarBehavior.floating,
            )
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error al entregar: $e"), backgroundColor: Colors.red)
        );
      }
    }
  }
}