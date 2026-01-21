import 'package:carteras/data/models/estado_especial.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EstadoEspecialCard extends StatelessWidget {
  final EstadoEspecial estado;

  const EstadoEspecialCard({super.key, required this.estado});

  // Mapa para asociar tipos de estado con íconos y colores para una mejor UX
  static const Map<TipoEstadoEspecial, (IconData, Color)> _estadoDetails = {
    TipoEstadoEspecial.noEncontrado: (Icons.person_off, Colors.red),
    TipoEstadoEspecial.mudado: (Icons.transfer_within_a_station, Colors.orange),
    TipoEstadoEspecial.promesa: (Icons.handshake, Colors.green),
    TipoEstadoEspecial.noPaga: (Icons.money_off, Colors.red),
    TipoEstadoEspecial.ausente: (Icons.timer_off, Colors.amber),
    TipoEstadoEspecial.rechazado: (Icons.cancel, Colors.redAccent),
    TipoEstadoEspecial.seguimiento: (Icons.remove_red_eye, Colors.blue),
    TipoEstadoEspecial.telefonoApagado: (Icons.phone_locked, Colors.blueGrey),
    TipoEstadoEspecial.enfermo: (Icons.local_hospital, Colors.purple),
    TipoEstadoEspecial.otro: (Icons.info, Colors.grey),
  };

  @override
  Widget build(BuildContext context) {
    final details = _estadoDetails[estado.tipo] ?? (Icons.info, Colors.grey);
    final iconData = details.$1;
    final color = details.$2;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withOpacity(0.5), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(iconData, color: color, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _getTituloEstado(estado.tipo),
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  DateFormat.yMd().format(estado.fechaCreacion),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            if (estado.notas != null && estado.notas!.isNotEmpty) ...[
              const Divider(height: 24),
              Text(
                estado.notas!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getTituloEstado(TipoEstadoEspecial tipo) {
    switch (tipo) {
      case TipoEstadoEspecial.noEncontrado:
        return 'Cliente No Encontrado';
      case TipoEstadoEspecial.mudado:
        return 'Cliente se Mudó';
      case TipoEstadoEspecial.promesa:
        return 'Promesa de Pago';
      case TipoEstadoEspecial.noPaga:
        return 'Cliente No Paga';
      case TipoEstadoEspecial.ausente:
        return 'Cliente Ausente';
      case TipoEstadoEspecial.rechazado:
        return 'Cobro Rechazado';
      case TipoEstadoEspecial.seguimiento:
        return 'En Seguimiento';
      case TipoEstadoEspecial.telefonoApagado:
        return 'Teléfono Apagado';
      case TipoEstadoEspecial.enfermo:
        return 'Cliente Enfermo';
      case TipoEstadoEspecial.otro:
        return 'Otro';
      default:
        return 'Estado: ${tipo.name}';
    }
  }
}
