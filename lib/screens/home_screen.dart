import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../views/widgets/menu_lateral.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 900;
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text("PalmerApp 2026", style: GoogleFonts.lobster(fontSize: 24)),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
      ),
      drawer: const MenuLateral(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeHeader(user?.displayName ?? "Trabajador"),
            const SizedBox(height: 30),

            // Fila de Tarjetas Interactivas
            Wrap(
              spacing: 20,
              runSpacing: 20,
              children: [
                // Botón Insumos en Stock
                _buildCountCard(
                    "Insumos en Stock",
                    "productos",
                    Icons.inventory_2,
                    Colors.blue,
                        () => Navigator.pushNamed(context, '/stock')
                ),

                // Botón Alertas Críticas (Filtrado automático)
                _buildAlertCard(
                    "Alertas Críticas",
                    Icons.warning_amber_rounded,
                    Colors.red,
                        () => Navigator.pushNamed(context, '/alertas')
                ),

                // Botón Movimientos (Historial completo)
                _buildCountCard(
                    "Movimientos Hoy",
                    "movimientos",
                    Icons.history,
                    Colors.green,
                        () => Navigator.pushNamed(context, '/movimientos')
                ),
              ],
            ),

            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Movimientos Recientes", style: GoogleFonts.lato(fontSize: 20, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/movimientos'),
                  child: const Text("Ver todos"),
                )
              ],
            ),
            const SizedBox(height: 15),

            _buildRecentMovements(),
          ],
        ),
      ),
      floatingActionButton: !isDesktop
          ? FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/scanner'),
        backgroundColor: Colors.green[800],
        icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
        label: const Text("Escanear", style: TextStyle(color: Colors.white)),
      )
          : null,
    );
  }

  // Widget para contar documentos generales (Stock y Movimientos)
  Widget _buildCountCard(String title, String collection, IconData icon, Color color, VoidCallback onTap) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection(collection).snapshots(),
      builder: (context, snapshot) {
        String valor = "...";
        if (snapshot.hasData) valor = snapshot.data!.docs.length.toString();
        return _buildSummaryCard(title, valor, icon, color, onTap);
      },
    );
  }

  // Widget específico para contar alertas (Insumos <= 5)
  Widget _buildAlertCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('productos')
          .where('cantidad', isLessThanOrEqualTo: 5)
          .snapshots(),
      builder: (context, snapshot) {
        String valor = "0";
        if (snapshot.hasData) valor = snapshot.data!.docs.length.toString();
        return _buildSummaryCard(title, valor, icon, color, onTap);
      },
    );
  }

  // Estructura visual de la Tarjeta/Botón
  Widget _buildSummaryCard(String title, String value, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 160, // Ajustado para que quepan mejor en Wrap
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 40),
            const SizedBox(height: 10),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("¡Hola, $name!", style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const Text("Bienvenido al panel de control de Restaurante Palmeras.", style: TextStyle(color: Colors.grey, fontSize: 16)),
      ],
    );
  }

  Widget _buildRecentMovements() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('movimientos')
          .orderBy('fecha', descending: true)
          .limit(10)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Text("Error al cargar movimientos");
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Text("No hay movimientos registrados.");

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            final mov = docs[index].data() as Map<String, dynamic>;
            final DateTime fecha = (mov['fecha'] as Timestamp).toDate();

            return ListTile(
              leading: CircleAvatar(
                backgroundColor: mov['tipo'] == 'INGRESO' ? Colors.green : Colors.red,
                child: Icon(mov['tipo'] == 'INGRESO' ? Icons.add : Icons.remove, color: Colors.white, size: 20),
              ),
              title: Text(mov['productoNombre'] ?? "Insumo"),
              subtitle: Text("${fecha.day}/${fecha.month}/${fecha.year} - ${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}"),
              trailing: Text(
                "${mov['tipo'] == 'INGRESO' ? '+' : '-'}${mov['cantidad']}",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: mov['tipo'] == 'INGRESO' ? Colors.green : Colors.red
                ),
              ),
            );
          },
        );
      },
    );
  }
}