import 'package:carteras/core/services/isar_service.dart';
import 'package:carteras/data/models/fast_hash.dart';
import 'package:carteras/data/models/pago.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';

class PagoRepository {
  final firestore.FirebaseFirestore _firestore =
      firestore.FirebaseFirestore.instance;

  // --- MÉTODOS DE LECTURA ---

  Future<List<Pago>> getPagosByPrestamo(String prestamoId) async {
    final isar = await IsarService.instance.isar;
    return await isar
        .collection<Pago>()
        .filter() // Add .filter() here
        .prestamo((q) => q.idEqualTo(prestamoId))
        .findAll();
  }

  Future<Map<DateTime, Pago?>> obtenerHistorial31Dias(String prestamoId) async {
    final isar = await IsarService.instance.isar;
    final hoy = DateTime.now();
    final fechaInicio = hoy.subtract(const Duration(days: 30));

    final pagos = await isar
        .collection<Pago>()
        .filter()
        .prestamo((q) => q.idEqualTo(prestamoId))
        .fechaBetween(fechaInicio, hoy, includeLower: true, includeUpper: true)
        .findAll();

    final mapaPagos = {
      for (var p in pagos) DateTime(p.fecha.year, p.fecha.month, p.fecha.day): p
    };

    final historial = <DateTime, Pago?>{};
    for (int i = 0; i <= 30; i++) {
      final dia = DateTime(fechaInicio.year, fechaInicio.month, fechaInicio.day)
          .add(Duration(days: i));
      historial[dia] = mapaPagos[dia];
    }
    return historial;
  }

  Future<double> calcTotalMesCobrador(
      String cobradorId, int mes, int anio) async {
    final isar = await IsarService.instance.isar;
    final fechaInicio = DateTime(anio, mes, 1);
    final fechaFin = DateTime(anio, mes + 1, 0);

    final pagos = await isar
        .collection<Pago>()
        .filter()
        .prestamo((q) => q.cobradorIdEqualTo(cobradorId))
        .fechaBetween(fechaInicio, fechaFin)
        .findAll();

    return pagos.fold<double>(0.0, (sum, p) => sum + p.monto + p.moraExtra);
  }

  Future<List<Pago>> getPagosByCobradorAndFecha(
      String cobradorId, DateTime fecha) async {
    final isar = await IsarService.instance.isar;
    final inicioDia = DateTime(fecha.year, fecha.month, fecha.day);
    final finDia = inicioDia.add(const Duration(days: 1));

    return await isar
        .collection<Pago>()
        .filter()
        .prestamo((q) => q.cobradorIdEqualTo(cobradorId)) // Corrected line
        .fechaBetween(inicioDia, finDia, includeUpper: false)
        .findAll();
  }

  // --- MÉTODOS DE ESCRITURA Y SYNC ---

