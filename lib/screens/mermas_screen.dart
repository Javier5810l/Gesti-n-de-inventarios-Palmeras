import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class MermasScreen extends StatefulWidget {
  const MermasScreen({super.key});

  @override
  State<MermasScreen> createState() => _MermasScreenState();
}

class _MermasScreenState extends State<MermasScreen> {
  String? _idProd;
  String? _nombreProd;
  final _cantCtrl = TextEditingController();
  final _motivoCtrl = TextEditingController();
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("Registro de Mermas", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.brown[700],
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
            ),
            child: Column(
              children: [
                Icon(Icons.delete_sweep_rounded, size: 50, color: Colors.brown[700]),
                const SizedBox(height: 20),
                Text("Reportar Desperdicio", style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
                const Text("Registra pérdidas para ajustar el stock real", style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 30),

                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('productos').orderBy('nombre').snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const LinearProgressIndicator();
                    return DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: "Producto malogrado",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: snapshot.data!.docs.map((p) {
                        final data = p.data() as Map<String, dynamic>;
                        return DropdownMenuItem(
                          value: p.id,
                          child: Text(data['nombre']),
                          onTap: () => _nombreProd = data['nombre'],
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _idProd = val),
                    );
                  },
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _cantCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Cantidad perdida",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.remove_circle_outline),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _motivoCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: "Motivo (Opcional)",
                    hintText: "Ej: Se pudrió o llegó roto",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 35),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.brown[700],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _isSaving ? null : _registrarMerma,
                    child: _isSaving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("REGISTRAR PÉRDIDA", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _registrarMerma() async {
    if (_idProd == null || _cantCtrl.text.isEmpty) return;
    setState(() => _isSaving = true);
    try {
      double cant = double.parse(_cantCtrl.text);
      WriteBatch batch = FirebaseFirestore.instance.batch();

      batch.update(FirebaseFirestore.instance.collection('productos').doc(_idProd),
          {'cantidad': FieldValue.increment(-cant)});

      batch.set(FirebaseFirestore.instance.collection('movimientos').doc(), {
        'tipo': 'MERMA',
        'productoNombre': _nombreProd,
        'cantidad': cant,
        'motivo': _motivoCtrl.text,
        'fecha': DateTime.now(),
        'usuario': FirebaseAuth.instance.currentUser?.email ?? "Desconocido"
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