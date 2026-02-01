import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/presentation/dialogs/confirmar_eliminacion_dialog.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/usuario_provider.dart';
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
      Provider.of<UsuarioProvider>(context, listen: false).loadUsuarios();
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
              ? Center(child: Text(usuarioProvider.error!))
              : ListView.builder(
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
                                  Switch(
                                    value: usuario.activo,
                                    onChanged: (nuevoValor) async {
                                      final error = await usuarioProvider
                                          .cambiarEstadoUsuario(
                                        usuario.id,
                                        nuevoValor,
                                        currentUser?.id ?? '',
                                      );

                                      if (mounted) {
                                        if (error != null) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(error),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        } else {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  'Usuario ${nuevoValor ? "activado" : "desactivado"}'),
                                            ),
                                          );
                                        }
                                      }
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () async {
                                      final confirmar = await showDialog<bool>(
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
                                          currentUser?.id ?? '',
                                        );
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
    );
  }
}
