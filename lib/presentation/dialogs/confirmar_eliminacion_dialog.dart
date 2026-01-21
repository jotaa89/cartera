import 'package:flutter/material.dart';

class ConfirmarEliminacionDialog extends StatelessWidget {
  final String titulo;
  final String contenido;

  const ConfirmarEliminacionDialog({
    super.key,
    this.titulo = 'Confirmar eliminación',
    this.contenido =
        '¿Estás seguro de que deseas eliminar este elemento? Esta acción no se puede deshacer.',
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(titulo),
      content: Text(contenido),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Eliminar'),
        ),
      ],
    );
  }
}
