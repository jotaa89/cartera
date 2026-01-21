import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/presentation/providers/cliente_provider.dart';
import 'package:carteras/presentation/providers/usuario_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class TransferirClienteDialog extends StatefulWidget {
  final String clienteId;
  final String cobradorActualId;

  const TransferirClienteDialog({
    super.key,
    required this.clienteId,
    required this.cobradorActualId,
  });

  @override
  State<TransferirClienteDialog> createState() =>
      _TransferirClienteDialogState();
}

class _TransferirClienteDialogState extends State<TransferirClienteDialog> {
  String? _selectedCobradorId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Cargar usuarios al abrir el diálogo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UsuarioProvider>(context, listen: false).loadUsuarios();
    });
  }

  @override
  Widget build(BuildContext context) {
    final usuarioProvider = Provider.of<UsuarioProvider>(context);
    // Filtrar: Solo cobradores activos y que no sean el actual
    final cobradores = usuarioProvider.usuarios
        .where((u) =>
            u.rol == RolUsuario.cobrador && u.id != widget.cobradorActualId)
        .toList();

    return AlertDialog(
      title: const Text('Transferir Cliente'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Selecciona el nuevo cobrador para este cliente:'),
          const SizedBox(height: 16),
          if (usuarioProvider.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (cobradores.isEmpty)
            const Text('No hay otros cobradores disponibles.',
                style: TextStyle(color: Colors.red))
          else
            DropdownButtonFormField<String>(
              value: _selectedCobradorId,
              decoration: const InputDecoration(
                labelText: 'Nuevo Cobrador',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
              items: cobradores.map((usuario) {
                return DropdownMenuItem(
                  value: usuario.id,
                  child: Text(usuario.nombre),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCobradorId = value;
                });
              },
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: (_selectedCobradorId == null || _isLoading)
              ? null
              : () async {
                  setState(() => _isLoading = true);
                  try {
                    // Llama al método del provider (debe ser implementado en backend)
                    await Provider.of<ClienteProvider>(context, listen: false)
                        .transferirCliente(
                            widget.clienteId, _selectedCobradorId!);

                    if (mounted) Navigator.pop(context, true);
                  } catch (e) {
                    if (mounted) setState(() => _isLoading = false);
                    // El manejo de errores se puede delegar o mostrar aquí
                  }
                },
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Text('Transferir'),
        ),
      ],
    );
  }
}
