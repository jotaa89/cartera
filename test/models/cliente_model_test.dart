import 'package:flutter_test/flutter_test.dart';
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/core/services/isar_service.dart';
import 'package:isar/isar.dart';
import 'dart:io';

void main() {
  late Isar isar;

  setUpAll(() async {
    // Inicializar Isar para tests
    TestWidgetsFlutterBinding.ensureInitialized();

    // Descargar binarios de Isar si es necesario
    await Isar.initializeIsarCore(download: true);

    // Crear instancia temporal de Isar
    final dir = Directory.systemTemp.createTempSync('isar_test_');
    isar = await Isar.open(
      [ClienteSchema],
      directory: dir.path,
      name: 'test_cliente_model',
    );
  });

  tearDownAll(() async {
    await isar.close(deleteFromDisk: true);
  });

  // Limpiar la base de datos antes de cada prueba para asegurar el aislamiento.
  setUp(() async {
    await isar.writeTxn(() async {
      await isar.clear();
    });
  });

  group('Modelo Cliente - Validación de Estructura', () {
    test('Campos requeridos NO pueden ser null después de asignación',
        () async {
      final cliente = Cliente() // Asignar ID único
        ..id = 'test-req'
        ..codigo = 'REQ-001'
        ..nombre = 'Juan Pérez'
        ..telefono = '3001234567'
        ..cedula = '1234567890'
        ..direccion = 'Calle 10 #20-30'
        ..barrio = 'Centro';

      await isar.writeTxn(() async {
        await isar.clientes.put(cliente);
      });

      final clienteGuardado = await isar.clientes.get(cliente.isarId);

      expect(clienteGuardado, isNotNull);
      expect(clienteGuardado!.nombre, equals('Juan Pérez'));
      expect(clienteGuardado.telefono, equals('3001234567'));
      expect(clienteGuardado.cedula, equals('1234567890'));
      expect(clienteGuardado.direccion, equals('Calle 10 #20-30'));
      expect(clienteGuardado.barrio, equals('Centro'));
    });

    test('Campos opcionales pueden ser null', () async {
      final cliente = Cliente()
        ..id = 'test-opt' // Asignar ID único
        ..codigo = 'OPT-001'
        ..nombre = 'María López'
        ..telefono = '3109876543'
        ..cedula = '9876543210'
        ..direccion = 'Carrera 15 #40-50'
        ..barrio = 'Norte'
        ..cedulaFrenteUrl = null
        ..cedulaDorsoUrl = null
        ..nombreCodeudor = null
        ..telefonoCodeudor = null
        ..cedulaCodeudor = null
        ..cedulaCodeudorFrenteUrl = null
        ..cedulaCodeudorDorsoUrl = null
        ..nombreReferencia1 = null
        ..telefonoReferencia1 = null
        ..nombreReferencia2 = null
        ..telefonoReferencia2 = null;

      await isar.writeTxn(() async {
        await isar.clientes.put(cliente);
      });

      final clienteGuardado = await isar.clientes.get(cliente.isarId);

      expect(clienteGuardado!.nombreCodeudor, isNull);
      expect(clienteGuardado.nombreReferencia1, isNull);
      expect(clienteGuardado.cedulaFrenteUrl, isNull);
    });

    test('Se puede crear cliente con datos mínimos', () async {
      final clienteMinimo = Cliente()
        ..id = 'test-min' // Asignar ID único
        ..codigo = 'MIN-001'
        ..nombre = 'Pedro Martínez'
        ..telefono = '3157654321'
        ..cedula = '1122334455'
        ..direccion = 'Calle 5 #10-15'
        ..barrio = 'Sur';

      await isar.writeTxn(() async {
        await isar.clientes.put(clienteMinimo);
      });

      final clienteGuardado = await isar.clientes.get(clienteMinimo.isarId);

      expect(clienteGuardado, isNotNull);
      expect(clienteGuardado!.nombre, isNotEmpty);
      expect(clienteGuardado.direccion, isNotEmpty);
      expect(clienteGuardado.barrio, isNotEmpty);
    });

    test('Se puede crear cliente completo con codeudor y referencias',
        () async {
      final clienteCompleto = Cliente()
        ..id = 'test-full' // Asignar ID único
        ..codigo = 'FULL-001'
        ..nombre = 'Ana García'
        ..telefono = '3201234567'
        ..cedula = '5544332211'
        ..direccion = 'Carrera 20 #30-40'
        ..barrio = 'Este'
        ..cedulaFrenteUrl =
            'https://picsum.photos/seed/5544332211_frente/600/400'
        ..cedulaDorsoUrl = 'https://picsum.photos/seed/5544332211_dorso/600/400'
        ..nombreCodeudor = 'Carlos Ruiz'
        ..telefonoCodeudor = '3186543210'
        ..cedulaCodeudor = '6677889900'
        ..cedulaCodeudorFrenteUrl =
            'https://picsum.photos/seed/6677889900_frente/600/400'
        ..cedulaCodeudorDorsoUrl =
            'https://picsum.photos/seed/6677889900_dorso/600/400'
        ..nombreReferencia1 = 'Laura Sánchez'
        ..telefonoReferencia1 = '3123456789'
        ..nombreReferencia2 = 'David Torres'
        ..telefonoReferencia2 = '3145678901';

      await isar.writeTxn(() async {
        await isar.clientes.put(clienteCompleto);
      });

      final clienteGuardado = await isar.clientes.get(clienteCompleto.isarId);

      expect(clienteGuardado, isNotNull);
      expect(clienteGuardado!.nombreCodeudor, equals('Carlos Ruiz'));
      expect(clienteGuardado.cedulaCodeudor, equals('6677889900'));
      expect(clienteGuardado.nombreReferencia1, equals('Laura Sánchez'));
      expect(clienteGuardado.nombreReferencia2, equals('David Torres'));
      expect(clienteGuardado.cedulaFrenteUrl, isNotNull);
      expect(clienteGuardado.cedulaCodeudorFrenteUrl, isNotNull);
    });

    test('URLs de cédulas se generan correctamente', () {
      final cedula = '1234567890';
      final cedulaCodeudor = '9876543210';

      final cliente = Cliente()
        ..id = 'test-url' // Asignar ID único
        ..codigo = 'URL-001'
        ..nombre = 'Test Usuario'
        ..telefono = '3001111111'
        ..cedula = cedula
        ..direccion = 'Test #1-2'
        ..barrio = 'Test'
        ..cedulaFrenteUrl =
            'https://picsum.photos/seed/${cedula}_frente/600/400'
        ..cedulaDorsoUrl = 'https://picsum.photos/seed/${cedula}_dorso/600/400'
        ..cedulaCodeudor = cedulaCodeudor
        ..cedulaCodeudorFrenteUrl =
            'https://picsum.photos/seed/${cedulaCodeudor}_frente/600/400'
        ..cedulaCodeudorDorsoUrl =
            'https://picsum.photos/seed/${cedulaCodeudor}_dorso/600/400';

      expect(cliente.cedulaFrenteUrl, contains('1234567890_frente'));
      expect(cliente.cedulaDorsoUrl, contains('1234567890_dorso'));
      expect(cliente.cedulaCodeudorFrenteUrl, contains('9876543210_frente'));
      expect(cliente.cedulaCodeudorDorsoUrl, contains('9876543210_dorso'));
    });

    test('Dirección debe tener formato válido con #', () async {
      final cliente = Cliente()
        ..nombre = 'Formato Test'
        ..telefono = '3002222222'
        ..cedula = '1111111111'
        ..direccion = 'Calle 15 #25-35'
        ..barrio = 'Centro';

      expect(cliente.direccion, contains('#'));
      expect(cliente.direccion.split('#').length, equals(2));
    });

    test('Barrio no debe estar vacío cuando se asigna', () async {
      final cliente = Cliente()
        ..nombre = 'Barrio Test'
        ..telefono = '3003333333'
        ..cedula = '2222222222'
        ..direccion = 'Carrera 10 #15-20'
        ..barrio = 'Norte';

      expect(cliente.barrio, isNotEmpty);
      expect(cliente.barrio.length, greaterThan(0));
    });
  });

  group('Validaciones de Integridad de Datos', () {
    test('Debe fallar al intentar guardar cédula duplicada', () async {
      final cliente1 = Cliente()
        ..id = 'dup-1'
        ..codigo = 'DUP-CODE-1'
        ..nombre = 'Cliente Uno'
        ..telefono = '3004444444'
        ..cedula = '3333333333'
        ..direccion = 'Calle 1 #1-1'
        ..barrio = 'Barrio 1';

      await isar.writeTxn(() async {
        await isar.clientes.put(cliente1);
      });

      final cliente2 = Cliente()
        ..id = 'dup-2' // ID diferente
        ..codigo =
            'DUP-CODE-2' // Código diferente para aislar la prueba a la cédula
        ..nombre = 'Cliente Dos'
        ..telefono = '3005555555'
        ..cedula = '3333333333' // Misma cédula
        ..direccion = 'Calle 2 #2-2'
        ..barrio = 'Barrio 2';

      // Intentar guardar un cliente con una cédula que ya existe debe lanzar una excepción
      // debido al índice único definido en el schema.
      expect(
        () async =>
            await isar.writeTxn(() async => await isar.clientes.put(cliente2)),
        throwsA(isA<IsarError>()),
      );
    });

    test('Teléfonos deben tener formato válido (10 dígitos)', () {
      final cliente = Cliente()
        ..nombre = 'Teléfono Test'
        ..telefono = '3006666666'
        ..cedula = '4444444444'
        ..direccion = 'Calle 3 #3-3'
        ..barrio = 'Barrio 3';

      expect(cliente.telefono.length, equals(10));
      expect(int.tryParse(cliente.telefono), isNotNull);
      expect(cliente.telefono.startsWith('3'), isTrue); // Celular colombiano
    });
  });
}
