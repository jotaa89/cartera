// c:/Users/jemr1/Documents/carteras/lib/presentation/screens/detalle_cliente_screen.dart
import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/models/estado_especial.dart';
import 'package:carteras/presentation/dialogs/seleccionar_estado_especial_dialog.dart';
import 'package:carteras/presentation/providers/cliente_provider.dart';
import 'package:carteras/presentation/providers/estado_especial_provider.dart';
import 'package:carteras/presentation/providers/prestamo_provider.dart';
import 'package:carteras/presentation/widgets/empty_state_widget.dart';
import 'package:carteras/presentation/widgets/estado_especial_card.dart';
import 'package:flutter/material.dart';
import 'package:carteras/presentation/widgets/prestamo_card.dart';
import 'package:provider/provider.dart';

class DetalleClienteScreen extends StatefulWidget {
  final String clienteId;
  const DetalleClienteScreen({super.key, required this.clienteId});

  @override
  State<DetalleClienteScreen> createState() => _DetalleClienteScreenState();
}

class _DetalleClienteScreenState extends State<DetalleClienteScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ClienteProvider>(context, listen: false)
          .loadClienteById(widget.clienteId);
      Provider.of<PrestamoProvider>(context, listen: false)
          .loadPrestamosByCliente(widget.clienteId);
      Provider.of<EstadoEspecialProvider>(context, listen: false)
          .loadEstadosPorCliente(widget.clienteId);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _abrirDialogoEstadoEspecial() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const SeleccionarEstadoEspecialDialog(),
    );

    if (result != null && mounted) {
      final estado = result['estado'] as TipoEstadoEspecial;
      final notas = result['notas'] as String;

      await Provider.of<EstadoEspecialProvider>(context, listen: false)
          .crearEstadoEspecial(
              widget.clienteId, estado, notas.isNotEmpty ? notas : null);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Estado especial guardado.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final clienteProvider = Provider.of<ClienteProvider>(context);
    final cliente = clienteProvider.selectedCliente;

    return Scaffold(
      appBar: AppBar(
        title: Text(cliente?.nombre ?? 'Detalle del Cliente'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: cliente == null
                ? null
                : () {
                    Navigator.of(context)
                        .pushNamed(AppRoutes.crearCliente, arguments: cliente);
                    // Navigator.of(context).pushNamed(AppRoutes.crearCliente, arguments: cliente);
                  },
          ),
        ],
      ),
      body: (clienteProvider.isLoading && cliente == null)
          ? const Center(child: CircularProgressIndicator())
          : cliente == null
              ? const Center(child: Text('Cliente no encontrado.'))
              : NestedScrollView(
                  headerSliverBuilder: (context, innerBoxIsScrolled) {
                    return [
                      SliverToBoxAdapter(
                          child: _InfoClienteCard(cliente: cliente)),
                      SliverPersistentHeader(
                        delegate: _SliverAppBarDelegate(
                          TabBar(
                            controller: _tabController,
                            tabs: const [
                              Tab(text: 'PRÉSTAMOS'),
                              Tab(text: 'REFERENCIAS'),
                              Tab(text: 'ESTADOS'),
                            ],
                          ),
                        ),
                        pinned: true,
                      ),
                    ];
                  },
                  body: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildPrestamosTab(),
                      _buildReferenciasTab(cliente),
                      _buildEstadosTab(cliente),
                    ],
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context)
              .pushNamed(AppRoutes.crearPrestamo, arguments: widget.clienteId);
        },
        label: const Text('Nuevo Préstamo'),
        icon: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomAppBar(
        child: TextButton.icon(
            onPressed: _abrirDialogoEstadoEspecial,
            icon: const Icon(Icons.warning_amber_rounded),
            label: const Text('Marcar Estado Especial')),
      ),
    );
  }

  Widget _buildPrestamosTab() {
    return Consumer<PrestamoProvider>(
      builder: (context, prestamoProvider, child) {
        if (prestamoProvider.isLoading)
          return const Center(child: CircularProgressIndicator());
        if (prestamoProvider.prestamos.isEmpty) {
          return EmptyStateWidget(
            message: 'Este cliente no tiene préstamos activos.',
            icon: Icons.receipt_long_outlined,
            actionText: 'Crear Nuevo Préstamo',
            onAction: () => Navigator.of(context).pushNamed(
                AppRoutes.crearPrestamo,
                arguments: widget.clienteId),
            mensaje: '',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(
              top: 8), // Changed from prestamosProvider to prestamoProvider
          itemCount: prestamoProvider.prestamos.length,
          itemBuilder: (context, index) {
            final prestamo = prestamoProvider.prestamos[index];
            return PrestamoCard(
              prestamo: prestamo,
              onTap: () => Navigator.of(context)
                  .pushNamed(AppRoutes.detallePrestamo, arguments: prestamo.id),
            );
          },
        );
      },
    );
  }

  Widget _buildReferenciasTab(Cliente cliente) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        if (cliente.nombreReferencia1?.isNotEmpty ?? false)
          ListTile(
              title: Text(cliente.nombreReferencia1 ?? 'Referencia 1'),
              subtitle: Text(cliente.telefonoReferencia1 ?? ''),
              leading: const Icon(Icons.person)),
        if (cliente.nombreReferencia2?.isNotEmpty ?? false)
          ListTile(
              title: Text(cliente.nombreReferencia2 ?? 'Referencia 2'),
              subtitle: Text(cliente.telefonoReferencia2 ?? ''),
              leading: const Icon(Icons.person)),
      ],
    );
  }

  Widget _buildEstadosTab(Cliente cliente) {
    return Consumer<EstadoEspecialProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (provider.estados.isEmpty) {
          return EmptyStateWidget(
            message: 'Este cliente no tiene estados especiales registrados.',
            icon: Icons.history_toggle_off,
            actionText: 'Marcar Estado',
            onAction: _abrirDialogoEstadoEspecial,
            mensaje: '',
          );
        }
        return RefreshIndicator(
          onRefresh: () => provider.loadEstadosPorCliente(widget.clienteId),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8),
            itemCount: provider.estados.length,
            itemBuilder: (context, index) {
              return EstadoEspecialCard(estado: provider.estados[index]);
            },
          ),
        );
      },
    );
  }
}

// Clase auxiliar para el SliverPersistentHeader con el TabBar
class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);
  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
        color: Theme.of(context).scaffoldBackgroundColor, child: _tabBar);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}

class _InfoClienteCard extends StatelessWidget {
  final Cliente cliente;
  const _InfoClienteCard({required this.cliente});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              cliente.nombre,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            _buildInfoRow(context, Icons.credit_card, 'Cédula', cliente.cedula),
            _buildInfoRow(context, Icons.phone, 'Teléfono', cliente.telefono),
            _buildInfoRow(
                context, Icons.location_on, 'Dirección', cliente.direccion),
            if (cliente.observaciones != null &&
                cliente.observaciones!.isNotEmpty)
              _buildInfoRow(
                  context, Icons.info_outline, 'Notas', cliente.observaciones),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
      BuildContext context, IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text('$label: ', style: Theme.of(context).textTheme.bodyMedium),
          Expanded(
              child: Text(value ?? 'N/A',
                  style: Theme.of(context).textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
