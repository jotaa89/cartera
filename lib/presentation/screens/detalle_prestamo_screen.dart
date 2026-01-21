// c:\Users\jemr1\Documents\carteras\lib\presentation\screens\detalle_prestamo_screen.dart
import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/core/utils/formatters.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/presentation/providers/prestamo_provider.dart';
import 'package:carteras/presentation/widgets/estado_indicador.dart';
import 'package:carteras/presentation/widgets/tabla_pagos_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DetallePrestamoScreen extends StatefulWidget {
  final String prestamoId;
  const DetallePrestamoScreen({super.key, required this.prestamoId});

  @override
  State<DetallePrestamoScreen> createState() => _DetallePrestamoScreenState();
}

class _DetallePrestamoScreenState extends State<DetallePrestamoScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PrestamoProvider>(context, listen: false)
          .loadPrestamoById(widget.prestamoId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del Préstamo')),
      body: Consumer<PrestamoProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null) {
            return Center(child: Text(provider.error!));
          }
          final prestamo = provider.selectedPrestamo;
          if (prestamo == null) {
            return const Center(child: Text('Préstamo no encontrado'));
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tarjeta de Resumen
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(prestamo.codigo,
                                style: Theme.of(context).textTheme.titleLarge),
                            EstadoIndicador(
                              prestamo: prestamo,
                              estado: prestamo.estado,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                            'Cliente: ${prestamo.cliente.value?.nombre ?? "N/A"}',
                            style: const TextStyle(fontSize: 16)),
                        const Divider(),
                        _buildInfoRow('Capital:',
                            Formatters.formatMoney(prestamo.capital)),
                        _buildInfoRow('Saldo Pendiente:',
                            Formatters.formatMoney(prestamo.saldoPendiente),
                            isBold: true, color: Colors.red),
                        _buildInfoRow('Cuota Diaria:',
                            Formatters.formatMoney(prestamo.cuotaDiaria)),
                        _buildInfoRow('Vencimiento:',
                            Formatters.formatDate(prestamo.fechaVencimiento)),
                      ],
                    ),
                  ),
                ),

                // Botones de Acción
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.payment),
                          label: const Text('Abonar'),
                          onPressed:
                              prestamo.estado == EstadoPrestamo.completado
                                  ? null
                                  : () => Navigator.pushNamed(
                                      context, AppRoutes.registrarAbono,
                                      arguments: prestamo),
                        ),
                      ),
                    ],
                  ),
                ),

                // Historial de Pagos
                TablaPagosWidget(prestamoId: prestamo.id),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value,
      {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  color: color)),
        ],
      ),
    );
  }
}
