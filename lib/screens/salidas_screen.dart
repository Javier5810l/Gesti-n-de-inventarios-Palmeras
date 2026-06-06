import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SalidasScreen extends StatefulWidget {
  const SalidasScreen({super.key});

  @override
  State<SalidasScreen> createState() => _SalidasScreenState();
}

class _SalidasScreenState extends State<SalidasScreen> {
  final _cantCtrl = TextEditingController();

  // Datos del selector actual
  String? _idSeleccionado;
  String? _nombreSeleccionado;
  String? _fotoBase64;
  double _stockActual = 0;
  bool _isSaving = false;

  // EL CARRITO: Lista de productos que se van agregando
  List<Map<String, dynamic>> _carrito = [];

  @override
  Widget build(BuildContext context) {
    final bool isWide = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      appBar: AppBar(
        title: Text("Generar Salida Grupal", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.red[800],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_carrito.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () => setState(() => _carrito.clear()),
              tooltip: "Vaciar lista",
            )
        ],
      ),
      body: Column(
        children: [
          // PANEL DE SELECCIÓN (Arriba)
          _buildSelectorPanel(isWide),

          // LISTA DE PRODUCTOS AGREGADOS (Abajo)
          Expanded(
            child: _carrito.isEmpty
                ? _buildEmptyState()
                : _buildCarritoList(),
          ),

          // BOTÓN DE ACCIÓN FINAL
          if (_carrito.isNotEmpty) _buildBotonFinal(),
        ],
      ),
    );
  }

  Widget _buildSelectorPanel(bool isWide) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red[800],
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
      ),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('productos').orderBy('nombre').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const LinearProgressIndicator();
                  var productos = snapshot.data!.docs;

                  return DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: _idSeleccionado,
                    decoration: const InputDecoration(labelText: "Seleccionar Insumo", prefixIcon: Icon(Icons.inventory_2)),
                    items: productos.map((p) {
                      final data = p.data() as Map<String, dynamic>;
                      double stock = (data['cantidad'] ?? 0).toDouble();
                      return DropdownMenuItem(
                        value: p.id,
                        child: Text("${data['nombre']} (Stock: $stock)"),
                        onTap: () {
                          _nombreSeleccionado = data['nombre'];
                          _fotoBase64 = data['fotoUrl'];
                          _stockActual = stock;
                        },
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _idSeleccionado = val),
                  );
                },
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _cantCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: "Cantidad",
                        prefixIcon: Icon(Icons.remove_circle_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    ),
                    onPressed: _agregarAlCarrito,
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text("Añadir"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCarritoList() {
    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: _carrito.length,
      itemBuilder: (context, index) {
        final item = _carrito[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.red[50],
              child: Text("${index + 1}", style: TextStyle(color: Colors.red[800], fontWeight: FontWeight.bold)),
            ),
            title: Text(item['productoNombre'], style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("Cantidad a retirar: ${item['cantidad']}"),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => setState(() => _carrito.removeAt(index)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 10),
          Text("No hay productos en la lista", style: TextStyle(color: Colors.grey[600], fontSize: 16)),
          const Text("Añade los insumos que solicita el cocinero", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildBotonFinal() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red[800],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          onPressed: _isSaving ? null : _procesarSalidaGrupal,
          child: _isSaving
              ? const CircularProgressIndicator(color: Colors.white)
              : Text("CONFIRMAR SALIDA DE ${_carrito.length} PRODUCTOS",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  // --- LÓGICA DE NEGOCIO ---

  void _agregarAlCarrito() {
    double cantidad = double.tryParse(_cantCtrl.text) ?? 0;

    if (_idSeleccionado == null || cantidad <= 0) {
      _showSnack("Selecciona un producto y cantidad válida", Colors.orange);
      return;
    }

    if (cantidad > _stockActual) {
      _showSnack("Stock insuficiente para $_nombreSeleccionado", Colors.red);
      return;
    }

    // Verificar si ya está en el carrito para no duplicar, sino sumar
    int indexExistente = _carrito.indexWhere((item) => item['productoId'] == _idSeleccionado);

    setState(() {
      if (indexExistente != -1) {
        _carrito[indexExistente]['cantidad'] += cantidad;
      } else {
        _carrito.add({
          'productoId': _idSeleccionado,
          'productoNombre': _nombreSeleccionado,
          'cantidad': cantidad,
          'fotoUrl': _fotoBase64,
        });
      }
      // Resetear campos superiores
      _idSeleccionado = null;
      _cantCtrl.clear();
    });
  }

  Future<void> _procesarSalidaGrupal() async {
    setState(() => _isSaving = true);

    try {
      WriteBatch batch = FirebaseFirestore.instance.batch();
      String userEmail = FirebaseAuth.instance.currentUser?.email ?? "Desconocido";
      DateTime ahora = DateTime.now();

      // 1. Crear el Reporte Maestro (Para la nueva pantalla del trabajador)
      DocumentReference reporteRef = FirebaseFirestore.instance.collection('reportes_salidas').doc();
      batch.set(reporteRef, {
        'fecha': ahora,
        'usuario': userEmail,
        'cantidadItems': _carrito.length,
        'productos': _carrito, // Array con todos los productos
        'estado': 'Pendiente', // Pendiente, Entregado, etc.
      });

      // 2. Actualizar stock y crear movimientos individuales para el historial
      for (var item in _carrito) {
        DocumentReference prodRef = FirebaseFirestore.instance.collection('productos').doc(item['productoId']);
        batch.update(prodRef, {'cantidad': FieldValue.increment(-item['cantidad'])});

        DocumentReference movRef = FirebaseFirestore.instance.collection('movimientos').doc();
        batch.set(movRef, {
          'productoId': item['productoId'],
          'productoNombre': item['productoNombre'],
          'tipo': 'SALIDA_GRUPAL',
          'reporteId': reporteRef.id,
          'cantidad': item['cantidad'],
          'fecha': ahora,
          'usuario': userEmail,
        });
      }

      await batch.commit();

      if (mounted) {
        _showSnack("Reporte de salida generado con éxito", Colors.green);
        Navigator.pop(context);
      }
    } catch (e) {
      _showSnack("Error: $e", Colors.red);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color, behavior: SnackBarBehavior.floating),
    );
  }
}