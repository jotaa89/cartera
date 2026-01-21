// c:/Users/jemr1/Documents/carteras/lib/presentation/widgets/tabla_pagos_widget.dart
import 'package:carteras/data/models/pago.dart';
import 'package:carteras/data/repositories/pago_repository.dart';
import 'package:carteras/presentation/widgets/empty_state_widget.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TablaPagosWidget extends StatefulWidget {
  final String prestamoId;
  const TablaPagosWidget({super.key, required this.prestamoId});

  @override
  State<TablaPagosWidget> createState() => _TablaPagosWidgetState();
}

class _TablaPagosWidgetState extends State<TablaPagosWidget> {
  late Future<Map<DateTime, Pago?>> _historialFuture;
  final PagoRepository _pagoRepository = PagoRepository();
  @override
  void initState() {
    super.initState();
    _historialFuture =
        _pagoRepository.obtenerHistorial31Dias(widget.prestamoId);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Historial de Pagos (Últimos 31 días)',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          FutureBuilder<Map<DateTime, Pago?>>(
            future: _historialFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return EmptyStateWidget(
                  message: 'No hay historial para mostrar.',
                  icon: Icons.history,
                  mensaje: '',
                  onAction: () {},
                  actionText: '',
                );
              }

              final historial = snapshot.data!;
              final diasOrdenados = historial.keys.toList()..sort();

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                itemCount: diasOrdenados.length,
                itemBuilder: (context, index) {
                  final dia = diasOrdenados[index];
                  final pago = historial[dia];
                  return _buildCeldaDia(dia, pago);
                },
              );
            },
          ),
          const SizedBox(height: 16),
          _buildLeyenda(),
        ],
      ),
    );
  }

  Widget _buildCeldaDia(DateTime dia, Pago? pago) {
    Color color;
    IconData? icon;

    final hoy = DateTime.now();
    final esHoy =
        dia.year == hoy.year && dia.month == hoy.month && dia.day == hoy.day;

    if (pago != null) {
      color = Colors.green.shade100;
      icon = Icons.check;
    } else if (dia.isBefore(hoy) && !esHoy) {
      color = Colors.red.shade100;
      icon = Icons.close;
    } else if (esHoy) {
      color = Colors.amber.shade100;
    } else {
      color = Colors.grey.shade200;
    }

    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border:
            esHoy ? Border.all(color: Colors.amber.shade800, width: 2) : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(DateFormat('d').format(dia),
              style: const TextStyle(fontWeight: FontWeight.bold)),
          if (icon != null)
            Icon(icon,
                size: 16,
                color:
                    pago != null ? Colors.green.shade800 : Colors.red.shade800),
        ],
      ),
    );
  }

  Widget _buildLeyenda() {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        _leyendaItem(Colors.green.shade100, 'Pagado'),
        _leyendaItem(Colors.red.shade100, 'No Pagado'),
        _leyendaItem(Colors.amber.shade100, 'Hoy'),
        _leyendaItem(Colors.grey.shade200, 'Futuro'),
      ],
    );
  }

  Widget _leyendaItem(Color color, String texto) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 16,
            height: 16,
            color: color,
            margin: const EdgeInsets.only(right: 8)),
        Text(texto),
      ],
    );
  }
}
