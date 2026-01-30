import 'package:carteras/core/services/isar_service.dart';
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/models/fast_hash.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/data/models/renovacion.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Query;
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';

class PrestamoRepository {
  final IsarService _isarService = IsarService.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> crear(Prestamo prestamo) async {
    final isar = await _isarService.isar;

    // Generar ID Firestore si es nuevo
    if (prestamo.id.isEmpty) {
      prestamo.id = _firestore.collection('prestamos').doc().id;
    }

    // Generar código único P-XXXX
    if (prestamo.codigo.isEmpty) {
      final count = await isar.collection<Prestamo>().count();
      prestamo.codigo = 'P-${(count + 1).toString().padLeft(4, '0')}';
    }

    prestamo.ultimaActualizacion = DateTime.now();

    // Guardar en local y actualizar links
    await isar.writeTxn(() async {
      await isar.collection<Prestamo>().put(prestamo);
      await prestamo.cliente.save();
      await prestamo.cobrador.save();
    });

    // Guardar en Nube (Fire & Forget)
    try {
      await _firestore
          .collection('prestamos')
          .doc(prestamo.id)
          .set(prestamo.toFirestore());
    } catch (e) {
      debugPrint('❌ Error guardando préstamo en Firestore: $e');
    }
  }

  Future<List<Prestamo>> listarDelDia(
      String cobradorId, DateTime fecha, String filtro) async {
    final isar = await _isarService.isar;

    // Lógica base: Préstamos del cobrador
    // Filtrado en memoria para evitar errores con métodos generados
    final todos = await isar.collection<Prestamo>().where().findAll();
    final filtrados = todos
        .where((p) =>
            p.cobradorId == cobradorId && p.estado == EstadoPrestamo.activo)
        .toList();
    filtrados.sort((a, b) => a.fechaVencimiento.compareTo(b.fechaVencimiento));
    return filtrados;
  }

  Future<Prestamo?> getPrestamoById(String id) async {
    final isar = await _isarService.isar;
    return await isar.collection<Prestamo>().get(fastHash(id));
  }

  Future<List<Prestamo>> getPrestamosByClienteId(String clienteId) async {
    final isar = await _isarService.isar;
    final todos = await isar.collection<Prestamo>().where().findAll();
    final filtrados = todos.where((p) => p.clienteId == clienteId).toList();
    filtrados.sort((a, b) => b.fechaCreacion.compareTo(a.fechaCreacion));
    return filtrados;
  }

  Future<bool> renovarPrestamo(
      Prestamo prestamoOriginal, double abono, Prestamo nuevoPrestamo) async {
    final isar = await _isarService.isar;
    final batch = _firestore.batch();
    bool success = false;

    // 1. Transacción Local
    await isar.writeTxn(() async {
      // A. Cerrar préstamo original
      prestamoOriginal.estado = EstadoPrestamo.renovado;
      prestamoOriginal.saldoPendiente = 0;
      prestamoOriginal.ultimaActualizacion = DateTime.now();

      // B. Preparar nuevo préstamo
      final count = await isar.collection<Prestamo>().count();
      nuevoPrestamo.codigo = 'P-${(count + 1).toString().padLeft(5, '0')}';
      if (nuevoPrestamo.id.isEmpty) {
        nuevoPrestamo.id = _firestore.collection('prestamos').doc().id;
      }
      nuevoPrestamo.ultimaActualizacion = DateTime.now();

      // C. Crear registro de renovación
      final renovacion = Renovacion()
        ..prestamoOriginal.value = prestamoOriginal
        ..prestamoNuevo.value = nuevoPrestamo
        ..abonoRealizado = abono;
      // ..fechaRenovacion = DateTime.now(); // Si el modelo lo soporta

      // Guardar todo
      await isar
          .collection<Prestamo>()
          .putAll([prestamoOriginal, nuevoPrestamo]);
      await isar.collection<Renovacion>().put(renovacion);

      // Guardar enlaces
      await nuevoPrestamo.cliente.save();
      await renovacion.prestamoOriginal.save();
      await renovacion.prestamoNuevo.save();

      success = true;
    });

    // 2. Transacción Cloud (Batch)
    if (success) {
      try {
        // Update Original
        final originalRef =
            _firestore.collection('prestamos').doc(prestamoOriginal.id);
        batch.update(originalRef, {
          'estado': EstadoPrestamo.renovado.name,
          'saldoPendiente': 0.0,
          'ultimaActualizacion': FieldValue.serverTimestamp(),
        });

        // Set Nuevo
        final nuevoRef =
            _firestore.collection('prestamos').doc(nuevoPrestamo.id);
        batch.set(nuevoRef, nuevoPrestamo.toFirestore());

        // Commit
        await batch.commit();
      } catch (e) {
        debugPrint('❌ Error en renovación Cloud: $e');
      }
    }

    return success;
  }

