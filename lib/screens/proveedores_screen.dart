import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProveedoresScreen extends StatefulWidget {
  const ProveedoresScreen({super.key});

  @override
  State<ProveedoresScreen> createState() => _ProveedoresScreenState();
}

class _ProveedoresScreenState extends State<ProveedoresScreen> {

  // FUNCIÓN CORREGIDA PARA MULTIPLATAFORMA
  Future<void> _hacerLlamada(String numero) async {
    if (numero.isEmpty) {
      _mostrarError("El proveedor no tiene un número registrado.");
      return;
    }

    // Limpiamos el número de espacios, guiones o paréntesis para evitar errores
    final String numeroLimpio = numero.replaceAll(RegExp(r'\s+|-|\(|\)'), '');

    final Uri launchUri = Uri(
      scheme: 'tel',
      path: numeroLimpio,
    );

    try {
      // Verificamos si el sistema puede manejar el esquema 'tel'
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri, mode: LaunchMode.externalApplication);
      } else {
        _mostrarError("No se pudo abrir el marcador telefónico.");
      }
    } catch (e) {
      debugPrint("Error al intentar llamar: $e");
      _mostrarError("Ocurrió un problema al intentar realizar la llamada.");
    }
  }

  void _mostrarError(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("Mis Proveedores", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.orange[800],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('proveedores').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Error al cargar datos"));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No hay proveedores en Firebase"));
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final prov = docs[index].data() as Map<String, dynamic>;
              final String nombre = prov['nombre'] ?? "Sin nombre";
              final String contacto = prov['contacto'] ?? "";
              final String tipo = prov['tipo'] ?? "General";
              final String desc = prov['descripcion'] ?? "Sin descripción.";

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 3,
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.orange.withOpacity(0.2),
                    child: const Icon(Icons.business, color: Colors.orange),
                  ),
                  title: Text(nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(tipo),
                  children: [
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildActionBtn(Icons.phone, "Llamar", Colors.green, () {
                            _hacerLlamada(contacto);
                          }),
                          _buildActionBtn(Icons.shopping_cart, "Hacer Pedido", Colors.orange[800]!, () {
                            _mostrarDialogoPedido(context, nombre);
                          }),
                          _buildActionBtn(Icons.info_outline, "Info", Colors.blue, () {
                            _mostrarInfoEmpresa(context, nombre, tipo, desc);
                          }),
                        ],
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

  Widget _buildActionBtn(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  void _mostrarInfoEmpresa(BuildContext context, String nombre, String tipo, String desc) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Categoría: $tipo", style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Text(desc),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Entendido")),
        ],
      ),
    );
  }

  void _mostrarDialogoPedido(BuildContext context, String proveedorNombre) {
    final pedidoCtrl = TextEditingController();
    String prioridad = "Normal";
    DateTime fechaSeleccionada = DateTime.now();
    final fechaController = TextEditingController(text: DateFormat('dd/MM/yyyy').format(DateTime.now()));

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Pedido para: $proveedorNombre", style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: pedidoCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(hintText: "¿Qué productos necesitas?", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: fechaController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "Fecha estimada de entrega",
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  onTap: prioridad == "Urgente" ? null : () async {
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 60)),
                    );
                    if (pickedDate != null) {
                      setDialogState(() {
                        fechaSeleccionada = pickedDate;
                        fechaController.text = DateFormat('dd/MM/yyyy').format(pickedDate);
                      });
                    }
                  },
                ),
                const SizedBox(height: 15),
                const Text("Prioridad:", style: TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    Radio(value: "Normal", groupValue: prioridad,
                        onChanged: (v) => setDialogState(() {
                          prioridad = v!;
                          fechaController.text = DateFormat('dd/MM/yyyy').format(fechaSeleccionada);
                        })
                    ),
                    const Text("Normal"),
                    const Spacer(),
                    Radio(value: "Urgente", groupValue: prioridad,
                        onChanged: (v) => setDialogState(() {
                          prioridad = v!;
                          fechaController.text = "¡PARA HOY MISMO!";
                        })
                    ),
                    const Text("Urgente 🚨", style: TextStyle(color: Colors.red)),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cerrar")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[800]),
              onPressed: () async {
                if (pedidoCtrl.text.isNotEmpty) {
                  await FirebaseFirestore.instance.collection('pedidos_proveedores').add({
                    'proveedor': proveedorNombre,
                    'detalle': pedidoCtrl.text,
                    'prioridad': prioridad,
                    'fechaEntrega': prioridad == "Urgente" ? DateTime.now() : fechaSeleccionada,
                    'fechaPedido': DateTime.now(),
                    'usuario': FirebaseAuth.instance.currentUser?.email ?? "Desconocido",
                    'estado': 'Pendiente'
                  });

                  if (context.mounted) {
                    Navigator.pop(context);
                    _confirmarEnvio(context);
                  }
                }
              },
              child: const Text("ENVIAR PEDIDO", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmarEnvio(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 20),
            Text("¡Pedido Registrado!", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text("Se ha guardado la solicitud en el sistema.", textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("Cerrar")),
          ],
        ),
      ),
    );
  }
}