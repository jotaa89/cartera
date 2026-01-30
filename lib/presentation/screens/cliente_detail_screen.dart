import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/presentation/screens/crear_cliente_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class ClienteDetailScreen extends StatefulWidget {
  final Cliente cliente;
  const ClienteDetailScreen({super.key, required this.cliente});

  @override
  State<ClienteDetailScreen> createState() => _ClienteDetailScreenState();
}

class _ClienteDetailScreenState extends State<ClienteDetailScreen> {
  late Cliente cliente;

  @override
  void initState() {
    super.initState();
    cliente = widget.cliente;
  }

  void _editarCliente() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CrearClienteScreen(clienteEditar: cliente),
      ),
    );
    // Aquí deberíamos recargar el cliente desde el repositorio si cambió
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(cliente.nombre),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editarCliente,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ========================================
          // DATOS DEL TITULAR
          // ========================================
          _buildSeccionCard(
            titulo: '📋 Datos del Titular',
            icono: Icons.person,
            children: [
              _buildInfoRow('Código', cliente.codigo, Icons.qr_code),
              _buildInfoRow('Nombre', cliente.nombre, Icons.person),
              _buildInfoRow('Teléfono', cliente.telefono, Icons.phone,
                  esLlamable: true),
              _buildInfoRow('Dirección', cliente.direccion, Icons.location_on),
              _buildInfoRow('Cédula', cliente.cedula, Icons.credit_card),
            ],
          ),

          const SizedBox(height: 16),

          // ========================================
          // FOTOS DEL TITULAR
          // ========================================
          _buildSeccionCard(
            titulo: '📸 Fotos del Titular',
            icono: Icons.photo_library,
            children: [
              Row(
                children: [
                  if (cliente.cedulaFrenteUrl != null)
                    Expanded(
                      child: _buildFotoMiniatura(
                        'Cédula Frente',
                        cliente.cedulaFrenteUrl!,
                      ),
                    ),
                  if (cliente.cedulaFrenteUrl != null &&
                      cliente.cedulaDorsoUrl != null)
                    const SizedBox(width: 8),
                  if (cliente.cedulaDorsoUrl != null)
                    Expanded(
                      child: _buildFotoMiniatura(
                        'Cédula Reverso',
                        cliente.cedulaDorsoUrl!,
                      ),
                    ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ========================================
          // REFERENCIAS
          // ========================================
          _buildSeccionCard(
            titulo: '👥 Referencias',
            icono: Icons.people,
            children: [
              if (cliente.nombreReferencia1 != null) ...[
                const Text('Referencia 1',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.blue)),
                _buildInfoRow(
                    'Nombre', cliente.nombreReferencia1!, Icons.person),
                if (cliente.telefonoReferencia1 != null)
                  _buildInfoRow(
                      'Teléfono', cliente.telefonoReferencia1!, Icons.phone,
                      esLlamable: true),
                const Divider(),
              ],
              if (cliente.nombreReferencia2 != null) ...[
                const Text('Referencia 2',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.blue)),
                _buildInfoRow(
                    'Nombre', cliente.nombreReferencia2!, Icons.person),
                if (cliente.telefonoReferencia2 != null)
                  _buildInfoRow(
                      'Teléfono', cliente.telefonoReferencia2!, Icons.phone,
                      esLlamable: true),
              ],
            ],
          ),

          const SizedBox(height: 16),

          // ========================================
          // DATOS DEL CODEUDOR
          // ========================================
          if (cliente.tieneCodeudor) ...[
            _buildSeccionCard(
              titulo: '👤 Datos del Codeudor',
              icono: Icons.person_outline,
              children: [
                _buildInfoRow('Nombre', cliente.nombreCodeudor!, Icons.person),
                if (cliente.telefonoCodeudor != null)
                  _buildInfoRow(
                      'Teléfono', cliente.telefonoCodeudor!, Icons.phone,
                      esLlamable: true),
              ],
            ),
            const SizedBox(height: 16),
          ],

          // ========================================
          // METADATOS
          // ========================================
          _buildSeccionCard(
            titulo: 'ℹ️ Información del Sistema',
            icono: Icons.info,
            children: [
              _buildInfoRow(
                'Fecha Creación',
                DateFormat('dd/MM/yyyy HH:mm').format(cliente.fechaCreacion),
                Icons.calendar_today,
              ),
              _buildInfoRow(
                'Estado',
                cliente.activo ? 'Activo' : 'Inactivo',
                cliente.activo ? Icons.check_circle : Icons.cancel,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSeccionCard({
    required String titulo,
    required IconData icono,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icono,
      {bool esLlamable = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                esLlamable
                    ? InkWell(
                        onTap: () => launchUrl(Uri.parse('tel:$value')),
                        child: Text(value,
                            style: const TextStyle(
                                fontSize: 16,
                                color: Colors.blue,
                                decoration: TextDecoration.underline)),
                      )
                    : Text(value, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFotoMiniatura(String titulo, String url) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            url,
            height: 120,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => Container(
              height: 120,
              color: Colors.grey[300],
              child: const Icon(Icons.error, color: Colors.red),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(titulo,
            style: const TextStyle(fontSize: 12), textAlign: TextAlign.center),
      ],
    );
  }
}
