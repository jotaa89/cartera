// c:/Users/jemr1/Documents/carteras/lib/presentation/widgets/prestamo_card.dart
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/presentation/widgets/estado_indicador.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PrestamoCard extends StatelessWidget {
  final Prestamo prestamo;
  final VoidCallback onTap;

  const PrestamoCard({
    super.key,
    required this.prestamo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final moneyFormat =
        NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              EstadoIndicador(
                prestamo: prestamo,
                estado: prestamo.estado,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prestamo.cliente.value?.nombre ?? 'Sin cliente',
                      style: Theme.of(context).textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Saldo: ${moneyFormat.format(prestamo.saldoPendiente)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
