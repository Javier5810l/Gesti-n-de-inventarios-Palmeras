import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class MovimientosScreen extends StatelessWidget {
  const MovimientosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Movimientos Recientes"),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('movimientos')
            .orderBy('fecha', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Error al cargar"));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No hay movimientos registrados todavía."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final mov = docs[index].data() as Map<String, dynamic>;

              // Evitar errores si la fecha es nula momentáneamente
              final DateTime fecha = (mov['fecha'] as Timestamp?)?.toDate() ?? DateTime.now();
              final String? imgBase64 = mov['fotoUrl'];
              final String tipo = mov['tipo'] ?? "OTROS";
              final String usuario = mov['usuario'] ?? "Desconocido";
              final double cantidad = (mov['cantidad'] ?? 0).toDouble();

              // LÓGICA DE SIGNOS Y COLORES
              // Si es INGRESO es positivo (+), si es MERMA o SALIDA es negativo (-)
              bool esPositivo = tipo == 'INGRESO';
              String signo = esPositivo ? "+" : "-";
              Color colorMov = esPositivo ? Colors.green[700]! : Colors.red[700]!;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      // CONTENEDOR DE LA IMAGEN
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: (imgBase64 != null && imgBase64.isNotEmpty)
                            ? ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: Image.memory(
                            base64Decode(imgBase64),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.broken_image, color: Colors.grey),
                          ),
                        )
                            : Icon(esPositivo ? Icons.add_box : Icons.indeterminate_check_box, color: colorMov.withOpacity(0.5)),
                      ),
                      const SizedBox(width: 15),

                      // INFORMACIÓN DEL MOVIMIENTO
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mov['productoNombre'] ?? "Producto",
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            // Signo y color dinámico
                            Text(
                              "$tipo: $signo$cantidad ${mov['unidad'] ?? ''}",
                              style: TextStyle(
                                color: colorMov,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 6),
                            // Usuario responsable
                            Row(
                              children: [
                                const Icon(Icons.person, size: 12, color: Colors.grey),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    "Por: $usuario",
                                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            // Fecha y hora
                            Text(
                              DateFormat('dd/MM/yyyy - hh:mm a').format(fecha),
                              style: const TextStyle(color: Colors.blueGrey, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}