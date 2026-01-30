// c:/Users/jemr1/Documents/carteras/lib/presentation/screens/configuracion_screen.dart
import 'dart:io';
import 'package:carteras/core/constants/app_version.dart';
import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/core/services/isar_service.dart';
import 'package:carteras/core/services/version_service.dart';
import 'package:carteras/core/utils/datos_prueba.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/sync_provider.dart';
import 'package:carteras/presentation/widgets/sync_indicator.dart';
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

    if (authProvider.currentUser?.rol != RolUsuario.admin) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        actions: const [
          SyncIndicator(),
        ],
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
          _buildSectionHeader('Administración'),
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: const Text('Gestión de Usuarios'),
            subtitle: const Text('Crear y administrar cobradores'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.gestionUsuarios);
            },
          ),
          ListTile(
            leading: const Icon(Icons.dashboard, color: Colors.blue),
            title: const Text('Dashboard Global'),
            subtitle: const Text('Métricas en tiempo real de todas las rutas'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.dashboard),
          ),
          const Divider(),
          _buildSectionHeader('Datos y Sincronización'),
          // Botón de Sincronización Manual
          Consumer<SyncProvider>(
            builder: (context, syncProvider, child) {
              return ListTile(
                leading: syncProvider.isSyncing
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.cloud_sync, color: Colors.blue),
                title: const Text('Sincronizar Datos'),
                subtitle: syncProvider.error != null
                    ? Text(
                        'Error: ${syncProvider.error}',
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      )
                    : (syncProvider.isSyncing
                        ? const Text('Sincronizando...')
                        : const Text('Forzar sincronización con la nube')),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: syncProvider.isSyncing
                    ? null
                    : () async {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Iniciando sincronización...'),
                            duration: Duration(seconds: 1),
                          ),
                        );

                        await syncProvider.syncManual();
                        if (context.mounted) {
                          if (syncProvider.error != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(syncProvider.error!),
                                backgroundColor: Colors.red,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    '✅ Sincronización completada exitosamente'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        }
                      },
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('Copias de Seguridad'),
            subtitle: const Text('Crear o restaurar backup local'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.backup);
            },
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.warning, color: Colors.orange),
            title: Text(
              'Zona de Peligro',
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.cloud_upload, color: Colors.blue),
            title: const Text('Generar Clientes de Prueba'),
            subtitle: const Text('Crea 20 clientes con datos aleatorios'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _cargarDatosPrueba,
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Limpiar Base de Datos Local'),
            subtitle: const Text('⚠️ Elimina TODOS los datos locales'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _limpiarBaseDatos,
          ),
          const Divider(),
          _buildSectionHeader('Información'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Versión de la App'),
            subtitle: Text(
                'Versión: ${VersionService.currentVersion.name.toUpperCase()}'),
          ),
        ],
      ),
    );
  }

  Future<void> _cargarDatosPrueba() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generar Clientes de Prueba'),
        content: const Text(
          '¿Cuántos clientes deseas generar?\n\n'
          'Se crearán con:\n'
          '• Datos aleatorios del titular\n'
          '• Al menos 1 referencia\n'
          '• Sin fotos (puedes agregarlas después)\n'
          '• Algunos con codeudor (30%)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Generar 20 clientes'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    // Mostrar loading
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Generando clientes...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      // Obtener el ID del cobrador actual
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final cobradorId = authProvider.currentUser?.id ?? '';

      if (cobradorId.isEmpty) {
        throw Exception('No hay usuario logueado');
      }

      // Generar clientes
      final creados = await DatosPrueba.generarClientes(
        cobradorId: cobradorId,
        cantidad: 20,
      );

      if (mounted) {
        Navigator.pop(context); // Cerrar loading

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ $creados clientes generados exitosamente'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Cerrar loading

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _limpiarBaseDatos() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('⚠️ Advertencia'),
          ],
        ),
        content: const Text(
          'Esto eliminará TODOS los datos locales:\n\n'
          '• Clientes\n'
          '• Préstamos\n'
          '• Pagos\n'
          '• Configuraciones\n\n'
          'Los datos en la nube NO se afectarán.\n\n'
          'La app se cerrará y deberás volver a abrirla.\n\n'
          '¿Estás seguro?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí, eliminar todo'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await IsarService.instance.limpiarBaseDatos();

      // Cerrar la app (el usuario debe reabrirla)
      exit(0);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.grey,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