  Future<bool> registrar(
      String prestamoId, double monto, double moraExtra, String? notas) async {
    final isar = await IsarService.instance.isar;
    final batch = _firestore.batch();

    // Variables para mantener referencia fuera de la transacción
    Pago? nuevoPago;
    Prestamo? prestamo;

    try {
      // 1. Transacción Local (Rápida - Bloqueante)
      await isar.writeTxn(() async {
        prestamo = await isar.collection<Prestamo>().get(fastHash(prestamoId));
        if (prestamo == null) throw Exception('Préstamo no encontrado');

        // Actualizar saldo
        prestamo!.saldoPendiente -= (monto + moraExtra);
        if (prestamo!.saldoPendiente < 0) prestamo!.saldoPendiente = 0;

        if (prestamo!.saldoPendiente == 0) {
          prestamo!.estado = EstadoPrestamo.completado;
        }
        prestamo!.ultimaActualizacion = DateTime.now();

        nuevoPago = Pago(
          fecha: DateTime.now(),
          monto: monto,
          moraExtra: moraExtra,
          notas: notas,
        )
          ..id = _firestore.collection('pagos').doc().id // ID Cloud
          ..sincronizado = true; // Asumimos éxito optimista

        await isar.collection<Pago>().put(nuevoPago!);
        nuevoPago!.prestamo.value = prestamo;
        await nuevoPago!.prestamo.save();
        await isar.collection<Prestamo>().put(prestamo!);
      });
    } catch (e) {
      debugPrint('❌ Error en transacción local: $e');
      return false;
    }

    // Si llegamos aquí, la transacción local fue exitosa.
    // 2. Transacción Cloud (Asíncrona - No bloquea Isar)
    try {
      final prestamoRef = _firestore.collection('prestamos').doc(prestamoId);

      batch.update(prestamoRef, {
        'saldoPendiente': firestore.FieldValue.increment(-(monto + moraExtra)),
        'ultimaActualizacion': firestore.FieldValue.serverTimestamp(),
        if (prestamo!.saldoPendiente == 0)
          'estado': EstadoPrestamo.completado.name,
      });

      final pagoRef = _firestore.collection('pagos').doc(nuevoPago!.id);
      batch.set(pagoRef, {
        'id': nuevoPago!.id,
        'monto': monto,
        'moraExtra': moraExtra,
        'fecha': nuevoPago!.fecha.toIso8601String(),
        'notas': notas,
        'prestamoId': prestamoId,
        'cobradorId': prestamo!.cobradorId,
      });

      await batch.commit();
    } catch (e) {
      debugPrint('❌ Error al registrar pago en Cloud: $e');
      // Si falla cloud, marcamos como no sincronizado en una NUEVA transacción
      await isar.writeTxn(() async {
        if (nuevoPago != null) {
          nuevoPago!.sincronizado = false;
          await isar.collection<Pago>().put(nuevoPago!);
        }
      });
    }

    return true;
  }

  Future<void> syncPagos(String? usuarioId) async {
    final isar = await IsarService.instance.isar;

    try {
      // 1. SUBIDA
      final pagosPendientes = await isar
          .collection<Pago>()
          .filter()
          .sincronizadoEqualTo(false)
          .findAll();

      if (pagosPendientes.isNotEmpty) {
        final batch = _firestore.batch();

        for (var pago in pagosPendientes) {
          await pago.prestamo.load();
          final docRef = _firestore.collection('pagos').doc(pago.id);

          // Mapeo manual para asegurar compatibilidad
          final data = {
            'id': pago.id,
            'monto': pago.monto,
            'moraExtra': pago.moraExtra,
            'fecha': pago.fecha.toIso8601String(),
            'notas': pago.notas,
            'prestamoId': pago.prestamo.value?.id,
            'cobradorId': pago.prestamo.value?.cobradorId,
          };

          batch.set(docRef, data);
        }

        await batch.commit();

        await isar.writeTxn(() async {
          for (var pago in pagosPendientes) {
            pago.sincronizado = true;
            await isar.collection<Pago>().put(pago);
          }
        });
      }

      // 2. BAJADA
      final fechaLimite = DateTime.now().subtract(const Duration(days: 30));

      firestore.Query query = _firestore.collection('pagos').where('fecha',
          isGreaterThanOrEqualTo: fechaLimite.toIso8601String());

      final snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        await isar.writeTxn(() async {
          for (var doc in snapshot.docs) {
            final data = doc.data() as Map<String, dynamic>;

            // Mapeo manual inverso
            final pagoRemoto = Pago(
              fecha: DateTime.parse(data['fecha']),
              monto: (data['monto'] as num).toDouble(),
              moraExtra: (data['moraExtra'] as num).toDouble(),
              notas: data['notas'],
            )
              ..id = doc.id
              ..sincronizado = true;

            final prestamoId = data['prestamoId'] as String?;

            if (prestamoId != null) {
              final prestamo =
                  await isar.collection<Prestamo>().get(fastHash(prestamoId));
              if (prestamo != null) {
                pagoRemoto.prestamo.value = prestamo;
              }
            }

            await isar.collection<Pago>().put(pagoRemoto);
            await pagoRemoto.prestamo.save();
          }
        });
      }
    } catch (e) {
      debugPrint('Error en syncPagos: $e');
    }
  }
}
