// c:\Users\jemr1\Documents\carteras\lib\data\repositories\cliente_repository.dart
import 'dart:io';
import 'package:carteras/core/services/storage_service.dart';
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
    return await isar.clientes
        .filter()
        .cobradorIdEqualTo(cobradorId)
        .and()
        .activoEqualTo(true)
        .sortByNombre()
        .findAll();
  }

  // --- MÉTODOS DE SINCRONIZACIÓN ---

  Future<void> syncClientes(String? usuarioId) async {
    // Unificamos la lógica: Delegamos completamente a la implementación robusta
    // para evitar duplicidad de código y lecturas redundantes.
    try {
      await sincronizarClientesDesdeNube(cobradorId: usuarioId);
    } catch (e) {
      debugPrint('❌ Error en syncClientes: $e');
    }
  }

  /// Obtiene los clientes desde Firestore y los persiste en la BD local (Isar).
  ///
  /// Si se provee un [cobradorId], filtra los clientes para ese cobrador.
  /// De lo contrario, descarga todos los clientes (útil para rol admin).
  Future<void> sincronizarClientesDesdeNube({String? cobradorId}) async {
    try {
      firestore.Query query = _firestore.collection('clientes');

      if (cobradorId != null && cobradorId.isNotEmpty) {
        // ROL COBRADOR:
        // 1. Solo ve sus propios clientes
        query = query.where('cobradorId', isEqualTo: cobradorId);
        // 2. Solo ve clientes activos (regla de negocio y seguridad)
        query = query.where('activo', isEqualTo: true);
      } else {
        // ROL ADMIN (cobradorId == null):
        // Ve TODOS los clientes (incluyendo inactivos).
        // NOTA: Requiere reglas de Firestore que permitan lectura sin filtro 'activo' para admins.
      }

      final querySnapshot = await query.get();
      debugPrint('Clientes descargados: ${querySnapshot.docs.length}');

      if (querySnapshot.docs.isEmpty) {
        return; // No hay nada que sincronizar
      }

      // Convertir los documentos de Firestore a objetos del modelo Cliente
      final clientesDesdeNube =
          querySnapshot.docs.map((doc) => Cliente.fromFirestore(doc)).toList();

      // Guardar los objetos en Isar con validación de conflictos (Smart Sync)
      final isar = await _isar;
      await isar.writeTxn(() async {
        for (var clienteNube in clientesDesdeNube) {
          // 1. Buscar por ID (FastHash)
          Cliente? clienteLocal =
              await isar.clientes.get(fastHash(clienteNube.id));

          // 2. Si no existe por ID, buscar por CÓDIGO para evitar violación de índice único
          if (clienteLocal == null) {
            clienteLocal = await isar.clientes
                .filter()
                .codigoEqualTo(clienteNube.codigo)
                .findFirst();
            if (clienteLocal != null) {
              // Si encontramos uno con el mismo código pero diferente ID,
              // mantenemos el ID local para actualizar ese registro en lugar de intentar crear uno nuevo.
              // Nota: Esto asume que el registro local es el "mismo" cliente.
              clienteNube.id = clienteLocal.id;
            }
          }

          // Criterio: Cloud Wins, excepto si Local es más reciente (tiene cambios pendientes)
          bool debeActualizar = true;
          if (clienteLocal != null &&
              clienteLocal.ultimaActualizacion != null &&
              clienteNube.ultimaActualizacion != null) {
            if (clienteLocal.ultimaActualizacion!
                .isAfter(clienteNube.ultimaActualizacion!)) {
              debeActualizar = false;
            }
          }

          if (debeActualizar) {
            await isar.clientes.put(clienteNube);
          }
        }
      });
    } catch (e) {
      debugPrint('Error al sincronizar clientes desde la nube: $e');
      rethrow;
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

  /// Sube las fotos del cliente a Firebase Storage
  /// y actualiza las URLs en el modelo
  Future<void> subirFotosCliente(
      Cliente cliente, Map<TipoFoto, File> fotos) async {
    final storageService = StorageService();

    for (final entry in fotos.entries) {
      final url = await storageService.subirFoto(
        clienteId: cliente.id,
        tipoFoto: entry.key,
        archivoOriginal: entry.value,
      );

      if (url != null) {
        switch (entry.key) {
          case TipoFoto.cedulaTitularFrente:
            cliente.cedulaFrenteUrl = url;
            break;
          case TipoFoto.cedulaTitularReverso:
            cliente.cedulaDorsoUrl = url;
            break;
          case TipoFoto.cedulaCodeudorFrente:
            cliente.cedulaCodeudorFrenteUrl = url;
            break;
          case TipoFoto.cedulaCodeudorReverso:
            cliente.cedulaCodeudorDorsoUrl = url;
            break;
          case TipoFoto.letra:
            // El campo fotoLetra ya no existe en el modelo Cliente.
            break;
        }
      }
    }

    // Actualizar cliente en Isar con las nuevas URLs
    await actualizar(cliente);
  }
}
