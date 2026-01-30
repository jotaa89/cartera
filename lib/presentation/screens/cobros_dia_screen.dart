import 'package:carteras/presentation/providers/cobros_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CobrosDiaScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CobrosProvider()..cargarClientes(),
      child: _CobrosDiaContent(),
    );
  }
}

class _CobrosDiaContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CobrosProvider>();

    return Scaffold(
      appBar: AppBar(title: Text('Cobros del Día')),
      body: Column(
        children: [
          // Filtros (Todos, Deben Hoy, En Mora, Pendientes)
          _buildFiltros(context),
          // Lista de clientes
          Expanded(
            child: provider.isLoading
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: provider.clientesFiltrados.length,
                    itemBuilder: (ctx, i) => _buildClienteItem(
                      context,
                      provider.clientesFiltrados[i],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltros(BuildContext context) {
    // TODO: Implementar lógica de filtros
    return Container(height: 50, child: Center(child: Text('Filtros')));
  }

  Widget _buildClienteItem(BuildContext context, dynamic cliente) {
    // TODO: Implementar tarjeta de cliente
    return ListTile(title: Text('Cliente'));
  }
}
