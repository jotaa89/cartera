import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/presentation/dialogs/transferir_cliente_dialog.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/cliente_provider.dart';
import 'package:carteras/presentation/providers/estado_especial_provider.dart';
import 'package:carteras/presentation/providers/prestamo_provider.dart';
import 'package:carteras/presentation/widgets/empty_state_widget.dart';
import 'package:carteras/presentation/widgets/info_cliente_card.dart';
import 'package:carteras/presentation/widgets/prestamo_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DetalleClienteScreen extends StatefulWidget {
  final String clienteId;

  const DetalleClienteScreen({super.key, required this.clienteId});

  @override
  State<DetalleClienteScreen> createState() => _DetalleClienteScreenState();
}

class _DetalleClienteScreenState extends State<DetalleClienteScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final clienteProvider =
        Provider.of<ClienteProvider>(context, listen: false);
    final prestamoProvider =
        Provider.of<PrestamoProvider>(context, listen: false);
    final estadoProvider =
        Provider.of<EstadoEspecialProvider>(context, listen: false);

    await clienteProvider.loadClienteById(widget.clienteId);
    await prestamoProvider.loadPrestamosByCliente(widget.clienteId);
    await estadoProvider.loadEstadosPorCliente(widget.clienteId);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isAdmin = authProvider.currentUser?.rol == RolUsuario.admin;
    final isCobrador = authProvider.currentUser?.rol == RolUsuario.cobrador;
    final clienteProvider = Provider.of<ClienteProvider>(context);
    final prestamoProvider = Provider.of<PrestamoProvider>(context);
    final cliente = clienteProvider.selectedCliente;

    if (clienteProvider.isLoading && cliente == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (cliente == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle Cliente')),
        body: const Center(child: Text('Cliente no encontrado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle Cliente'),
        actions: [
          // BOTÓN DE TRANSFERENCIA (REASIGNACIÓN DE RUTA)
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.swap_horiz),
              tooltip: 'Transferir de Ruta',
              onPressed: () async {
                final result = await showDialog<bool>(
                  context: context,
                  builder: (context) => TransferirClienteDialog(
                    clienteId: cliente.id,
                    cobradorActualId: cliente.cobradorId,
                  ),
                );

                if (result == true && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Cliente transferido exitosamente')));
                  Navigator.pop(
                      context); // Salir porque ya no está en esta ruta (opcional)
                }
              },
            ),
          // BOTÓN DE EDICIÓN IMPLEMENTADO
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Editar Cliente',
              onPressed: () async {
                await Navigator.pushNamed(
                  context,
                  AppRoutes.crearCliente,
                  arguments: cliente, // Pasar cliente activa modo edición
                );
                if (context.mounted) {
                  _loadData(); // Recargar datos al volver
                }
              },
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InfoClienteCard(
                cliente: cliente,
                onTap: isAdmin
                    ? () async {
                        await Navigator.pushNamed(
                          context,
                          AppRoutes.crearCliente,
                          arguments: cliente,
                        );
                        if (mounted) _loadData();
                      }
                    : null,
              ),
              const SizedBox(height: 24),
              const Text(
                'Historial de Préstamos',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (prestamoProvider.isLoading)
                const Center(
                    child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                ))
              else if (prestamoProvider.prestamos.isEmpty)
                EmptyStateWidget(
                  message: 'Sin préstamos registrados',
                  icon: Icons.account_balance_wallet_outlined,
                  actionText: isAdmin ? 'Crear Primer Préstamo' : null,
                  onAction: isAdmin
                      ? () => Navigator.pushNamed(
                            context,
                            AppRoutes.crearPrestamo,
                            arguments: cliente.id,
                          )
                      : null,
                  mensaje: '',
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: prestamoProvider.prestamos.length,
                  itemBuilder: (context, index) {
                    final prestamo = prestamoProvider.prestamos[index];
                    return PrestamoCard(
                      prestamo: prestamo,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.detallePrestamo,
                        arguments: prestamo.id,
                      ),
                    );
                  },
                ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: (isAdmin || isCobrador)
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.crearPrestamo,
                  arguments: cliente.id,
                );
              },
              icon: const Icon(Icons.add_card),
              label: const Text('Nuevo Préstamo'),
            )
          : null,
    );
  }
}
