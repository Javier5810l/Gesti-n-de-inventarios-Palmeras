import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // NECESARIO PARA LOS FORMATTERS
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

class IngresosMScreen extends StatefulWidget {
  const IngresosMScreen({super.key});

  @override
  State<IngresosMScreen> createState() => _IngresosMScreenState();
}

class _IngresosMScreenState extends State<IngresosMScreen> {
  final _cantCtrl = TextEditingController();
  final _nuevoNombreCtrl = TextEditingController();

  String? _idSeleccionado;
  String? _nombreSeleccionado;
  String? _fotoBase64;

  String _unidadSeleccionada = 'Kilos';
  String _categoriaSeleccionada = 'Abarrotes';
  bool _esProductoNuevo = false;
  bool _isSaving = false;

  final List<String> _unidades = ['Kilos', 'Sacos', 'Jabas', 'Unidades', 'Litros', 'Atados'];
  final List<String> _categorias = ['Abarrotes', 'Verduras', 'Carnes', 'Lácteos', 'Limpieza', 'Bebidas'];

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 70,
    );

    if (image != null) {
      Uint8List bytes = await image.readAsBytes();
      setState(() {
        _fotoBase64 = base64Encode(bytes);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.green[900]!, Colors.grey[100]!],
            stops: const [0.1, 0.4],
          ),
        ),
        child: Column(
          children: [
            AppBar(
              title: Text("Carga de Inventario", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              backgroundColor: Colors.transparent,
              elevation: 0,
              foregroundColor: Colors.white,
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 500),
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.98),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 20)],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_esProductoNuevo) ...[
                          GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              height: 150,
                              width: 150,
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.green[800]!, width: 2),
                              ),
                              child: _fotoBase64 == null
                                  ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo, size: 40, color: Colors.green[800]),
                                  const Text("Subir Foto", style: TextStyle(fontSize: 12)),
                                ],
                              )
                                  : ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Image.memory(base64Decode(_fotoBase64!), fit: BoxFit.cover),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ] else ...[
                          Icon(Icons.add_business_rounded, size: 60, color: Colors.green[800]),
                          const SizedBox(height: 10),
                        ],

                        Text(_esProductoNuevo ? "Nuevo Producto" : "Registrar Carga",
                            style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 20),

                        SwitchListTile(
                          title: const Text("¿Es un producto nuevo?", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                          value: _esProductoNuevo,
                          activeColor: Colors.green[800],
                          onChanged: (val) => setState(() {
                            _esProductoNuevo = val;
                            _idSeleccionado = null;
                            _fotoBase64 = null;
                          }),
                        ),
                        const Divider(),

                        if (!_esProductoNuevo) ...[
                          StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance.collection('productos').orderBy('nombre').snapshots(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) return const CircularProgressIndicator();
                              return DropdownButtonFormField<String>(
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: "Insumo Existente",
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                                  prefixIcon: const Icon(Icons.search),
                                ),
                                items: snapshot.data!.docs.map((p) {
                                  final data = p.data() as Map<String, dynamic>;
                                  return DropdownMenuItem(
                                    value: p.id,
                                    child: Text("${data['nombre']} (${data['unidad']})"),
                                    onTap: () {
                                      _nombreSeleccionado = data['nombre'];
                                      _fotoBase64 = data['fotoUrl'];
                                    },
                                  );
                                }).toList(),
                                onChanged: (val) => setState(() => _idSeleccionado = val),
                              );
                            },
                          ),
                        ] else ...[
                          TextField(
                            controller: _nuevoNombreCtrl,
                            decoration: InputDecoration(
                              labelText: "Nombre del producto",
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                              prefixIcon: const Icon(Icons.edit),
                            ),
                          ),
                          const SizedBox(height: 15),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _categoriaSeleccionada,
                                  decoration: InputDecoration(labelText: "Categoría", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                                  items: _categorias.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                                  onChanged: (val) => setState(() => _categoriaSeleccionada = val!),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _unidadSeleccionada,
                                  decoration: InputDecoration(labelText: "Unidad", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                                  items: _unidades.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                                  onChanged: (val) => setState(() => _unidadSeleccionada = val!),
                                ),
                              ),
                            ],
                          ),
                        ],

                        const SizedBox(height: 20),

                        // TEXTFIELD CORREGIDO PARA BLOQUEAR NEGATIVOS
                        TextField(
                          controller: _cantCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                          // BLOQUEO DE SIGNOS Y NEGATIVOS A NIVEL DE TECLADO
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*')),
                          ],
                          decoration: InputDecoration(
                            labelText: "Cantidad que ingresa",
                            prefixIcon: const Icon(Icons.add_circle_outline, color: Colors.green, size: 30),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                            filled: true,
                            fillColor: Colors.green[50],
                          ),
                        ),

                        const SizedBox(height: 35),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green[800],
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            ),
                            onPressed: _isSaving ? null : _procesarCarga,
                            child: _isSaving
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text("CONFIRMAR INGRESO", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _procesarCarga() async {
    final double? cantidadIngresada = double.tryParse(_cantCtrl.text);

    // Validación de seguridad para evitar ceros o vacíos
    if (cantidadIngresada == null || cantidadIngresada <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ingresa una cantidad válida mayor a cero")),
      );
      return;
    }

    if (!_esProductoNuevo && _idSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Selecciona un producto existente")),
      );
      return;
    }

    setState(() => _isSaving = true);
    final batch = FirebaseFirestore.instance.batch();
    final String email = FirebaseAuth.instance.currentUser?.email ?? "Desconocido";

    try {
      DocumentReference prodRef;
      String nombreFinal;

      if (_esProductoNuevo) {
        prodRef = FirebaseFirestore.instance.collection('productos').doc();
        nombreFinal = _nuevoNombreCtrl.text.trim();
        batch.set(prodRef, {
          'id': prodRef.id,
          'nombre': nombreFinal,
          'cantidad': cantidadIngresada,
          'unidad': _unidadSeleccionada,
          'categoria': _categoriaSeleccionada,
          'fotoUrl': _fotoBase64 ?? "",
          'ultima_actualizacion': FieldValue.serverTimestamp(),
        });
      } else {
        prodRef = FirebaseFirestore.instance.collection('productos').doc(_idSeleccionado);
        nombreFinal = _nombreSeleccionado!;
        batch.update(prodRef, {
          'cantidad': FieldValue.increment(cantidadIngresada),
          'ultima_actualizacion': FieldValue.serverTimestamp(),
        });
      }

      DocumentReference movRef = FirebaseFirestore.instance.collection('movimientos').doc();
      batch.set(movRef, {
        'productoId': prodRef.id,
        'productoNombre': nombreFinal,
        'tipo': 'INGRESO',
        'cantidad': cantidadIngresada,
        'fecha': FieldValue.serverTimestamp(),
        'usuario': email,
        'fotoUrl': _fotoBase64 ?? "",
      });

      await batch.commit();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint("Error: $e");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}