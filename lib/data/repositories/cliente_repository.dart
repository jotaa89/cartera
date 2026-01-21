// c:\Users\jemr1\Documents\carteras\lib\data\repositories\cliente_repository.dart
import 'package:carteras/core/services/isar_service.dart';
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/models/fast_hash.dart'; // Import for fastHash
import 'package:carteras/data/models/prestamo.dart';
import 'package:cloud_firestore/cloud_firestore.dart'
    as firestore; // Alias for Firestore Query
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:isar/isar.dart';

class ClienteRepository {
  late Future<Isar> _isar;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  ClienteRepository() {
    _isar = IsarService.instance.isar;
  }

  Future<void> crear(Cliente cliente) async {
    final isar = await _isar;

    await isar.writeTxn(() async {
      // Generate unique code: CLT-0001
      final count = await isar.collection<Cliente>().count();
      int nextCodeNumber = count + 1;
      String codigo = 'CLT-${nextCodeNumber.toString().padLeft(4, '0')}';

      // Validación en memoria para evitar errores de compilación con métodos generados (codigoEqualTo)
      final todosLosClientes =
          await isar.collection<Cliente>().where().findAll();
      while (todosLosClientes.any((c) => c.codigo == codigo)) {
        nextCodeNumber++;
        codigo = 'CLT-${nextCodeNumber.toString().padLeft(4, '0')}';
      }
      cliente.codigo = codigo;

      // Generate unique String ID for the client
      cliente.id = '${DateTime.now().millisecondsSinceEpoch}-${count}';
      cliente.ultimaActualizacion = DateTime.now();

      await isar.collection<Cliente>().put(cliente);
    });

    // Sincronización Cloud (Fire & Forget)
    try {
      await _firestore
          .collection('clientes')
          .doc(cliente.id)
          .set(cliente.toFirestore());
    } catch (e) {
      debugPrint('❌ Error al guardar cliente en Firestore: $e');
    }
  }

  Future<void> actualizar(Cliente cliente) async {
    final isar = await _isar;
    cliente.ultimaActualizacion = DateTime.now();
    await isar.writeTxn(() async {
      await isar.collection<Cliente>().put(cliente);
    });

    // Sincronización Cloud
    try {
      await _firestore
          .collection('clientes')
          .doc(cliente.id)
          .update(cliente.toFirestore());
    } catch (e) {
      debugPrint('❌ Error al actualizar cliente en Firestore: $e');
    }
  }

  Future<Cliente?> getClienteById(String id) async {
    final isar = await _isar;
    return await isar.collection<Cliente>().get(fastHash(id));
  }

  Future<List<Cliente>> getAllClientes() async {
    final isar = await _isar;
    final clientes = await isar.collection<Cliente>().where().findAll();
    clientes.sort(
        (a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));
    return clientes;
  }

  Future<List<Cliente>> getClientesByCobradorId(String cobradorId) async {
    final isar = await _isar;
    final todos = await isar.collection<Cliente>().where().findAll();
    final clientes = todos.where((c) => c.cobradorId == cobradorId).toList();
    clientes.sort(
        (a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));
    return clientes;
  }

  // --- MÉTODOS DE SINCRONIZACIÓN ---

  Future<void> syncClientes(String? usuarioId) async {
    try {
      firestore.Query query = _firestore.collection('clientes');

      // Si se especifica usuario, filtramos por cobrador.
      // Si es null (Admin global), traemos todo.
      if (usuarioId != null) {
        query = query.where('cobradorId', isEqualTo: usuarioId);
      }

      final snapshot = await query.get();
      final isar = await _isar;

      await isar.writeTxn(() async {
        for (var doc in snapshot.docs) {
          final c = Cliente.fromFirestore(doc);

          await isar.collection<Cliente>().put(c);
        }
      });
    } catch (e) {
      debugPrint('❌ Error en syncClientes: $e');
    }
  }

  Future<void> transferirCliente(
      String clienteId, String nuevoCobradorId) async {
    final isar = await _isar;

    // 1. Actualización Local (Isar) - Transacción Atómica
    await isar.writeTxn(() async {
      // A. Actualizar Cliente
      // Usamos filter().idEqualTo() para asegurar coincidencia exacta con el ID String
      final cliente = await isar
          .collection<Cliente>()
          .filter()
          .idEqualTo(clienteId)
          .findFirst();

      if (cliente != null) {
        cliente.cobradorId = nuevoCobradorId;
        cliente.ultimaActualizacion = DateTime.now();
        await isar.collection<Cliente>().put(cliente);
      }

      // B. Actualizar Préstamos Activos (Cascada)
      final prestamosActivos = await isar
          .collection<Prestamo>()
          .filter()
          .clienteIdEqualTo(clienteId)
          .saldoPendienteGreaterThan(0)
          .findAll();

      for (var prestamo in prestamosActivos) {
        prestamo.cobradorId = nuevoCobradorId;
        await isar.collection<Prestamo>().put(prestamo);
      }
    });

    // 2. Sincronización Cloud (Firestore) - Batch Write
    try {
      final batch = _firestore.batch();

      // Ref Cliente
      final clienteRef = _firestore.collection('clientes').doc(clienteId);
      batch.update(clienteRef, {
        'cobradorId': nuevoCobradorId,
        'ultimaActualizacion': DateTime.now().toIso8601String(),
      });

      // Refs Préstamos Activos
      final prestamosQuery = await _firestore
          .collection('prestamos')
          .where('clienteId', isEqualTo: clienteId)
          .where('saldoPendiente', isGreaterThan: 0)
          .get();

      for (var doc in prestamosQuery.docs) {
        batch.update(doc.reference, {'cobradorId': nuevoCobradorId});
      }

      await batch.commit();
    } catch (e) {
      debugPrint('❌ Error al transferir cliente en Firestore: $e');
      // No hacemos rethrow para no romper el flujo offline.
      // La sincronización posterior debería corregir eventuales inconsistencias.
    }
  }
}
