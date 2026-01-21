// c:\Users\jemr1\Documents\carteras\lib\core\router\app_router.dart

import 'package:carteras/presentation/screens/backup_screen.dart';
import 'package:carteras/presentation/screens/clientes_screen.dart';
import 'package:carteras/presentation/screens/configuracion_screen.dart';
import 'package:carteras/presentation/screens/crear_cliente_screen.dart';
import 'package:carteras/presentation/screens/crear_prestamo_screen.dart';
import 'package:carteras/presentation/screens/crear_usuario_screen.dart';
import 'package:carteras/presentation/screens/dashboard_screen.dart'; // <--- NUEVO IMPORT
import 'package:carteras/presentation/screens/detalle_cliente_screen.dart';
import 'package:carteras/presentation/screens/detalle_prestamo_screen.dart';
import 'package:carteras/presentation/screens/gestion_usuarios_screen.dart';
import 'package:carteras/presentation/screens/home_screen.dart';
import 'package:carteras/presentation/screens/lista_dia_screen.dart';
import 'package:carteras/presentation/screens/login_screen.dart';
import 'package:carteras/presentation/screens/registrar_abono_screen.dart';
import 'package:carteras/presentation/screens/renovacion_screen.dart';
import 'package:carteras/presentation/screens/reportes_screen.dart';
import 'package:carteras/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/models/prestamo.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String home = '/home';
  static const String listaDia = '/lista_dia';
  static const String clientes = '/clientes';
  static const String reportes = '/reportes';
  static const String configuracion = '/configuracion';
  static const String crearCliente = '/crear_cliente';
  static const String detalleCliente = '/detalle_cliente';
  static const String crearPrestamo = '/crear_prestamo';
  static const String detallePrestamo = '/detalle_prestamo';
  static const String registrarAbono = '/registrar_abono';
  static const String renovacion = '/renovacion';
  static const String gestionUsuarios = '/gestion_usuarios';
  static const String crearUsuario = '/crear_usuario';
  static const String backup = '/backup';
  static const String dashboard = '/dashboard'; // <--- NUEVA RUTA
}

class AppRouter {
  static Map<String, WidgetBuilder> routes = {
    AppRoutes.splash: (context) => const SplashScreen(),
    AppRoutes.login: (context) => const LoginScreen(),
    AppRoutes.home: (context) => const HomeScreen(),
    AppRoutes.listaDia: (context) => const ListaDiaScreen(),
    AppRoutes.clientes: (context) => const ClientesScreen(),
    AppRoutes.reportes: (context) => const ReportesScreen(),
    AppRoutes.configuracion: (context) => const ConfiguracionScreen(),
    AppRoutes.crearCliente: (context) => const CrearClienteScreen(),
    AppRoutes.crearPrestamo: (context) => const CrearPrestamoScreen(),
    AppRoutes.gestionUsuarios: (context) => const GestionUsuariosScreen(),
    AppRoutes.crearUsuario: (context) => const CrearUsuarioScreen(),
    AppRoutes.backup: (context) => const BackupScreen(),
    AppRoutes.dashboard: (context) => const DashboardScreen(), // <--- REGISTRO
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == AppRoutes.detalleCliente) {
      final args = settings.arguments;
      if (args is String) {
        return MaterialPageRoute(
          builder: (_) => DetalleClienteScreen(clienteId: args),
        );
      } else if (args is Cliente) {
        // Soporte legacy por si se pasa el objeto entero
        return MaterialPageRoute(
          builder: (_) => DetalleClienteScreen(clienteId: args.id),
        );
      }
    }

    if (settings.name == AppRoutes.detallePrestamo) {
      final args = settings.arguments as String;
      return MaterialPageRoute(
        builder: (_) => DetallePrestamoScreen(prestamoId: args),
      );
    }

    if (settings.name == AppRoutes.registrarAbono) {
      final args = settings.arguments as Prestamo;
      return MaterialPageRoute(
        builder: (_) =>
            RegistrarAbonoScreen(prestamo: args, prestamoId: args.id),
      );
    }

    if (settings.name == AppRoutes.renovacion) {
      final args = settings.arguments as Prestamo;
      return MaterialPageRoute(
        builder: (_) => RenovacionScreen(prestamo: args),
      );
    }

    return null;
  }
}
