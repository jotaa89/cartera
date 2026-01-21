// c:/Users/jemr1/Documents/carteras/lib/presentation/widgets/cliente_card.dart
import 'package:carteras/data/models/cliente.dart';
import 'package:flutter/material.dart';

class ClienteCard extends StatelessWidget {
  final Cliente cliente;
  final VoidCallback onTap;

  const ClienteCard({
    super.key,
    required this.cliente,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
          child: Text(
            cliente.nombre.isNotEmpty
                ? cliente.nombre.substring(0, 1).toUpperCase()
                : '?',
            style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          cliente.nombre,
          style: Theme.of(context).textTheme.titleMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('C.C. ${cliente.cedula}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(cliente.codigo, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
