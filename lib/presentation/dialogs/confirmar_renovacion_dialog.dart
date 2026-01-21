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
        children: [
          const Text(
            'Se cerrará el préstamo actual y se creará uno nuevo con el saldo restante.',
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 16),
          _buildRow('Saldo Actual:', saldoActual),
          _buildRow('Abono Inicial:', abono, color: Colors.green),
          const Divider(),
          _buildRow('Nuevo Capital:', saldoNuevo, isBold: true),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            onConfirm();
          },
          child: const Text('Confirmar'),
        ),
      ],
    );
  }

  Widget _buildRow(String label, double amount,
      {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style:
                  isBold ? const TextStyle(fontWeight: FontWeight.bold) : null),
          Text(
            Formatters.formatMoney(amount),
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
