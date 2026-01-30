import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/data/repositories/prestamo_repository.dart';
import 'package:carteras/presentation/widgets/boton_grande.dart';
import 'package:carteras/presentation/widgets/info_cliente_card.dart';
import 'package:carteras/presentation/widgets/resumen_prestamo_card.dart';
import 'package:carteras/presentation/widgets/tabla_pagos_widget.dart';
import 'package:carteras/presentation/widgets/sync_indicator.dart';
import 'package:carteras/presentation/providers/sync_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DetallePrestamoScreen extends StatefulWidget {
  final String prestamoId;

  const DetallePrestamoScreen({super.key, required this.prestamoId});

  @override
  State<DetallePrestamoScreen> createState() => _DetallePrestamoScreenState();
}

class _DetallePrestamoScreenState extends State<DetallePrestamoScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Prestamo? _prestamo;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _cargarPrestamo();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _cargarPrestamo() async {
    setState(() => _isLoading = true);
    try {
      final repo = Provider.of<PrestamoRepository>(context, listen: false);
      final prestamo = await repo.getPrestamoById(widget.prestamoId);

      if (mounted) {
        setState(() {
          _prestamo = prestamo;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar préstamo: $e')),
        );
      }
    }
  }

  Future<void> _onRefresh() async {
    final syncProvider = Provider.of<SyncProvider>(context, listen: false);
    try {
      // Intentar sincronizar con la nube para traer cambios de otros dispositivos
      await syncProvider.syncManual();

      if (mounted) {
        if (syncProvider.error == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Sincronizado correctamente.'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error de sincronización: ${syncProvider.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error de sincronización manual: $e');
    }
    await _cargarPrestamo(); // Recargar siempre al final
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_prestamo == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle Préstamo')),
        body: const Center(child: Text('Préstamo no encontrado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Préstamo ${_prestamo!.codigo}'),
        actions: [
          SyncIndicator(
            onSyncComplete: () {
              _cargarPrestamo();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('✅ Datos recargados correctamente'),
                      backgroundColor: Colors.green),
                );
              }
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Resumen'),
            Tab(text: 'Historial'),
            Tab(text: 'Cliente'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildResumenTab(),
          _buildHistorialTab(),
          _buildClienteTab(),
        ],
      ),
    );
  }

  Widget _buildResumenTab() {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ResumenPrestamoCard(prestamo: _prestamo!),
            const SizedBox(height: 20),
            if (_prestamo!.saldoPendiente > 0) ...[
              BotonGrande(
                text: 'Registrar Pago',
                icon: Icons.payment,
                onPressed: () async {
                  final result = await Navigator.pushNamed(
                    context,
                    AppRoutes.registrarAbono,
                    arguments: _prestamo!.id,
                  );
                  if (result == true) {
                    _cargarPrestamo();
                  }
                },
              ),
              const SizedBox(height: 16),
              BotonGrande(
                text: 'Renovar Préstamo',
                icon: Icons.autorenew,
                backgroundColor: Colors.orange,
                onPressed: () async {
                  await Navigator.pushNamed(
                    context,
                    AppRoutes.renovacion,
                    arguments: _prestamo!.id,
                  );
                  _cargarPrestamo();
                },
              ),
            ] else
              const Card(
                color: Colors.green,
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        'Préstamo Completado',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorialTab() {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Comportamiento de Pago (31 días)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TablaPagosWidget(prestamoId: _prestamo!.id),
          ],
        ),
      ),
    );
  }

  Widget _buildClienteTab() {
    final cliente = _prestamo!.cliente.value;
    if (cliente == null) {
      return RefreshIndicator(
        onRefresh: _onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Text('Información del cliente no disponible'),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: InfoClienteCard(
          cliente: cliente,
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRoutes.detalleCliente,
              arguments: cliente.id,
            );
          },
        ),
      ),
    );
  }
}
