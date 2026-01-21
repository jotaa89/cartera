// c:/Users/jemr1/Documents/carteras/lib/presentation/screens/configuracion_screen.dart
import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/core/services/version_service.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ConfiguracionScreen extends StatefulWidget {
  const ConfiguracionScreen({super.key});

  @override
  State<ConfiguracionScreen> createState() => _ConfiguracionScreenState();
}

class _ConfiguracionScreenState extends State<ConfiguracionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.currentUser?.rol != RolUsuario.admin) {
        // Si no es admin, lo saca de la pantalla
        if (Navigator.canPop(context)) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Acceso denegado. Solo para administradores.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    // Muestra un cuerpo vacío si el usuario no es admin,
    // mientras la redirección en initState hace su efecto.
    if (authProvider.currentUser?.rol != RolUsuario.admin) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
      ),
      body: ListView(
        children: [
          // --- Feedback Visual de Conectividad (Caso 6) ---
          Container(
            color: Colors.orange.shade50,
            child: const ListTile(
              leading: Icon(Icons.cloud_off, color: Colors.orange),
              title: Text('Modo Operativo: Local'),
              subtitle: Text('Los datos se guardan en este dispositivo.'),
            ),
          ),
          const Divider(height: 1),
          // ------------------------------------------------
          ListTile(
            leading: const Icon(Icons.dashboard, color: Colors.blue),
            title: const Text('Dashboard Global'),
            subtitle: const Text('Métricas en tiempo real de todas las rutas'),
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.dashboard),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.group),
            title: const Text('Gestión de Usuarios'),
            subtitle: const Text('Crear, editar y desactivar usuarios'),
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.gestionUsuarios),
          ),
          ListTile(
            leading: const Icon(Icons.cloud_upload),
            title: const Text('Respaldo y Restauración'),
            subtitle: const Text('Crear y restaurar copias de seguridad'),
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.backup),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Versión de la App'),
            subtitle: Text(VersionService.currentVersion.name),
          ),
        ],
      ),
    );
  }
}
