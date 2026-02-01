// c:\Users\jemr1\Documents\carteras\lib\presentation\screens\clientes_screen.dart
import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/cliente_provider.dart';
import 'package:carteras/presentation/providers/usuario_provider.dart';
import 'package:carteras/presentation/widgets/cliente_card.dart';
import 'package:carteras/presentation/widgets/empty_state_widget.dart';
import 'package:carteras/presentation/widgets/sync_indicator.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  String? _selectedCobradorId; // null = Todos (Solo para Admin)

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final clienteProvider =
          Provider.of<ClienteProvider>(context, listen: false);
      final usuarioProvider =
          Provider.of<UsuarioProvider>(context, listen: false);

      final usuario = authProvider.currentUser;
      if (usuario != null) {
        if (usuario.rol == RolUsuario.admin) {
          clienteProvider.loadClientes();
          usuarioProvider.loadUsuarios();
        } else {
          clienteProvider.loadClientesPorCobrador(usuario.id);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final esAdmin = authProvider.currentUser?.rol == RolUsuario.admin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clientes'),
        actions: [
          const SyncIndicator(),
          Consumer<ClienteProvider>(
            builder: (context, provider, child) {
              if (provider.estaDescargando) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                );
              }
              return IconButton(
                icon: const Icon(Icons.cloud_download_outlined),
                tooltip: 'Descargar datos de la nube',
                onPressed: () {
                  final cobradorId = esAdmin
                      ? _selectedCobradorId
                      : authProvider.currentUser?.id;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Descargando clientes...')),
                  );

                  provider.descargarClientesDesdeNube(cobradorId: cobradorId);
                },
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () async {
              final usuarioProvider =
                  Provider.of<UsuarioProvider>(context, listen: false);
              String label = 'Buscar cliente...';

              if (_selectedCobradorId != null) {
                final cobrador = usuarioProvider.usuarios.firstWhere(
                    (u) => u.id == _selectedCobradorId,
                    orElse: () => Usuario());
                if (cobrador.nombre.isNotEmpty) {
                  label = 'Buscar en cartera de ${cobrador.nombre}';
                }
              }

              await showSearch(
                  context: context,
                  delegate: ClienteSearchDelegate(searchLabel: label));

              // Al volver, limpiar el filtro de búsqueda para mostrar la lista completa del contexto actual
              if (context.mounted) {
                Provider.of<ClienteProvider>(context, listen: false)
                    .filterClientes('');
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (esAdmin) _buildFiltroCobrador(context),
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
                    message: 'No hay clientes registrados.',
                    icon: Icons.group_off,
                    actionText: 'Crear Nuevo Cliente',
                    onAction: () {
                      Navigator.pushNamed(context, AppRoutes.crearCliente);
                    },
                    mensaje: '',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    final authProvider =
                        Provider.of<AuthProvider>(context, listen: false);
                    final usuario = authProvider.currentUser;

                    if (usuario != null) {
                      if (usuario.rol == RolUsuario.admin) {
                        // Respetar filtro seleccionado al refrescar
                        if (_selectedCobradorId == null) {
                          await provider.loadClientes();
                        } else {
                          await provider
                              .loadClientesPorCobrador(_selectedCobradorId!);
                        }
                        // Refrescar lista de usuarios también
                        if (context.mounted) {
                          await Provider.of<UsuarioProvider>(context,
                                  listen: false)
                              .loadUsuarios();
                        }
                      } else {
                        await provider.loadClientesPorCobrador(usuario.id);
                      }
                    }
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: provider.clientes.length,
                    itemBuilder: (context, index) {
                      final cliente = provider.clientes[index];
                      return ClienteCard(
                        cliente: cliente,
                        onTap: () {
                          Navigator.pushNamed(context, AppRoutes.detalleCliente,
                              arguments: cliente.id);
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
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.crearCliente);
        },
      ),
    );
  }

  Widget _buildFiltroCobrador(BuildContext context) {
    final usuarioProvider = Provider.of<UsuarioProvider>(context);
    final clienteProvider =
        Provider.of<ClienteProvider>(context, listen: false);

    // Validación de seguridad: Asegurar que el cobrador seleccionado siga existiendo en la lista.
    // Si la lista de usuarios cambia y el ID seleccionado ya no está, volvemos a "Todos" visualmente para evitar crash.
    final existeSeleccion = _selectedCobradorId == null ||
        usuarioProvider.usuarios.any((u) => u.id == _selectedCobradorId);

    final valorDropdown = existeSeleccion ? _selectedCobradorId : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.grey[100],
      child: Row(
        children: [
          const Text('Ver cartera de:',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButton<String?>(
              isExpanded: true,
              value: valorDropdown,
              hint: const Text('Todos los clientes'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Todos (Global)'),
                ),
                ...usuarioProvider.usuarios
                    .map((u) => DropdownMenuItem<String?>(
                          value: u.id,
                          child: Text(u.nombre),
                        )),
              ],
              onChanged: (String? newValue) {
                setState(() => _selectedCobradorId = newValue);
                if (newValue == null) {
                  clienteProvider.loadClientes();
                } else {
                  clienteProvider.loadClientesPorCobrador(newValue);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ClienteSearchDelegate extends SearchDelegate<Cliente?> {
  final String searchLabel;

  ClienteSearchDelegate({this.searchLabel = 'Buscar cliente'});

  @override
  String? get searchFieldLabel => searchLabel;

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return buildSuggestions(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final provider = Provider.of<ClienteProvider>(context);
    // Eliminamos provider.filterClientes(query) para evitar el error de setState durante build.
    // Filtramos localmente usando la lista completa expuesta por el provider.

    final listaCompleta = provider.allClientes;
    final suggestions = query.isEmpty
        ? listaCompleta
        : listaCompleta.where((cliente) {
            final nombreMatch =
                cliente.nombre.toLowerCase().contains(query.toLowerCase());
            final cedulaMatch = cliente.cedula?.contains(query) ?? false;
            return nombreMatch || cedulaMatch;
          }).toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final cliente = suggestions[index];
        return ListTile(
          title: Text(cliente.nombre),
          subtitle: Text('CC: ${cliente.cedula ?? 'N/A'}'),
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.detalleCliente,
                arguments: cliente.id);
          },
        );
      },
    );
  }
}
