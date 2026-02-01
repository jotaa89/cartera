import 'package:flutter/material.dart';

class ConfirmarEliminacionDialog extends StatelessWidget {
  final String titulo;
  final String contenido;
  final String textoConfirmar;

  const ConfirmarEliminacionDialog({
    super.key,
    this.titulo = 'Confirmar eliminación',
    this.contenido =
        '¿Estás seguro de que deseas eliminar este elemento? Esta acción no se puede deshacer.',
    this.textoConfirmar = 'Eliminar',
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
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: Text(textoConfirmar),
        ),
      ],
    );
  }
}