  // --- MÉTODOS DE SINCRONIZACIÓN ---

  Future<void> syncPrestamos(String? usuarioId) async {
    try {
      firestore.Query query = _firestore.collection('prestamos');

      if (usuarioId != null) {
        query = query.where('cobradorId', isEqualTo: usuarioId);
      }

      final snapshot = await query.get();
      final isar = await _isarService.isar;

      await isar.writeTxn(() async {
        for (var doc in snapshot.docs) {
          final p = Prestamo.fromFirestore(doc);

          // Reconstruir enlace con Cliente usando el ID
          if (p.clienteId.isNotEmpty) {
            final cliente =
                await isar.collection<Cliente>().get(fastHash(p.clienteId));
            if (cliente != null) {
              p.cliente.value = cliente;
            }
          }

          await isar.collection<Prestamo>().put(p);
          await p.cliente.save(); // Persistir el enlace
        }
      });
    } catch (e) {
      debugPrint('❌ Error sincronizando préstamos: $e');
    }
  }

  /// Obtiene los préstamos desde Firestore y los persiste en la BD local (Isar).
  ///
  /// Si se provee un [cobradorId], filtra los préstamos para ese cobrador.
  Future<void> sincronizarPrestamosDesdeNube({String? cobradorId}) async {
    try {
      firestore.Query query = _firestore.collection('prestamos');

      if (cobradorId != null && cobradorId.isNotEmpty) {
        query = query.where('cobradorId', isEqualTo: cobradorId);
      }

      final querySnapshot = await query.get();
      debugPrint(
          'Préstamos descargados desde la nube: ${querySnapshot.docs.length}');

      if (querySnapshot.docs.isEmpty) {
        return;
      }

      final prestamosDesdeNube =
          querySnapshot.docs.map((doc) => Prestamo.fromFirestore(doc)).toList();

      final isar = await _isarService.isar;

      await isar.writeTxn(() async {
        for (var pNube in prestamosDesdeNube) {
          final pLocal = await isar.prestamos.get(fastHash(pNube.id));

          // Validación de conflictos: Respetar cambios locales más recientes
          bool debeActualizar = true;
          if (pLocal != null &&
              pLocal.ultimaActualizacion != null &&
              pNube.ultimaActualizacion != null) {
            if (pLocal.ultimaActualizacion!
                .isAfter(pNube.ultimaActualizacion!)) {
              debeActualizar = false;
            }
          }

          if (debeActualizar) {
            // Reconstruir enlace con Cliente
            if (pNube.clienteId.isNotEmpty) {
              final cliente = await isar
                  .collection<Cliente>()
                  .get(fastHash(pNube.clienteId));
              if (cliente != null) {
                pNube.cliente.value = cliente;
              }
            }
            await isar.prestamos.put(pNube);
            await pNube.cliente.save();
          }
        }
      });
    } catch (e) {
      debugPrint('Error al sincronizar préstamos desde la nube: $e');
      rethrow;
    }
  }
}
