import 'package:carteras/core/services/isar_service.dart';
import 'package:carteras/data/models/estado_especial.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';

class EstadoEspecialRepository {
  late Future<Isar> db;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  EstadoEspecialRepository() {
    db = IsarService.instance.isar;
  }

  Future<void> crear(EstadoEspecial estado) async {
    final isar = await db;

    // 1. Guardar Local
    await isar.writeTxn(() async {
      await isar.collection<EstadoEspecial>().put(estado);
    });

    // 2. Guardar en Nube (Fire & Forget)
    try {
      await _firestore
          .collection('estados_especiales')
          .doc(estado.id)
          .set(estado.toFirestore());
    } catch (e) {
      debugPrint('Error guardando EstadoEspecial en Firestore: $e');
    }
  }

  Future<List<EstadoEspecial>> listarPorCliente(String clienteId) async {
    final isar = await db;
    // Filtrado en memoria para evitar errores con métodos generados
    final todos = await isar.collection<EstadoEspecial>().where().findAll();
    final filtrados = todos.where((e) => e.clienteId == clienteId).toList();
    filtrados.sort((a, b) => b.fechaCreacion.compareTo(a.fechaCreacion));
    return filtrados;
  }

  Future<void> syncEstadosEspeciales() async {
    try {
      // Descargar todos los estados (considerar filtros por fecha/usuario en producción)
      final snapshot = await _firestore.collection('estados_especiales').get();
      final isar = await db;

      await isar.writeTxn(() async {
        for (var doc in snapshot.docs) {
          final estado = EstadoEspecial.fromFirestore(doc);
          await isar.collection<EstadoEspecial>().put(estado);
        }
      });
    } catch (e) {
      debugPrint('Error sincronizando estados especiales: $e');
    }
  }
}
