import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:inventarioproject/screens/buzon_screen.dart';

class MenuLateral extends StatelessWidget {
  const MenuLateral({super.key});

  // Diálogo para que el personal reporte faltantes críticos (Gas, Aceite, etc.)
  void _mostrarDialogoFaltante(BuildContext context) {
    final noteCtrl = TextEditingController();
    final user = FirebaseAuth.instance.currentUser;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.amber),
            SizedBox(width: 10),
            Text("Reportar Faltante"),
          ],
        ),
        content: TextField(
          controller: noteCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: "Ej: Se acabó el gas o falta aceite...",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar")
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[900]),
            onPressed: () async {
              if (noteCtrl.text.isNotEmpty) {
                await FirebaseFirestore.instance.collection('alertas_urgentes').add({
                  'mensaje': noteCtrl.text,
                  'usuario': user?.email ?? "Desconocido",
                  'fecha': DateTime.now(),
                  'leido': false
                });
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Aviso enviado al administrador")),
                  );
                }
              }
            },
            child: const Text("Enviar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Drawer(
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('usuarios').doc(user?.email).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          String nombreMostrar = "Usuario";
          String inicial = "U";
          bool esAdmin = false;

          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            String nombres = data['nombres'] ?? "";
            String apellidos = data['apellidos'] ?? "";

            if (nombres.isNotEmpty || apellidos.isNotEmpty) {
              nombreMostrar = "$nombres $apellidos".trim();
              inicial = nombres.isNotEmpty ? nombres[0].toUpperCase() : "U";
            }
            esAdmin = data['rol'] == 'admin';
          }

          return Column(
            children: [
              UserAccountsDrawerHeader(
                accountName: Text(nombreMostrar, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                accountEmail: Text(user?.email ?? ""),
                decoration: BoxDecoration(color: esAdmin ? Colors.indigo[900] : Colors.green[700]),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text(inicial, style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: esAdmin ? Colors.indigo : Colors.green)),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.home, color: Colors.green),
                        title: const Text("Principal"),
                        onTap: () => Navigator.pushNamed(context, '/home'),
                      ),

                      const Divider(),
                      const Padding(
                        padding: EdgeInsets.only(left: 16, top: 10, bottom: 5),
                        child: Text("GESTIÓN DE INSUMOS", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                      ),

                      ListTile(
                        leading: const Icon(Icons.qr_code_scanner, color: Colors.green),
                        title: const Text("Escanear Ingreso (QR)"),
                        onTap: () => Navigator.pushNamed(context, '/scanner'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.edit_note, color: Colors.green),
                        title: const Text("Ingreso Manual (Granel)"),
                        onTap: () => Navigator.pushNamed(context, '/ingreso_manual'),
                      ),

                      // --- SOLO PARA EL TRABAJADOR ---
                      if (!esAdmin) ...[
                        ListTile(
                          leading: const Icon(Icons.assignment_turned_in, color: Colors.orange),
                          title: const Text("Buzón de Salidas (Pedidos)"),
                          subtitle: const Text("Ver pedidos de cocina", style: TextStyle(fontSize: 11)),
                          onTap: () => Navigator.pushNamed(context, '/buzon_salidas'),
                        ),
                        ListTile(
                          leading: const Icon(Icons.assignment_late, color: Colors.amber),
                          title: const Text("Reportar Faltante"),
                          onTap: () => _mostrarDialogoFaltante(context),
                        ),
                      ],

                      ListTile(
                        leading: const Icon(Icons.delete_sweep, color: Colors.brown),
                        title: const Text("Registro de Mermas"),
                        onTap: () => Navigator.pushNamed(context, '/mermas'),
                      ),

                      const Divider(),
                      const Padding(
                        padding: EdgeInsets.only(left: 16, top: 10, bottom: 5),
                        child: Text("CONTROL Y ALERTAS", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                      ),

                      ListTile(
                        leading: const Icon(Icons.bar_chart, color: Colors.blue),
                        title: const Text("Reportes de Uso"),
                        onTap: () => Navigator.pushNamed(context, '/reportes'),
                      ),

                      // --- SOLO PARA EL ADMINISTRADOR ---
                      if (esAdmin) ...[
                        const Divider(),
                        const Padding(
                          padding: EdgeInsets.only(left: 16, top: 10, bottom: 5),
                          child: Text("ADMINISTRACIÓN", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        ListTile(
                          leading: const Icon(Icons.shopping_basket, color: Colors.red),
                          title: const Text("Generar Despacho (Carrito)"),
                          onTap: () => Navigator.pushNamed(context, '/salidas'),
                        ),
                        ListTile(
                          leading: const Icon(Icons.history, color: Colors.redAccent),
                          title: const Text("Historial de Salidas"),
                          onTap: () => Navigator.pushNamed(context, '/historial_salidas'),
                        ),
                        ListTile(
                          leading: const Icon(Icons.local_shipping, color: Colors.orange),
                          title: const Text("Gestión de Proveedores"),
                          onTap: () => Navigator.pushNamed(context, '/proveedores'),
                        ),
                        ListTile(
                          leading: const Icon(Icons.notification_important, color: Colors.amber),
                          title: const Text("Buzón de Urgencias"),
                          trailing: StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('alertas_urgentes')
                                .where('leido', isEqualTo: false)
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const SizedBox();
                              return Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                child: Text(
                                  '${snapshot.data!.docs.length}',
                                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              );
                            },
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const AdminBuzonScreen()),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text("Cerrar Sesión"),
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
                },
              ),
              const SizedBox(height: 10),
            ],
          );
        },
      ),
    );
  }
}