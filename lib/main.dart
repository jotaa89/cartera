import 'package:carteras/core/constants/app_version.dart';
import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/core/services/version_service.dart';
import 'package:carteras/data/repositories/cliente_repository.dart';
import 'package:carteras/data/repositories/prestamo_repository.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/cliente_provider.dart';
import 'package:carteras/presentation/providers/dashboard_provider.dart';
import 'package:carteras/presentation/providers/estado_especial_provider.dart';
import 'package:carteras/presentation/providers/prestamo_provider.dart';
import 'package:carteras/presentation/providers/reporte_provider.dart';
import 'package:carteras/presentation/providers/usuario_provider.dart';
import 'package:carteras/presentation/providers/sync_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  // Es buena práctica asegurarse de que los WidgetsFlutterBinding estén inicializados
  // antes de cualquier operación asíncrona en main.
  WidgetsFlutterBinding.ensureInitialized();

  // 🚨 DIAGNÓSTICO: Esto mostrará el error en pantalla en lugar de ponerse gris
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 10),
                const Text("ERROR CRÍTICO:",
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(details.exception.toString(),
                    style: const TextStyle(color: Colors.red, fontSize: 16)),
                const Divider(),
                Text("Stack Trace:\n${details.stack}",
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        ),
      ),
    );
  };

  // --- INICIO: Inicialización de Servicios Críticos ---
  // ✅ CORRECCIÓN: Inicializamos Firebase aquí para evitar el error "No Firebase App"
  // al cargar los Providers que dependen de Firestore (como AuthProvider).
  await Firebase.initializeApp();
  VersionService.setVersion(AppVersion.basica);
  await initializeDateFormatting('es_CO');
  // --- FIN: Inicialización de Servicios Críticos ---

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ClienteRepository>(create: (_) => ClienteRepository()),
        Provider<PrestamoRepository>(create: (_) => PrestamoRepository()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UsuarioProvider()),
        ChangeNotifierProvider(create: (_) => ClienteProvider()),
        ChangeNotifierProvider(create: (_) => PrestamoProvider()),
        ChangeNotifierProvider(create: (_) => EstadoEspecialProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => ReporteProvider()),
        ChangeNotifierProvider(create: (_) => SyncProvider()),
      ],
      child: MaterialApp(
        title: 'Carteras Colombia',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        initialRoute: AppRoutes.splash,
        routes: AppRouter.routes,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}
