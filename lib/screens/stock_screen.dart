import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  String _filtroCat = 'Todos';
  String _busqueda = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // 1. Configuración de la consulta base
    Query query = FirebaseFirestore.instance.collection('productos');

    // 2. Aplicar filtro de categoría si no es 'Todos'
    if (_filtroCat != 'Todos') {
      query = query.where('categoria', isEqualTo: _filtroCat);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Stock de Insumos"),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // BARRA DE BÚSQUEDA
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: "Buscar insumo...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _busqueda.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear), onPressed: () {
                  setState(() { _searchCtrl.clear(); _busqueda = ''; });
                })
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onChanged: (val) => setState(() => _busqueda = val.toLowerCase()),
            ),
          ),

          // FILTRO DE CATEGORÍAS (Chips)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: ['Todos', 'Carnes', 'Verduras', 'Abarrotes', 'Limpieza', 'Otros'].map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 5),
                  child: FilterChip(
                    label: Text(cat),
                    selected: _filtroCat == cat,
                    onSelected: (bool sel) => setState(() => _filtroCat = sel ? cat : 'Todos'),
                    selectedColor: Colors.blue[100],
                    checkmarkColor: Colors.blue[900],
                  ),
                );
              }).toList(),
            ),
          ),

          // LISTADO DE PRODUCTOS
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: query.snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                // Filtrado por texto de búsqueda localmente
                final docs = snapshot.data!.docs.where((d) {
                  final nombre = (d['nombre'] as String).toLowerCase();
                  return nombre.contains(_busqueda);
                }).toList();

                if (docs.isEmpty) return const Center(child: Text("No se encontraron resultados"));

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final p = docs[index].data() as Map<String, dynamic>;
                    final String? imgData = p['fotoUrl'];

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: ListTile(
                        leading: Container(
                          width: 50, height: 50,
                          decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
                          child: (imgData != null && imgData.isNotEmpty)
                              ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.memory(base64Decode(imgData), fit: BoxFit.cover),
                          )
                              : const Icon(Icons.inventory_2),
                        ),
                        title: Text(p['nombre'] ?? "Sin nombre", style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("${p['categoria']} | ${p['unidad']}"),
                        trailing: Text("${p['cantidad']}",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,
                                color: (p['cantidad'] ?? 0) <= 5 ? Colors.red : Colors.green)),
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