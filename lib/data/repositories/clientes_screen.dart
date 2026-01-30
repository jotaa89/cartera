import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/core/utils/debouncer.dart';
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
  // Debouncer de 500ms para evitar filtrados excesivos al escribir
  final _debouncer = Debouncer(milliseconds: 500);
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Cargar clientes al iniciar la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final clienteProvider =
          Provider.of<ClienteProvider>(context, listen: false);

      if (auth.currentUser != null) {
        // Cargar clientes del cobrador actual (o todos si es admin, según lógica del provider)
        clienteProvider.loadClientesPorCobrador(auth.currentUser!.id);
      }
    });
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debouncer.run(() {
      // Ejecutar el filtro en el provider después del tiempo de espera
      Provider.of<ClienteProvider>(context, listen: false)
          .filterClientes(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final clienteProvider = Provider.of<ClienteProvider>(context);
    // Asumimos que 'clientes' contiene la lista actual (filtrada o completa)
    final clientes = clienteProvider.clientes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clientes'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Buscar cliente',
                hintText: 'Nombre, cédula o código',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                          setState(() {}); // Actualizar icono X
                        },
                      )
                    : null,
              ),
              onChanged: (val) {
                setState(() {}); // Actualizar icono X
                _onSearchChanged(val);
              },
            ),
          ),
          Expanded(
            child: clienteProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : clientes.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.people_outline,
                        message: _searchController.text.isEmpty
                            ? 'No tienes clientes asignados'
                            : 'No se encontraron resultados',
                        actionText: 'Crear Nuevo Cliente',
                        onAction: () => Navigator.pushNamed(
                            context, AppRoutes.crearCliente),
                        mensaje: '',
                      )
                    : ListView.builder(
                        itemCount: clientes.length,
                        padding: const EdgeInsets.only(bottom: 80),
                        itemBuilder: (context, index) {
                          final cliente = clientes[index];
                          return ClienteCard(
                            cliente: cliente,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.detalleCliente,
                                arguments: cliente.id,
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
          Navigator.pushNamed(context, AppRoutes.crearCliente);
        },
        child: const Icon(Icons.person_add),
      ),
    );
  }
}
