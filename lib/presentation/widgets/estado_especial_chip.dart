// c:/Users/jemr1/Documents/carteras/lib/presentation/widgets/estado_especial_chip.dart
import 'package:carteras/data/models/estado_especial.dart';
import 'package:flutter/material.dart';

class EstadoEspecialChip extends StatelessWidget {
  final TipoEstadoEspecial tipo;

  const EstadoEspecialChip({super.key, required this.tipo});

  String _getLabel() {
    switch (tipo) {
      case TipoEstadoEspecial.noEncontrado:
        return 'No Encontrado';
      case TipoEstadoEspecial.mudado:
        return 'Se Mudó';
      case TipoEstadoEspecial.promesa:
        return 'Promesa';
      case TipoEstadoEspecial.telefonoApagado:
        return 'Tel. Apagado';
      case TipoEstadoEspecial.enfermo:
        return 'Enfermo';
      case TipoEstadoEspecial.noPaga:
        return 'No Paga';
      case TipoEstadoEspecial.ausente:
        return 'Ausente';
      case TipoEstadoEspecial.rechazado:
        return 'Rechazado';
      case TipoEstadoEspecial.seguimiento:
        return 'Seguimiento';
      case TipoEstadoEspecial.otro:
        return 'Otro';
    }
  }

  Color _getColor(BuildContext context) {
    switch (tipo) {
      case TipoEstadoEspecial.noEncontrado:
      case TipoEstadoEspecial.noPaga:
        return Colors.red.shade700;
      case TipoEstadoEspecial.mudado:
      case TipoEstadoEspecial.ausente:
        return Colors.orange.shade700;
      case TipoEstadoEspecial.promesa:
      case TipoEstadoEspecial.rechazado:
        return Colors.red.shade900;
      case TipoEstadoEspecial.seguimiento:
        return Colors.blue.shade700;
      case TipoEstadoEspecial.telefonoApagado:
      case TipoEstadoEspecial.otro:
        return Colors.grey.shade600;
      case TipoEstadoEspecial.enfermo:
        return Colors.purple.shade700;
      case TipoEstadoEspecial.otro:
        return Colors.blueGrey.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(_getLabel()),
      backgroundColor: _getColor(context).withOpacity(0.1),
      labelStyle: TextStyle(
        color: _getColor(context),
        fontWeight: FontWeight.bold,
      ),
      side: BorderSide(color: _getColor(context).withOpacity(0.3)),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}
