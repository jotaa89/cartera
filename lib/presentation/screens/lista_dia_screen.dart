// c:/Users/jemr1/Documents/carteras/lib/presentation/screens/lista_dia_screen.dart
import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/prestamo_provider.dart';
import 'package:carteras/presentation/widgets/empty_state_widget.dart';
import 'package:carteras/presentation/widgets/prestamo_card.dart';
import 'package:carteras/presentation/widgets/sync_indicator.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ListaDiaScreen extends StatefulWidget {
  const ListaDiaScreen({super.key});

  @override
  State<ListaDiaScreen> createState() => _ListaDiaScreenState();
}

class _ListaDiaScreenState extends State<ListaDiaScreen> {
  DateTime _fechaSeleccionada = DateTime.now();
  String _selectedFilter = 'todos';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarPrestamos();
    });
  }

  void _cargarPrestamos() {
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      final cobradorId = user.rol == RolUsuario.admin ? null : user.id;
      Provider.of<PrestamoProvider>(context, listen: false)
          .loadPrestamosDelDia(cobradorId, _fechaSeleccionada, _selectedFilter);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prestamoState = Provider.of<PrestamoProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cobros del Día'),
        actions: [
          const SyncIndicator(),
          Consumer<PrestamoProvider>(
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
                tooltip: 'Actualizar préstamos desde la nube',
                onPressed: () {
                  final authProvider = context.read<AuthProvider>();
                  final usuario = authProvider.currentUser;
                  final targetCobradorId =
                      usuario?.rol == RolUsuario.cobrador ? usuario?.id : null;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content:
                            Text('Sincronizando préstamos desde la nube...')),
                  );
                  provider.descargarPrestamosDesdeNube(
                      cobradorId: targetCobradorId);
                },
              );
            },
          ),
        ],
        // TODO: Añadir selector de fecha si es necesario
      ),
      body: Column(
        children: [
          _buildFilterChips(),
          Expanded(
            child: Builder(
              builder: (context) {
                if (prestamoState.isLoading &&
                    prestamoState.prestamos.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (prestamoState.error != null) {
                  return Center(child: Text('Error: ${prestamoState.error}'));
                }

                if (prestamoState.prestamos.isEmpty) {
                  return EmptyStateWidget(
                    message: 'No hay préstamos para este filtro.',
                    icon: Icons.inbox,
                    mensaje: '',
                    onAction: () {},
                    actionText: '',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => _cargarPrestamos(),
                  child: ListView.builder(
                    itemCount: prestamoState.prestamos.length,
                    itemBuilder: (context, index) {
                      final prestamo = prestamoState.prestamos[index];
                      return PrestamoCard(
                        prestamo: prestamo,
                        onTap: () {
                          Navigator.of(context).pushNamed(
                              AppRoutes.detallePrestamo,
                              arguments: prestamo.id);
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
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
      child: Wrap(
        spacing: 8.0,
        children: <Widget>[
          FilterChip(
            label: const Text('Todos'),
            selected: _selectedFilter == 'todos',
            onSelected: (bool value) {
              if (value) _aplicarFiltro('todos');
            },
          ),
          FilterChip(
            label: const Text('Deben Hoy'),
            selected: _selectedFilter == 'deben_hoy',
            onSelected: (bool value) {
              if (value) _aplicarFiltro('deben_hoy');
            },
          ),
          FilterChip(
            label: const Text('En Mora'),
            selected: _selectedFilter == 'morosos',
            onSelected: (bool value) {
              if (value) _aplicarFiltro('morosos');
            },
          ),
          FilterChip(
            label: const Text('Pendientes'),
            selected: _selectedFilter == 'pendientes',
            onSelected: (bool value) {
              if (value) _aplicarFiltro('pendientes');
            },
          ),
        ],
      ),
    );
  }

  void _aplicarFiltro(String nuevoFiltro) {
    setState(() => _selectedFilter = nuevoFiltro);
    _cargarPrestamos();
  }
}
