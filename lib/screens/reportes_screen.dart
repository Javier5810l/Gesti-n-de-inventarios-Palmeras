import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  String _filtroCat = 'Todos';

  @override
  Widget build(BuildContext context) {
    // Consulta base
    Query query = FirebaseFirestore.instance.collection('productos');

    // Aplicar filtro si no es 'Todos'
    if (_filtroCat != 'Todos') {
      query = query.where('categoria', isEqualTo: _filtroCat);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Análisis de Inventario"),
        backgroundColor: Colors.indigo[900],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // SECCIÓN DE FILTROS (Chips)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            color: Colors.indigo[50],
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: ['Todos', 'Carnes', 'Verduras', 'Abarrotes', 'Limpieza', 'Otros'].map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: _filtroCat == cat,
                      onSelected: (sel) => setState(() => _filtroCat = sel ? cat : 'Todos'),
                      selectedColor: Colors.indigo[200],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // LISTADO CON IMÁGENES Y BARRAS DE PROGRESO
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: query.snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                final productos = snapshot.data!.docs;

                if (productos.isEmpty) {
                  return const Center(child: Text("No hay insumos en esta categoría"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: productos.length,
                  itemBuilder: (context, index) {
                    final p = productos[index].data() as Map<String, dynamic>;
                    double cant = (p['cantidad'] ?? 0).toDouble();
                    String? imgData = p['fotoUrl'];

                    // Cálculo de barra: rojo si es <= 5, azul si es normal
                    // Suponemos 50 como stock máximo para el ejemplo visual
                    double porcentaje = (cant / 50).clamp(0.0, 1.0);

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            // 1. Miniatura de Imagen (Base64)
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: (imgData != null && imgData.isNotEmpty)
                                  ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.memory(
                                  base64Decode(imgData),
                                  fit: BoxFit.cover,
                                ),
                              )
                                  : const Icon(Icons.fastfood, color: Colors.grey),
                            ),
                            const SizedBox(width: 15),

                            // 2. Información y Barra de Progreso
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p['nombre'] ?? "Sin nombre",
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  const SizedBox(height: 8),
                                  // Barra visual
                                  LinearProgressIndicator(
                                    value: porcentaje,
                                    minHeight: 10,
                                    backgroundColor: Colors.grey[200],
                                    color: cant <= 5 ? Colors.red : Colors.indigo[400],
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    cant <= 5 ? "¡REABASTECER URGENTE!" : "Stock suficiente",
                                    style: TextStyle(
                                      color: cant <= 5 ? Colors.red : Colors.grey[600],
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),

                            // 3. Cantidad Numérica
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "$cant",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: cant <= 5 ? Colors.red : Colors.black,
                                  ),
                                ),
                                Text(
                                  p['unidad'] ?? "unid.",
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}