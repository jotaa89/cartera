import 'package:carteras/data/models/estado_especial.dart';
import 'package:carteras/data/repositories/estado_especial_repository.dart';
import 'package:flutter/foundation.dart';

class EstadoEspecialProvider with ChangeNotifier {
  final EstadoEspecialRepository _repository = EstadoEspecialRepository();

  List<EstadoEspecial> _estados = [];
  List<EstadoEspecial> get estados => _estados;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> loadEstadosPorCliente(String clienteId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _estados = await _repository.listarPorCliente(clienteId);
    } catch (e) {
      _error = 'Error cargando estados especiales: $e';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> crearEstadoEspecial(
      String clienteId, TipoEstadoEspecial tipo, String? notas) async {
    try {
      final nuevoEstado = EstadoEspecial()
        ..id = DateTime.now()
            .millisecondsSinceEpoch
            .toString() // Generación simple de ID único
        ..clienteId = clienteId
        ..tipo = tipo
        ..notas = notas
        ..fechaCreacion = DateTime.now();

      await _repository.crear(nuevoEstado);
      await loadEstadosPorCliente(clienteId);
    } catch (e) {
      debugPrint('Error creando estado especial: $e');
      rethrow;
    }
  }
}
