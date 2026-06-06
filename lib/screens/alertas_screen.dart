import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

class AlertasScreen extends StatelessWidget {
  const AlertasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text("Alertas de Inventario",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.red[900],
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Filtra productos con stock crítico (5 o menos)
        stream: FirebaseFirestore.instance
            .collection('productos')
            .where('cantidad', isLessThanOrEqualTo: 5)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) return _buildTodoEnOrden();

          return GridView.builder(
            padding: const EdgeInsets.all(20),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 250, // Mantiene las tarjetas pequeñas y elegantes
              mainAxisSpacing: 20,
              crossAxisSpacing: 20,
              childAspectRatio: 0.8,
            ),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final prod = docs[index].data() as Map<String, dynamic>;
              final String? imgData = prod['fotoUrl'];
              final double stock = (prod['cantidad'] ?? 0).toDouble();

              // LÓGICA DE ETIQUETAS DINÁMICAS
              String textoEstado;
              Color colorEstado;

              if (stock <= 0) {
                textoEstado = "AGOTADO";
                colorEstado = Colors.black;
              } else {
                textoEstado = "POR AGOTARSE: $stock";
                colorEstado = Colors.orange[900]!;
              }

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5)
                    )
                  ],
                ),
                child: Column(
                  children: [
                    // Imagen del Producto
                    Expanded(
                      flex: 3,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                        child: (imgData != null && imgData.isNotEmpty)
                            ? Image.memory(
                          base64Decode(imgData),
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                            : Container(
                          color: Colors.red[50],
                          child: const Icon(Icons.inventory_2, color: Colors.red, size: 40),
                        ),
                      ),
                    ),

                    // Información y Alerta
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              prod['nombre'] ?? "Sin nombre",
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            // Badge de Alerta
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: colorEstado,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                textoEstado,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900
                                ),
                              ),
                            ),
                            if (stock > 0)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  "${prod['unidad'] ?? 'unid.'}",
                                  style: TextStyle(color: Colors.grey[600], fontSize: 10),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTodoEnOrden() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, size: 80, color: Colors.green),
          const SizedBox(height: 15),
          Text(
              "Inventario completo",
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)
          ),
          const Text("No hay productos con stock bajo actualmente."),
        ],
      ),
    );
  }
}