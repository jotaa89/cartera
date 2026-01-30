import 'package:carteras/data/models/cliente.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Cliente Model - Estructura Definitiva', () {
    test('Debe tener los 14 campos requeridos y permitir nulos en opcionales',
        () {
      final cliente = Cliente();

      // 1. Campos Obligatorios (Inicializados por defecto o requeridos)
      cliente.nombre = 'Juan Perez';
      cliente.telefono = '3001234567';
      cliente.cedula = '12345678';
      cliente.direccion = 'Calle Falsa 123';
      cliente.barrio = 'Centro';

      // Verificación de campos obligatorios
      expect(cliente.nombre, isNotEmpty);
      expect(cliente.telefono, isNotEmpty);
      expect(cliente.cedula, isNotEmpty);
      expect(cliente.direccion, isNotEmpty);
      expect(cliente.barrio, isNotEmpty);

      // 2. Campos Opcionales (Deben ser null inicialmente)
      expect(cliente.cedulaFrenteUrl, isNull);
      expect(cliente.cedulaDorsoUrl, isNull);
      expect(cliente.nombreCodeudor, isNull);
      expect(cliente.telefonoCodeudor, isNull);
      expect(cliente.cedulaCodeudor, isNull);
      expect(cliente.cedulaCodeudorFrenteUrl, isNull);
      expect(cliente.cedulaCodeudorDorsoUrl, isNull);
      expect(cliente.nombreReferencia1, isNull);
      expect(cliente.telefonoReferencia1, isNull);
      expect(cliente.nombreReferencia2, isNull);
      expect(cliente.telefonoReferencia2, isNull);
    });

    test('Debe asignar correctamente las URLs de cédulas', () {
      final cliente = Cliente()
        ..cedula = '1010'
        ..cedulaFrenteUrl = 'https://picsum.photos/seed/1010_frente/600/400'
        ..cedulaDorsoUrl = 'https://picsum.photos/seed/1010_dorso/600/400';

      expect(cliente.cedulaFrenteUrl, contains('1010_frente'));
      expect(cliente.cedulaDorsoUrl, contains('1010_dorso'));
    });

    test('Debe serializar a Firestore correctamente con la nueva estructura',
        () {
      final cliente = Cliente()
        ..nombre = 'Test User'
        ..cedula = '999'
        ..direccion = 'Av Siempre Viva'
        ..barrio = 'Springfield'
        ..telefono = '555'
        ..cedulaFrenteUrl = 'url_frente'
        ..nombreCodeudor = 'Codeudor Test';

      final map = cliente.toFirestore();

      // Verificar existencia de claves nuevas
      expect(map.containsKey('direccion'), true);
      expect(map.containsKey('barrio'), true);
      expect(map.containsKey('cedulaFrenteUrl'), true);
      expect(map.containsKey('cedulaDorsoUrl'), true);
      expect(map.containsKey('cedulaCodeudorFrenteUrl'), true);

      // Verificar que NO existen claves viejas
      expect(map.containsKey('foto'), false);
      expect(map.containsKey('fotoCasa'), false);
      expect(map.containsKey('relacionReferencia1'), false);

      // Verificar valores
      expect(map['nombre'], 'Test User');
      expect(map['direccion'], 'Av Siempre Viva');
      expect(map['cedulaFrenteUrl'], 'url_frente');
      expect(map['nombreCodeudor'], 'Codeudor Test');
      // Opcionales no asignados deben ser null
      expect(map['cedulaDorsoUrl'], null);
    });
  });
}
