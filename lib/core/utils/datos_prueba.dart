import 'dart:math';
import '../../data/models/cliente.dart';
import '../services/isar_service.dart';

class DatosPrueba {
  static final _random = Random();

  static final List<String> _nombres = [
    'Juan Pérez García',
    'María López Rodríguez',
    'Carlos Martínez Sánchez',
    'Ana García Fernández',
    'Pedro Rodríguez López',
    'Laura Sánchez Martínez',
    'Diego Fernández García',
    'Sofía González Pérez',
    'Andrés Ramírez Torres',
    'Camila Torres Ramírez',
    'Miguel Ángel Castro',
    'Valentina Morales Cruz',
    'Santiago Vargas Silva',
    'Isabella Rojas Mendoza',
    'Sebastián Ortiz Reyes',
    'Mariana Herrera Díaz',
    'Mateo Castillo Ruiz',
    'Lucía Jiménez Gómez',
    'Daniel Moreno Álvarez',
    'Gabriela Romero Núñez',
  ];

  static final List<String> _calles = [
    'Calle',
    'Carrera',
    'Avenida',
    'Diagonal',
    'Transversal',
  ];

  static final List<String> _barrios = [
    'Centro',
    'Norte',
    'Sur',
    'Este',
    'Oeste',
    'La Floresta',
    'El Poblado',
    'Laureles',
    'Belén',
    'Robledo',
    'Castilla',
    'Manrique',
    'Aranjuez',
    'Villa Hermosa',
    'Buenos Aires',
  ];

  /// Genera N clientes de prueba con datos aleatorios
  static Future<int> generarClientes({
    required String cobradorId,
    int cantidad = 10,
    bool soloLocal = false,
  }) async {
    final isar = await IsarService.instance.isar;
    int creados = 0;

    for (int i = 0; i < cantidad; i++) {
      final cedula = _generarCedula();

      // ✅ CREACIÓN CORRECTA DEL CLIENTE
      final cliente = Cliente()
        // --- CORRECCIÓN: Asignar IDs y metadatos únicos ---
        ..id = '${DateTime.now().millisecondsSinceEpoch}-$i'
        ..codigo = 'TEST-${i.toString().padLeft(4, '0')}'
        ..cobradorId = cobradorId
        ..fechaCreacion = DateTime.now()
        ..nombre = _nombres[_random.nextInt(_nombres.length)]
        ..telefono = _generarTelefono()
        ..cedula = cedula
        ..direccion = _generarDireccion()
        ..barrio = _barrios[_random.nextInt(_barrios.length)]
        ..cedulaFrenteUrl =
            'https://picsum.photos/seed/${cedula}_frente/600/400'
        ..cedulaDorsoUrl = 'https://picsum.photos/seed/${cedula}_dorso/600/400';

      // ✅ CODEUDOR (30% probabilidad)
      if (_random.nextDouble() < 0.3) {
        final cedulaCodeudor = _generarCedula();
        cliente
          ..nombreCodeudor = _nombres[_random.nextInt(_nombres.length)]
          ..telefonoCodeudor = _generarTelefono()
          ..cedulaCodeudor = cedulaCodeudor
          ..cedulaCodeudorFrenteUrl =
              'https://picsum.photos/seed/${cedulaCodeudor}_frente/600/400'
          ..cedulaCodeudorDorsoUrl =
              'https://picsum.photos/seed/${cedulaCodeudor}_dorso/600/400';
      }

      // ✅ REFERENCIAS (siempre primera, 50% segunda)
      cliente
        ..nombreReferencia1 = _nombres[_random.nextInt(_nombres.length)]
        ..telefonoReferencia1 = _generarTelefono();

      if (_random.nextDouble() < 0.5) {
        cliente
          ..nombreReferencia2 = _nombres[_random.nextInt(_nombres.length)]
          ..telefonoReferencia2 = _generarTelefono();
      }

      // Guardar en base de datos
      await isar.writeTxn(() async {
        await isar.clientes.put(cliente);
      });

      print('✅ Cliente ${i + 1}/$cantidad generado: ${cliente.nombre}');
      creados++;
    }

    return creados;
  }

  /// Genera una cédula aleatoria de 8 dígitos
  static String _generarCedula() {
    return (10000000 + _random.nextInt(90000000)).toString();
  }

  /// Genera un teléfono celular colombiano (10 dígitos)
  static String _generarTelefono() {
    final prefijos = [
      '300',
      '301',
      '302',
      '310',
      '311',
      '312',
      '313',
      '314',
      '315',
      '316',
      '317',
      '318',
      '319',
      '320',
      '321',
      '322',
      '323',
      '324',
      '350',
      '351'
    ];
    final prefijo = prefijos[_random.nextInt(prefijos.length)];
    final numero = (1000000 + _random.nextInt(9000000)).toString();
    return '$prefijo$numero';
  }

  /// Genera una dirección con formato colombiano
  static String _generarDireccion() {
    final tipo = _calles[_random.nextInt(_calles.length)];
    final numero1 = _random.nextInt(100) + 1;
    final numero2 = _random.nextInt(100) + 1;
    final numero3 = _random.nextInt(200) + 1;
    return '$tipo $numero1 #$numero2-$numero3';
  }
}
