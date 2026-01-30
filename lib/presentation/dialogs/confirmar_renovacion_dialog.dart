import 'package:carteras/core/utils/formatters.dart';
import 'package:flutter/material.dart';

class ConfirmarRenovacionDialog extends StatelessWidget {
  final double saldoActual;
  final double abono;
  final double saldoNuevo;
  final VoidCallback onConfirm;

  const ConfirmarRenovacionDialog({
    super.key,
    required this.saldoActual,
    required this.abono,
    required this.saldoNuevo,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Confirmar Renovación'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Por favor verifique los valores antes de continuar:'),
          const SizedBox(height: 16),
          _buildRow('Saldo Pendiente:', saldoActual),
          _buildRow('(-) Abono Inicial:', abono, color: Colors.red),
          const Divider(),
          _buildRow('Nuevo Capital:', saldoNuevo, isBold: true),
          const SizedBox(height: 16),
          const Text(
            'Se marcará el préstamo actual como "Renovado" y se creará uno nuevo con el saldo restante.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CANCELAR'),
        ),
        ElevatedButton(
          onPressed: onConfirm,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
          ),
          child: const Text('CONFIRMAR'),
        ),
      ],
    );
  }

  Widget _buildRow(String label, double value,
      {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(
            Formatters.formatMoney(value),
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color ?? (isBold ? Colors.blue : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
