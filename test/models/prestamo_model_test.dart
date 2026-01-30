import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/data/models/pago.dart';
import 'package:carteras/data/models/renovacion.dart';
import 'package:carteras/data/models/estado_especial.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'dart:io';

void main() {
  late Isar isar;
  late Usuario admin;
  late Usuario cobrador;
  late Cliente cliente;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await Isar.initializeIsarCore(download: true);

    final dir = Directory.systemTemp.createTempSync('isar_prestamo_test_');
    isar = await Isar.open(
      [
        ClienteSchema,
        PrestamoSchema,
        UsuarioSchema,
        EstadoEspecialSchema,
        PagoSchema,
        RenovacionSchema,
      ], // Esquemas necesarios
      directory: dir.path,
      name: 'test_prestamo_model',
    );
  });

  tearDownAll(() async {
    await isar.close(deleteFromDisk: true);
  });

  // Prepara datos mock antes de cada test para asegurar un entorno limpio.
  setUp(() async {
    admin = Usuario()
      ..id = 'admin-id'
      ..nombre = 'Admin User'
      ..pinHash = 'hash_simulado_para_admin' // Corregido
      ..rol = RolUsuario.admin
      ..activo = true
      ..fechaCreacion = DateTime.now();

    cobrador = Usuario()
      ..id = 'cobrador-id'
      ..nombre = 'Cobrador User'
      ..pinHash = 'hash_simulado_para_cobrador' // Corregido
      ..rol = RolUsuario.cobrador
      ..activo = true
      ..fechaCreacion = DateTime.now();

    cliente = Cliente()
      ..id = 'cliente-id'
      ..codigo = 'CLT-001'
      ..nombre = 'Test Client'
      ..cedula = '123456789'
      ..telefono = '3001234567'
      ..direccion = 'Calle Falsa 123'
      ..barrio = 'Centro';

    await isar.writeTxn(() async {
      await isar.clear(); // Limpia la BD
      await isar.usuarios.putAll([admin, cobrador]);
      await isar.clientes.put(cliente);
    });
  });

  group('Creación de Préstamos', () {
    test('Un administrador puede crear un préstamo para un cobrador', () async {
      final prestamo = Prestamo()
        ..id = 'prestamo-admin-01'
        ..codigo = 'PRS-001'
        ..capital = 100000
        ..tipoPrestamo = TipoPrestamo.diario
        ..tasaInteres = 0.2
        ..cuotaDiaria = 5000
        ..fechaInicio = DateTime.now()
        ..fechaPrestamo = DateTime.now()
        ..fechaVencimiento = DateTime.now().add(const Duration(days: 30))
        ..diasPlazo = 30
        ..saldoPendiente = 120000
        ..estado = EstadoPrestamo.activo
        ..clienteId = cliente.id // Asignado al cliente de prueba
        ..cobradorId = cobrador.id; // Creado por admin, asignado a cobrador

      // Guardar el préstamo
      await isar.writeTxn(() async {
        await isar.prestamos.put(prestamo);
      });

      // Verificar
      final prestamoGuardado = await isar.prestamos.get(prestamo.isarId);
      expect(prestamoGuardado, isNotNull);
      expect(prestamoGuardado!.cobradorId, equals(cobrador.id));
      expect(prestamoGuardado.clienteId, equals(cliente.id));
    });

    test('Un cobrador puede crear un préstamo para su propia cartera',
        () async {
      final prestamo = Prestamo()
        ..id = 'prestamo-cobrador-01'
        ..codigo = 'PRS-002'
        ..capital = 50000
        ..tipoPrestamo = TipoPrestamo.diario
        ..tasaInteres = 0.2
        ..cuotaDiaria = 2500
        ..fechaInicio = DateTime.now()
        ..fechaPrestamo = DateTime.now()
        ..fechaVencimiento = DateTime.now().add(const Duration(days: 30))
        ..diasPlazo = 30
        ..saldoPendiente = 60000
        ..estado = EstadoPrestamo.activo
        ..clienteId = cliente.id // Asignado al cliente de prueba
        ..cobradorId = cobrador.id; // Creado por el cobrador para sí mismo

      // Guardar el préstamo
      await isar.writeTxn(() async {
        await isar.prestamos.put(prestamo);
      });

      // Verificar
      final prestamoGuardado = await isar.prestamos.get(prestamo.isarId);
      expect(prestamoGuardado, isNotNull);
      expect(prestamoGuardado!.cobradorId, equals(cobrador.id));
      expect(prestamoGuardado.clienteId, equals(cliente.id));
    });
  });
}
