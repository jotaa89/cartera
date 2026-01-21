import 'dart:io';
import 'package:carteras/data/models/cliente.dart';
import 'package:flutter/material.dart';

class InfoClienteCard extends StatelessWidget {
  final Cliente cliente;

  const InfoClienteCard({super.key, required this.cliente});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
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
                  backgroundImage: cliente.fotoPath != null
                      ? FileImage(File(cliente.fotoPath!))
                      : null,
                  child: cliente.fotoPath == null
                      ? const Icon(Icons.person, size: 30, color: Colors.grey)
                      : null,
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
                        'CC: ${cliente.cedula}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                      if (cliente.sector != null && cliente.sector!.isNotEmpty)
                        Text(
                          'Sector: ${cliente.sector}',
                          style: TextStyle(
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w500),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow(Icons.phone, 'Teléfono', cliente.telefono),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.location_on, 'Dirección', cliente.direccion),
            if (cliente.observaciones != null &&
                cliente.observaciones!.isNotEmpty) ...[
              const Divider(height: 24),
              Text(
                'Observaciones:',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              Text(cliente.observaciones!),
            ],
            if ((cliente.ref1Nombre != null &&
                    cliente.ref1Nombre!.isNotEmpty) ||
                (cliente.ref2Nombre != null &&
                    cliente.ref2Nombre!.isNotEmpty)) ...[
              const Divider(height: 24),
              Text(
                'Referencias:',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              if (cliente.ref1Nombre != null && cliente.ref1Nombre!.isNotEmpty)
                _buildInfoRow(Icons.people, cliente.ref1Nombre!,
                    cliente.ref1Tel ?? 'Sin tel'),
            ],
          ],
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
