import 'package:carteras/data/models/prestamo.dart';
import 'package:flutter/material.dart';

class EstadoIndicador extends StatelessWidget {
  final EstadoPrestamo estado;
  final DateTime? fechaVencimiento;
  final double? saldo;

  const EstadoIndicador({
    super.key,
    required this.estado,
    this.fechaVencimiento,
    this.saldo,
    required Prestamo prestamo,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;

    switch (estado) {
      case EstadoPrestamo.completado:
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case EstadoPrestamo.renovado:
        color = Colors.blue;
        icon = Icons.refresh;
        break;
      case EstadoPrestamo.activo:
        // Verificar mora visualmente si se pasan datos
        bool enMora = false;
        if (fechaVencimiento != null && saldo != null && saldo! > 0) {
          final hoy = DateTime.now();
          // Simple check: si hoy es después del vencimiento (ignorando horas)
          final vencimiento = DateTime(fechaVencimiento!.year,
              fechaVencimiento!.month, fechaVencimiento!.day);
          final fechaHoy = DateTime(hoy.year, hoy.month, hoy.day);
          if (fechaHoy.isAfter(vencimiento)) {
            enMora = true;
          }
        }

        if (enMora) {
          color = Colors.red;
          icon = Icons.warning;
        } else {
          color = Colors.amber.shade700;
          icon = Icons.access_time_filled;
        }
        break;
      default:
        color = Colors.grey;
        icon = Icons.help;
    }

    return Icon(icon, color: color);
  }
}
