import 'package:carteras/core/services/isar_service.dart';
import 'package:carteras/data/repositories/cliente_repository.dart';
import 'package:carteras/data/repositories/estado_especial_repository.dart';
import 'package:carteras/data/repositories/pago_repository.dart';
import 'package:carteras/data/repositories/prestamo_repository.dart';
import 'package:carteras/data/repositories/usuario_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  static SyncService get instance => _instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final IsarService _isarService = IsarService.instance;

  // Repositorios
  final UsuarioRepository _usuarioRepository = UsuarioRepository();
  final ClienteRepository _clienteRepository = ClienteRepository();
  final PrestamoRepository _prestamoRepository = PrestamoRepository();
  final PagoRepository _pagoRepository = PagoRepository();
  final EstadoEspecialRepository _estadoEspecialRepository =
      EstadoEspecialRepository();

  SyncService._internal();

  /// Ejecuta la sincronización de todas las colecciones críticas
  Future<void> syncAll({String? usuarioId}) async {
    debugPrint('🔄 [SyncService] Iniciando sincronización completa...');

    // 1. Usuarios (Prioridad Alta: Necesarios para autenticación y relaciones)
    await syncUsuarios();

    // 2. Clientes (Prioridad Media: Datos operativos)
    await syncClientes(usuarioId);

    // 3. Préstamos (Prioridad Media: Datos operativos)
    await syncPrestamos(usuarioId);

    // 4. Pagos (Prioridad Media: Transacciones financieras)
    await syncPagos(usuarioId);

    // 5. Estados Especiales (Prioridad Baja: Datos informativos)
    await syncEstadosEspeciales();

    debugPrint('✅ [SyncService] Sincronización finalizada.');
  }

  Future<void> syncUsuarios() async {
    try {
      debugPrint('🔄 [SyncService] Sincronizando usuarios...');
      // Delegamos al repositorio que ya tiene la lógica implementada
      await _usuarioRepository.syncUsuarios();
    } catch (e) {
      debugPrint('❌ [SyncService] Error en usuarios: $e');
    }
  }

  Future<void> syncClientes(String? usuarioId) async {
    try {
      debugPrint('🔄 [SyncService] Sincronizando clientes...');
      await _clienteRepository.syncClientes(usuarioId);
    } catch (e) {
      debugPrint('❌ [SyncService] Error en clientes: $e');
    }
  }

  Future<void> syncPrestamos(String? usuarioId) async {
    try {
      debugPrint('🔄 [SyncService] Sincronizando préstamos...');
      await _prestamoRepository.syncPrestamos(usuarioId);
    } catch (e) {
      debugPrint('❌ [SyncService] Error en préstamos: $e');
    }
  }

  Future<void> syncPagos(String? usuarioId) async {
    try {
      debugPrint('🔄 [SyncService] Sincronizando pagos...');
      await _pagoRepository.syncPagos(usuarioId);
    } catch (e) {
      debugPrint('❌ [SyncService] Error en pagos: $e');
    }
  }

  Future<void> syncEstadosEspeciales() async {
    try {
      debugPrint('🔄 [SyncService] Sincronizando estados especiales...');
      await _estadoEspecialRepository.syncEstadosEspeciales();
    } catch (e) {
      debugPrint('❌ [SyncService] Error en estados especiales: $e');
    }
  }
}
