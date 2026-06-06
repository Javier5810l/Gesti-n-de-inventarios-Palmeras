import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  bool _isScanCompleted = false;

  void _processarEscaneo(String code) async {
    if (_isScanCompleted) return;
    setState(() => _isScanCompleted = true);

    final String barcode = code.trim();

    try {
      // Buscamos directamente por ID de documento (más rápido)
      var doc = await FirebaseFirestore.instance
          .collection('productos')
          .doc(barcode)
          .get();

      if (mounted) {
        // En ambos casos (exista o no), vamos al formulario enviando el código
        Navigator.pushReplacementNamed(context, '/producto_form', arguments: barcode);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error al escanear")));
      setState(() => _isScanCompleted = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Escanear Mercadería"), backgroundColor: Colors.green[700]),
      body: MobileScanner(
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
            _processarEscaneo(barcodes.first.rawValue!);
          }
        },
      ),
    );
  }
}