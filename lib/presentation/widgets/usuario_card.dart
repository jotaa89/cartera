// c:/Users/jemr1/Documents/carteras/lib/presentation/widgets/usuario_card.dart
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UsuarioCard extends StatelessWidget {
  final Usuario usuario;
  final Function(bool) onEstadoChanged;

  const UsuarioCard({
    super.key,
    required this.usuario,
    required this.onEstadoChanged,
  });

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: Icon(
          usuario.rol == RolUsuario.admin ? Icons.shield : Icons.person,
          color: Theme.of(context).primaryColor,
        ),
        title: Text(usuario.nombre),
        subtitle: Text(
          usuario.rol == RolUsuario.admin ? 'Administrador' : 'Cobrador',
        ),
        trailing: Switch(
          // No permitir desactivar el único admin o a sí mismo si es admin
          // TODO: Añadir lógica más robusta para evitar auto-desactivación
          activeColor: Theme.of(context).primaryColor,
          value: usuario.activo,
          onChanged: usuario.id == authProvider.currentUser?.id
              ? null // Deshabilitar si es el usuario actual
              : (nuevoEstado) async {
                  final error = await onEstadoChanged(nuevoEstado);
                  if (error != null && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(error),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },

          // TODO: Añadir lógica más robusta para evitar auto-desactivación
        ),
      ),
    );
  }
}
