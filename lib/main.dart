import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Pantallas principales
import 'screens/login_screen.dart';
import 'screens/registro_screen.dart';
import 'screens/movimientos_screen.dart';
import 'screens/home_screen.dart';
import 'screens/forgot_password.dart';
import 'screens/scanner_screen.dart';
import 'screens/producto_form_screen.dart';
import 'screens/stock_screen.dart';
import 'screens/alertas_screen.dart';
import 'screens/reportes_screen.dart';
import 'screens/salidas_screen.dart'; // Tu nueva pantalla de Carrito
import 'screens/proveedores_screen.dart';
import 'screens/ingresosM_screen.dart';
import 'screens/mermas_screen.dart';
import 'screens/reportFaltantes_screen.dart';
import 'screens/buzon_screen.dart';

// --- NUEVOS IMPORTES PARA EL SISTEMA DE DESPACHO ---
import 'screens/buzon_salidas_screen.dart';
import 'screens/historial_salidas_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const PalmerApp());
}

class PalmerApp extends StatelessWidget {
  const PalmerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PalmerApp 2026',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegistroScreen(),
        '/forgot': (context) => const ForgotPasswordScreen(),
        '/home': (context) => const HomeScreen(),
        '/scanner': (context) => const ScannerScreen(),
        '/movimientos': (context) => const MovimientosScreen(),
        '/stock': (context) => const StockScreen(),
        '/alertas': (context) => const AlertasScreen(),
        '/reportes': (context) => const ReportesScreen(),
        '/salidas': (context) => const SalidasScreen(),
        '/proveedores': (context) => const ProveedoresScreen(),
        '/ingreso_manual': (context) => const IngresosMScreen(),
        '/mermas': (context) => const MermasScreen(),
        '/reportFaltantes': (context) => const ReportFaltantesScreen(),
        '/buzon_salidas': (context) => const BuzonSalidasScreen(),
        '/historial_salidas': (context) => const HistorialSalidasScreen(),

        '/producto_form': (context) {
          final String codigoScaneado = ModalRoute.of(context)!.settings.arguments as String;
          return ProductoFormScreen(codigoId: codigoScaneado);
        },
      },
    );
  }
}