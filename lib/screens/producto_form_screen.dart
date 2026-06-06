import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class ProductoFormScreen extends StatefulWidget {
  final String codigoId;
  const ProductoFormScreen({super.key, required this.codigoId});

  @override
  State<ProductoFormScreen> createState() => _ProductoFormScreenState();
}

class _ProductoFormScreenState extends State<ProductoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _cantidadCtrl = TextEditingController();

  String _categoria = 'Abarrotes';
  String _unidadMedida = 'Unidad';
  String? _fotoBase64;
  bool _isSaving = false;
  bool _isNuevoProducto = true;

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _verificarProductoExistente();
  }

  Future<void> _verificarProductoExistente() async {
    final doc = await FirebaseFirestore.instance.collection('productos').doc(widget.codigoId).get();
    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        _isNuevoProducto = false;
        _nombreCtrl.text = data['nombre'] ?? "";
        _categoria = data['categoria'] ?? "Abarrotes";
        _unidadMedida = data['unidad'] ?? "Unidad";
        _fotoBase64 = data['fotoUrl'];
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 25 // Calidad baja para que el texto no sea gigante
    );
    if (pickedFile != null) {
      final bytes = await File(pickedFile.path).readAsBytes();
      setState(() {
        _imageFile = File(pickedFile.path);
        _fotoBase64 = base64Encode(bytes);
      });
    }
  }

  Future<void> _registrarTodo() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      try {
        WriteBatch batch = FirebaseFirestore.instance.batch();
        DocumentReference prodRef = FirebaseFirestore.instance.collection('productos').doc(widget.codigoId);

        Map<String, dynamic> datosProd = {
          'id': widget.codigoId,
          'cantidad': FieldValue.increment(double.parse(_cantidadCtrl.text)),
          'ultima_actualizacion': DateTime.now(),
          'fotoUrl': _fotoBase64,
        };

        if (_isNuevoProducto) {
          datosProd['nombre'] = _nombreCtrl.text.trim();
          datosProd['categoria'] = _categoria;
          datosProd['unidad'] = _unidadMedida;
        }

        batch.set(prodRef, datosProd, SetOptions(merge: true));

        DocumentReference movRef = FirebaseFirestore.instance.collection('movimientos').doc();
        batch.set(movRef, {
          'productoId': widget.codigoId,
          'productoNombre': _nombreCtrl.text.trim(),
          'tipo': 'INGRESO',
          'cantidad': double.parse(_cantidadCtrl.text),
          'unidad': _unidadMedida,
          'fecha': DateTime.now(),
          'fotoUrl': _fotoBase64,
        });

        await batch.commit();
        if (mounted) Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isNuevoProducto ? "Nuevo Insumo" : "Aumentar Stock")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: () => _showPickerOptions(),
                child: Container(
                  height: 150, width: 150,
                  decoration: BoxDecoration(
                    color: Colors.grey[200], borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: _fotoBase64 != null
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.memory(base64Decode(_fotoBase64!), fit: BoxFit.cover),
                  )
                      : const Icon(Icons.add_a_photo, size: 50, color: Colors.blue),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nombreCtrl, enabled: _isNuevoProducto,
                decoration: const InputDecoration(labelText: "Nombre del Insumo", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Obligatorio" : null,
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _categoria,
                decoration: const InputDecoration(labelText: "Categoría", border: OutlineInputBorder()),
                items: ['Carnes', 'Verduras', 'Abarrotes', 'Limpieza', 'Otros']
                    .map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                onChanged: _isNuevoProducto ? (val) => setState(() => _categoria = val!) : null,
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _cantidadCtrl, keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: "Cant.", border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? "Falta" : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      value: _unidadMedida,
                      decoration: const InputDecoration(labelText: "Unidad", border: OutlineInputBorder()),
                      items: ['Unidad', 'Kilos', 'Litros', 'Cajas', 'Sacos', 'Paquetes']
                          .map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                      onChanged: _isNuevoProducto ? (val) => setState(() => _unidadMedida = val!) : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity, height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _registrarTodo,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[900]),
                  child: _isSaving ? const CircularProgressIndicator() : const Text("GUARDAR", style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPickerOptions() {
    showModalBottomSheet(context: context, builder: (context) => SafeArea(
      child: Wrap(children: [
        ListTile(leading: const Icon(Icons.photo_library), title: const Text('Galería'), onTap: () { _pickImage(ImageSource.gallery); Navigator.pop(context); }),
        ListTile(leading: const Icon(Icons.camera_alt), title: const Text('Cámara'), onTap: () { _pickImage(ImageSource.camera); Navigator.pop(context); }),
      ]),
    ));
  }
}