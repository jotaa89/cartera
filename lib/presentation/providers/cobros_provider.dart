import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:carteras/data/models/cliente_con_saldo.dart';

class CobrosProvider extends ChangeNotifier {
  List<ClienteConSaldo> _clientes = [];
  String _filtroActual = 'todos';
  bool _isLoading = false;

  List<ClienteConSaldo> get clientes => _clientes;
  String get filtroActual => _filtroActual;
  bool get isLoading => _isLoading;

  List<ClienteConSaldo> get clientesFiltrados {
    final hoy = DateTime.now();
    final inicioHoy = DateTime(hoy.year, hoy.month, hoy.day);
    final finHoy = inicioHoy.add(const Duration(days: 1));

    switch (_filtroActual) {
      case 'deben_hoy':
        return _clientes
            .where((c) =>
                c.fechaVencimiento.isAfter(inicioHoy) &&
                c.fechaVencimiento.isBefore(finHoy))
            .toList();
      case 'en_mora':
        return _clientes
            .where((c) => c.fechaVencimiento.isBefore(inicioHoy))
            .toList();
      case 'pendientes':
        return _clientes
            .where((c) => c.fechaVencimiento.isAfter(finHoy))
            .toList();
      default:
        return _clientes;
    }
  }

  void cambiarFiltro(String nuevoFiltro) {
    _filtroActual = nuevoFiltro;
    notifyListeners();
  }

  Future<void> cargarClientes() async {
    _isLoading = true;
    notifyListeners();

    try {
      final userId =
          'current_user_id'; // TODO: Obtener ID del usuario autenticado

      final userDoc = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userId)
          .get();

      final esAdmin = userDoc.data()?['rol'] == 'admin';
      final cobradorId = userDoc.data()?['cobradorId'];

      Query query = FirebaseFirestore.instance
          .collection('prestamos')
          .where('estado', isEqualTo: 'activo')
          .where('saldoPendiente', isGreaterThan: 0);

      if (!esAdmin && cobradorId != null) {
        query = query.where('cobradorId', isEqualTo: cobradorId);
      }

      final prestamos = await query.get();
      Map<String, ClienteConSaldo> clientesMap = {};

      for (var doc in prestamos.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final clienteId = data['clienteId'];
        final saldoPendiente = (data['saldoPendiente'] ?? 0.0).toDouble();
        final fechaVenc = (data['fechaVencimiento'] as Timestamp).toDate();

        if (clientesMap.containsKey(clienteId)) {
          clientesMap[clienteId]!.saldoTotal += saldoPendiente;
          if (fechaVenc.isBefore(clientesMap[clienteId]!.fechaVencimiento)) {
            clientesMap[clienteId]!.fechaVencimiento = fechaVenc;
          }
        } else {
          final clienteDoc = await FirebaseFirestore.instance
              .collection('clientes')
              .doc(clienteId)
              .get();

          if (clienteDoc.exists) {
            final clienteData = clienteDoc.data()!;
            clientesMap[clienteId] = ClienteConSaldo(
              id: clienteId,
              nombre: clienteData['nombre'] ?? '',
              cedula: clienteData['cedula'] ?? '',
              telefono: clienteData['telefono'] ?? '',
              saldoTotal: saldoPendiente,
              fechaVencimiento: fechaVenc,
            );
          }
        }
      }

      _clientes = clientesMap.values.toList();
      _clientes
          .sort((a, b) => a.fechaVencimiento.compareTo(b.fechaVencimiento));
    } catch (e) {
      print('Error cargando clientes: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
