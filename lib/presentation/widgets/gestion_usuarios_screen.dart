// c:/Users/jemr1/Documents/carteras/lib/presentation/screens/gestion_usuarios_screen.dart
import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/core/services/version_service.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/usuario_provider.dart';
import 'package:carteras/presentation/widgets/usuario_card.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UsuarioProvider>(context, listen: false).loadUsuarios();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Usuarios')),
      body: Column(
        children: [
          _buildInfoLimitesCard(),
          Expanded(
            child: Consumer<UsuarioProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.usuarios.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (provider.error != null) {
                  return Center(child: Text('Error: ${provider.error}'));
                }
                return RefreshIndicator(
                  onRefresh: () => provider.loadUsuarios(),
                  child: ListView.builder(
                    itemCount: provider.usuarios.length,
                    itemBuilder: (context, index) {
                      final usuario = provider.usuarios[index];
                      final authProvider =
                          Provider.of<AuthProvider>(context, listen: false);
                      return UsuarioCard(
                        usuario: usuario,
                        onEstadoChanged: (nuevoEstado) async {
                          final error = await provider.cambiarEstadoUsuario(
                              usuario.id,
                              nuevoEstado,
                              authProvider.currentUser!.id);
                          if (error != null && mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(error),
                                  backgroundColor: Colors.red),
                            );
                          }
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context)
              .pushNamed(AppRoutes.crearUsuario, arguments: null);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildInfoLimitesCard() {
    final limites = VersionService.getLimites();
    final version = VersionService.currentVersion.name;
    return Card(
      margin: const EdgeInsets.all(16),
      color: Theme.of(context).primaryColor.withOpacity(0.1),
      child: ListTile(
        leading: const Icon(Icons.info_outline),
        title: Text('Versión ${version.toUpperCase()}'),
        subtitle: Text(
            'Límites: ${limites.maxAdmins} Admins, ${limites.maxCobradores} Cobradores.'),
      ),
    );
  }
}
