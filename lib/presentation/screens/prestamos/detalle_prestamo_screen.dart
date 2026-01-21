// c:\Users\jemr1\Documents\carteras\lib\ui\screens\prestamos\detalle_prestamo_screen.dart
import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/presentation/providers/prestamo_provider.dart';
import 'package:carteras/presentation/widgets/resumen_prestamo_card.dart';
import 'package:carteras/presentation/widgets/tabla_pagos_widget.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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
    // ignore: unused_local_variable
    final moneyFormat =
        NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);

    return Consumer<PrestamoProvider>(
      builder: (context, prestamoProvider, child) {
        final prestamo = prestamoProvider.selectedPrestamo;

        if (prestamoProvider.isLoading && prestamo == null) {
          return Scaffold(
              appBar: AppBar(),
              body: const Center(child: CircularProgressIndicator()));
        }

        if (prestamo == null) {
          return Scaffold(
              appBar: AppBar(),
              body: const Center(child: Text('Préstamo no encontrado.')));
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Detalle Préstamo ${prestamo.codigo}'),
          ),
          body: ListView(
            children: [
              ResumenPrestamoCard(prestamo: prestamo),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Wrap(
                  spacing: 8.0,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pushNamed(
                            AppRoutes.registrarAbono,
                            arguments: prestamo);
                      },
                      icon: const Icon(Icons.payment),
                      label: const Text('Registrar Abono'),
                    ),
                    if (prestamo.saldoPendiente > 0)
                      FilledButton.tonalIcon(
                        onPressed: () {
                          Navigator.of(context).pushNamed(AppRoutes.renovacion,
                              arguments: prestamo);
                        },
                        icon: const Icon(Icons.sync),
                        label: const Text('Renovar Préstamo'),
                      ),
                  ],
                ),
              ),
              TablaPagosWidget(prestamoId: prestamo.id),
            ],
          ),
        );
      },
    );
  }
}
