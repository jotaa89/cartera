import 'package:carteras/core/services/sync_service.dart';
import 'package:flutter/material.dart';

class SyncProvider extends ChangeNotifier {
  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;

  String? _error;
  String? get error => _error;

  Future<void> syncManual() async {
    if (_isSyncing) return;

    _isSyncing = true;
    _error = null;
    notifyListeners();

    try {
      // Ejecuta la sincronización completa (Usuarios -> Clientes -> Préstamos -> Pagos)
      await SyncService.instance.syncAll();
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ Error en sincronización manual: $e');
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }
}
