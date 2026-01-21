// c:/Users/jemr1/Documents/carteras/lib/presentation/screens/clientes_screen.dart
import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/cliente_provider.dart';
import 'package:carteras/presentation/widgets/cliente_card.dart';
import 'package:carteras/presentation/widgets/empty_state_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user =
          Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (user != null) {
        Provider.of<ClienteProvider>(context, listen: false)
            .loadClientesPorCobrador(user.id);
      }
    });

    _searchController.addListener(() {
      Provider.of<ClienteProvider>(context, listen: false)
          .filterClientes(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Clientes'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Buscar por nombre o cédula',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: Consumer<ClienteProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.clientes.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (provider.error != null) {
                  return Center(child: Text('Error: ${provider.error}'));
                }
                if (provider.clientes.isEmpty) {
                  return EmptyStateWidget(
                    message: 'Aún no tienes clientes registrados.',
                    icon: Icons.people_outline,
                    actionText: 'Crear Primer Cliente',
                    onAction: () {
                      Navigator.of(context).pushNamed(AppRoutes.crearCliente);
                    },
                    mensaje: '',
                  );
                }
                return ListView.builder(
                  itemCount: provider.clientes.length,
                  itemBuilder: (context, index) {
                    final cliente = provider.clientes[index];
                    return ClienteCard(
                      cliente: cliente,
                      onTap: () {
                        Navigator.of(context).pushNamed(
                            AppRoutes.detalleCliente,
                            arguments: cliente.id);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed(AppRoutes.crearCliente);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
