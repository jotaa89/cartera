// c:/Users/jemr1/Documents/carteras/lib/providers/cliente_provider.dart
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/repositories/cliente_repository.dart';
import 'package:flutter/foundation.dart';

class ClienteProvider with ChangeNotifier {
  final ClienteRepository _clienteRepository = ClienteRepository();

  List<Cliente> _clientes = [];
  List<Cliente> _filteredClientes = [];
  List<Cliente> get clientes => _filteredClientes;

  Cliente? _selectedCliente;
  Cliente? get selectedCliente => _selectedCliente;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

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
    // Corrected line
    try {
      await _clienteRepository.crear(cliente);
      await loadClientesPorCobrador(cobradorId);
    } catch (e) {
      _error = "Error al guardar el cliente: $e";
      notifyListeners(); // Corrected line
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
  // Agregar dentro de la clase ClienteProvider

  Future<void> transferirCliente(
      String clienteId, String nuevoCobradorId) async {
    try {
      // 1. Llamar al repositorio para ejecutar la transferencia en BD
      // Asegúrate de que tu repositorio también tenga este método implementado
      await _clienteRepository.transferirCliente(clienteId, nuevoCobradorId);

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
              cliente.cedula.contains(query))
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
}
