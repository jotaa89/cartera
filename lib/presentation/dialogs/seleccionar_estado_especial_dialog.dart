// c:/Users/jemr1/Documents/carteras/lib/presentation/dialogs/seleccionar_estado_especial_dialog.dart
import 'package:carteras/data/models/estado_especial.dart';
import 'package:flutter/material.dart';

class SeleccionarEstadoEspecialDialog extends StatefulWidget {
  const SeleccionarEstadoEspecialDialog({super.key});

  @override
  State<SeleccionarEstadoEspecialDialog> createState() =>
      _SeleccionarEstadoEspecialDialogState();
}

class _SeleccionarEstadoEspecialDialogState
    extends State<SeleccionarEstadoEspecialDialog> {
  TipoEstadoEspecial? _selectedEstado;
  final _notasController = TextEditingController();

  @override
  void dispose() {
    _notasController.dispose();
    super.dispose();
  }

  void _confirmar() {
    if (_selectedEstado != null) {
      Navigator.of(context).pop({
        'estado': _selectedEstado,
        'notas': _notasController.text,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Marcar Estado Especial'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<TipoEstadoEspecial>(
              value: _selectedEstado,
              hint: const Text('Seleccione un estado'),
              isExpanded: true,
              items: TipoEstadoEspecial.values
                  .map((estado) => DropdownMenuItem(
                        value: estado,
                        child: Text(
                            estado.name), // TODO: Usar nombres más amigables
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() => _selectedEstado = value);
              },
              validator: (value) =>
                  value == null ? 'Debe seleccionar un estado' : null,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notasController,
              decoration: const InputDecoration(
                labelText: 'Notas (Opcional)',
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _selectedEstado == null ? null : _confirmar,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
