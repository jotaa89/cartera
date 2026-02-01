// c:/Users/jemr1/Documents/carteras/lib/providers/cliente_provider.dart
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/repositories/cliente_repository.dart';
import 'package:flutter/foundation.dart';

class ClienteProvider with ChangeNotifier {
  final ClienteRepository _clienteRepository = ClienteRepository();

  List<Cliente> _clientes = [];
  List<Cliente> _filteredClientes = [];
  List<Cliente> get clientes => _filteredClientes;
  List<Cliente> get allClientes =>
      _clientes; // Getter para acceder a la lista completa

  Cliente? _selectedCliente;
  Cliente? get selectedCliente => _selectedCliente;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _estaDescargando = false;
  bool get estaDescargando => _estaDescargando;

  String? _error;
  String? get error => _error;

  // Asumimos que el cobradorId se obtiene del AuthProvider
  Future<void> loadClientesPorCobrador(String cobradorId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _clientes = await _clienteRepository.getClientesByCobradorId(cobradorId);
      _filteredClientes =
          _clientes; // Inicialmente, la lista filtrada es igual a la completa
    } catch (e) {
      _error = "Error al cargar los clientes: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> crear(Cliente cliente, String cobradorId) async {
    try {
      await _clienteRepository.crear(cliente);
      await loadClientesPorCobrador(cobradorId);
    } catch (e) {
      _error = "Error al guardar el cliente: $e";
      notifyListeners();
    }
  }

  Future<void> actualizar(Cliente cliente) async {
    try {
      await _clienteRepository.actualizar(cliente);
      if (cliente.cobradorId.isNotEmpty) {
        await loadClientesPorCobrador(cliente.cobradorId);
      }
    } catch (e) {
      _error = "Error al actualizar el cliente: $e";
      notifyListeners();
    }
  }

  Future<void> transferirCliente(
      String clienteId, String nuevoCobradorId) async {
    try {
      // 1. Llamar al repositorio para ejecutar la transferencia en BD
      // Asegúrate de que tu repositorio también tenga este método implementado
      await _clienteRepository.transferirCliente(clienteId, nuevoCobradorId);

      // CORRECCIÓN: Actualizar el objeto en memoria inmediatamente para reflejar el cambio en UI
      // sin tener que esperar una recarga completa.
      final index = _clientes.indexWhere((c) => c.id == clienteId);
      if (index != -1) {
        _clientes[index].cobradorId = nuevoCobradorId;
      }

      // 2. Actualizar la UI
      notifyListeners();
    } catch (e) {
      // Propagar el error para que el Dialog lo capture y detenga el spinner
      rethrow;
    }
  }

  Future<void> loadClienteById(String id) async {
    _isLoading = true;
    notifyListeners();
    _selectedCliente = await _clienteRepository.getClienteById(id);
    _isLoading = false;
    notifyListeners();
  }

  void filterClientes(String query) {
    if (query.isEmpty) {
      _filteredClientes = _clientes;
    } else {
      _filteredClientes = _clientes
          .where((cliente) =>
              cliente.nombre.toLowerCase().contains(query.toLowerCase()) ||
              (cliente.cedula?.contains(query) ?? false))
          .toList();
    }
    notifyListeners();
  }

  Future<void> loadClientes() async {
    _isLoading = true;
    notifyListeners();
    try {
      _clientes = await _clienteRepository.getAllClientes();
      _filteredClientes = _clientes;
    } catch (e) {
      _error = "Error al cargar clientes: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Descarga los clientes desde Firestore y actualiza el estado local.
  Future<void> descargarClientesDesdeNube({String? cobradorId}) async {
    if (_estaDescargando) return;

    _estaDescargando = true;
    notifyListeners();

    try {
      await _clienteRepository.sincronizarClientesDesdeNube(
          cobradorId: cobradorId);

      if (cobradorId != null) {
        await loadClientesPorCobrador(cobradorId);
      } else {
        await loadClientes();
      }
    } catch (e) {
      _error = "Error al descargar clientes desde la nube: $e";
    } finally {
      _estaDescargando = false;
      notifyListeners();
    }
  }
}
