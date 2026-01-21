import 'package:carteras/core/constants/app_version.dart';
import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/core/services/isar_service.dart';
import 'package:carteras/core/services/version_service.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/cliente_provider.dart';
import 'package:carteras/presentation/providers/estado_especial_provider.dart';
import 'package:carteras/presentation/providers/dashboard_provider.dart';
import 'package:carteras/presentation/providers/prestamo_provider.dart';
import 'package:carteras/presentation/providers/reporte_provider.dart';
import 'package:carteras/presentation/providers/usuario_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  // Es buena práctica asegurarse de que los WidgetsFlutterBinding estén inicializados
  // antes de cualquier operación asíncrona en main.
  WidgetsFlutterBinding.ensureInitialized();

  // --- INICIO: Inicialización de Servicios Críticos ---
  // NOTA: Movimos Firebase e Isar al SplashScreen para evitar que la app
  // se quede pegada en el logo nativo si hay problemas de conexión.
  VersionService.setVersion(AppVersion.basica);
  // --- FIN: Inicialización de Servicios Críticos ---

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UsuarioProvider()),
        ChangeNotifierProvider(create: (_) => ClienteProvider()),
        ChangeNotifierProvider(create: (_) => PrestamoProvider()),
        ChangeNotifierProvider(create: (_) => EstadoEspecialProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => ReporteProvider()),
      ],
      child: MaterialApp(
        title: 'Carteras Colombia',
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
