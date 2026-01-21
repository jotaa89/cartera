import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/providers/prestamo_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class PrestamosScreen extends StatefulWidget {
  const PrestamosScreen({super.key});

  @override
  State<PrestamosScreen> createState() => _PrestamosScreenState();
}

class _PrestamosScreenState extends State<PrestamosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarPrestamos();
    });
  }

  void _cargarPrestamos() {
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      Provider.of<PrestamoProvider>(context, listen: false)
          .loadPrestamosDelDia(user.id, DateTime.now(), 'todos');
    }
  }

  @override
  Widget build(BuildContext context) {
    final moneyFormat =
        NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Préstamos Activos'),
      ),
      body: Consumer<PrestamoProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.prestamos.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(child: Text('Error: ${provider.error}'));
          }

          if (provider.prestamos.isEmpty) {
            return const Center(child: Text('No hay préstamos registrados.'));
          }

          return RefreshIndicator(
            onRefresh: () async => _cargarPrestamos(),
            child: ListView.builder(
              itemCount: provider.prestamos.length,
              itemBuilder: (context, index) {
                final prestamo = provider.prestamos[index];
                return ListTile(
                  title: Text(prestamo.cliente.value?.nombre ?? 'Sin cliente'),
                  subtitle: Text(
                      'Saldo: ${moneyFormat.format(prestamo.saldoPendiente)}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      AppRoutes.detallePrestamo,
                      arguments: prestamo.id,
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
