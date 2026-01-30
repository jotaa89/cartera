import 'package:carteras/data/models/cliente.dart';
import 'package:flutter/material.dart';

class InfoClienteCard extends StatelessWidget {
  final Cliente cliente;
  final VoidCallback? onTap;

  const InfoClienteCard({super.key, required this.cliente, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.grey.shade200,
                    child:
                        const Icon(Icons.person, size: 30, color: Colors.grey),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cliente.nombre,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'CC: ${cliente.cedula ?? 'N/A'}',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey.shade600,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 24), // DATOS DEL TITULAR
              _buildInfoRow(Icons.phone, 'Teléfono', cliente.telefono),
              const SizedBox(height: 8),
              _buildInfoRow(Icons.location_on, 'Dirección', cliente.direccion),
              const SizedBox(height: 8),
              _buildInfoRow(Icons.map_outlined, 'Barrio', cliente.barrio),

              // DATOS DEL CODEUDOR
              if (cliente.nombreCodeudor != null &&
                  cliente.nombreCodeudor!.isNotEmpty) ...[
                const Divider(height: 24),
                Text('Codeudor',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildInfoRow(Icons.person, 'Nombre', cliente.nombreCodeudor),
                const SizedBox(height: 8),
                _buildInfoRow(
                    Icons.phone, 'Teléfono', cliente.telefonoCodeudor),
              ],

              // REFERENCIAS
              if ((cliente.nombreReferencia1 != null &&
                      cliente.nombreReferencia1!.isNotEmpty) ||
                  (cliente.nombreReferencia2 != null &&
                      cliente.nombreReferencia2!.isNotEmpty)) ...[
                const Divider(height: 24),
                Text('Referencias',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (cliente.nombreReferencia1 != null &&
                    cliente.nombreReferencia1!.isNotEmpty) ...[
                  _buildInfoRow(Icons.person_outline, 'Ref. 1',
                      cliente.nombreReferencia1),
                  const SizedBox(height: 8),
                  _buildInfoRow(Icons.phone_forwarded, 'Tel. Ref. 1',
                      cliente.telefonoReferencia1),
                  if (cliente.nombreReferencia2 != null &&
                      cliente.nombreReferencia2!.isNotEmpty)
                    const SizedBox(height: 16),
                ],
                if (cliente.nombreReferencia2 != null &&
                    cliente.nombreReferencia2!.isNotEmpty) ...[
                  _buildInfoRow(Icons.person_outline, 'Ref. 2',
                      cliente.nombreReferencia2),
                  const SizedBox(height: 8),
                  _buildInfoRow(Icons.phone_forwarded, 'Tel. Ref. 2',
                      cliente.telefonoReferencia2),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(TextSpan(children: [
            TextSpan(
                text: '$label: ',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: value),
          ])),
        ),
      ],
    );
  }
}
