import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/presentation/dialogs/confirmar_eliminacion_dialog.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/usuario_provider.dart';
import 'package:carteras/data/repositories/migrar_usuarios_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GestionUsuariosScreen extends StatefulWidget {
  const GestionUsuariosScreen({super.key});

  @override
  State<GestionUsuariosScreen> createState() => _GestionUsuariosScreenState();
}

class _GestionUsuariosScreenState extends State<GestionUsuariosScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar usuarios al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<UsuarioProvider>(context, listen: false);
      provider.loadUsuarios(); // Carga rápida local
      provider.syncUsuarios(); // Intenta descargar nuevos de la nube
    });
  }

  @override
  Widget build(BuildContext context) {
    final usuarioProvider = Provider.of<UsuarioProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUser = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Usuarios'),
        actions: [
          // Menú de acciones avanzadas ("Parte delicada")
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'migrar') {
                final confirmar = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('⚠️ Migración de Seguridad'),
                    content: const Text(
                        'Esta acción creará cuentas en la nube para los usuarios antiguos.\n\n'
                        'NOTA: Es posible que se cierre tu sesión actual al finalizar.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancelar')),
                      FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Iniciar Migración')),
                    ],
                  ),
                );

                if (confirmar == true && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Migrando usuarios...')));

                  final resultado = await MigradorUsuariosAuth.migrarTodos();

                  if (mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(resultado)));
                    usuarioProvider.loadUsuarios(); // Recargar lista
                  }
                }
              }
              if (value == 'subir') {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Subiendo usuarios a la nube...')));

                  final resultado = await usuarioProvider.subirUsuariosNube();

                  if (mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(resultado)));
                  }
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'migrar',
                child: Row(
                  children: [
                    Icon(Icons.security_update_warning, color: Colors.orange),
                    SizedBox(width: 8),
                    Text('Migrar Usuarios (Admin)'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'subir',
                child: Row(
                  children: [
                    Icon(Icons.cloud_upload, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Subir Locales a Nube'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).pushNamed(AppRoutes.crearUsuario).then((_) {
            // Recargar al volver
            usuarioProvider.loadUsuarios();
          });
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Usuario'),
      ),
      body: usuarioProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : usuarioProvider.error != null
              ? Center(
                  child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(usuarioProvider.error!, textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () => usuarioProvider.syncUsuarios(),
                      child: const Text('Reintentar'),
                    )
                  ],
                ))
              : RefreshIndicator(
                  onRefresh: () => usuarioProvider.syncUsuarios(),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: usuarioProvider.usuarios.length,
                    itemBuilder: (context, index) {
                      final usuario = usuarioProvider.usuarios[index];
                      final esMismoUsuario = usuario.id == currentUser?.id;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: usuario.activo
                                ? Theme.of(context).primaryColor
                                : Colors.grey,
                            child: Icon(
                              usuario.rol == RolUsuario.admin
                                  ? Icons.admin_panel_settings
                                  : Icons.person,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            usuario.nombre,
                            style: TextStyle(
                              decoration: usuario.activo
                                  ? null
                                  : TextDecoration.lineThrough,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${usuario.rol.name.toUpperCase()} • ${usuario.activo ? "Activo" : "Inactivo"}',
                          ),
                          trailing: esMismoUsuario
                              ? const Chip(label: Text('Tú'))
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.blue),
                                      onPressed: () {
                                        Navigator.of(context)
                                            .pushNamed(AppRoutes.crearUsuario,
                                                arguments: usuario)
                                            .then((_) {
                                          usuarioProvider.loadUsuarios();
                                        });
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                      onPressed: () async {
                                        final confirmar =
                                            await showDialog<bool>(
                                          context: context,
                                          builder: (context) =>
                                              ConfirmarEliminacionDialog(
                                            titulo: 'Eliminar Usuario',
                                            contenido:
                                                '¿Estás seguro de que deseas eliminar a ${usuario.nombre}? Esta acción borrará sus datos permanentemente.',
                                          ),
                                        );

                                        if (confirmar == true) {
                                          await usuarioProvider.eliminarUsuario(
                                              usuario.id,
                                              currentUser?.id ?? '');
                                          if (mounted) {
                                            usuarioProvider.loadUsuarios();
                                          }
                                        }
                                      },
                                    ),
                                  ],
                                ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
