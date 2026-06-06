import 'package:cloud_firestore/cloud_firestore.dart'; // IMPORTANTE: Agrega esta línea

class ProductoModel {
  final String id; // El código de barras
  final String nombre;
  final String categoria;
  final double cantidad;
  final String fotoUrl;
  final DateTime ultimaActualizacion;

  ProductoModel({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.cantidad,
    required this.fotoUrl,
    required this.ultimaActualizacion,
  });

  // Mapeo exacto con los nombres de Firestore que usas en el Formulario
  factory ProductoModel.fromMap(Map<String, dynamic> data) {
    return ProductoModel(
      id: data['id'] ?? '',
      nombre: data['nombre'] ?? '',
      categoria: data['categoria'] ?? 'Abarrotes',
      cantidad: (data['cantidad'] ?? 0).toDouble(),
      fotoUrl: data['fotoUrl'] ?? '',
      // Corrección del error de la imagen: manejo seguro de Timestamp
      ultimaActualizacion: data['ultima_actualizacion'] != null
          ? (data['ultima_actualizacion'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'categoria': categoria,
      'cantidad': cantidad,
      'fotoUrl': fotoUrl,
      'ultima_actualizacion': ultimaActualizacion,
    };
  }
}