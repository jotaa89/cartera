// c:/Users/jemr1/Documents/carteras/lib/presentation/widgets/resumen_prestamo_card.dart
import 'package:carteras/data/models/prestamo.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ResumenPrestamoCard extends StatelessWidget {
  final Prestamo prestamo;

  const ResumenPrestamoCard({super.key, required this.prestamo});

  int get diasMora {
    if (prestamo.estado == EstadoPrestamo.completado) {
      return 0;
    }
    // Calcula la diferencia solo si la fecha de vencimiento ya pasó
    final diferencia = DateTime.now().difference(prestamo.fechaVencimiento);
    return diferencia.isNegative ? 0 : diferencia.inDays;
  }

  @override
  Widget build(BuildContext context) {
    final moneyFormat =
        NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.all(16.0),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              prestamo.cliente.value?.nombre ?? 'Cliente no asignado',
              style: textTheme.headlineSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text('C.C. ${prestamo.cliente.value?.cedula ?? 'N/A'}'),
            const Divider(height: 24),
            _buildInfoRow(
                'Capital:', moneyFormat.format(prestamo.capital), textTheme),
            _buildInfoRow('Cuota Diaria:',
                moneyFormat.format(prestamo.cuotaDiaria), textTheme),
            _buildInfoRow(
              'Días en Mora:',
              diasMora.toString(),
              textTheme,
              valueColor: diasMora > 0 ? Colors.red.shade700 : null,
            ),
            const Divider(height: 24),
            _buildInfoRow(
              'Saldo Pendiente:',
              moneyFormat.format(prestamo.saldoPendiente),
              textTheme,
              isBold: true,
              valueSize: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, TextTheme textTheme,
      {bool isBold = false, Color? valueColor, double? valueSize}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style:
                  textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
          Text(value,
              style: textTheme.bodyLarge?.copyWith(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  color: valueColor,
                  fontSize: valueSize)),
        ],
      ),
    );
  }
}
