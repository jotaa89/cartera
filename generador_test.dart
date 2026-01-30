import 'dart:io';
import 'package:carteras/core/services/isar_service.dart';
import 'package:carteras/core/utils/datos_prueba.dart'; // Usar el path correcto
import 'package:carteras/data/models/cliente.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';

// Clase para ignorar errores de certificado SSL durante la descarga en pruebas
class DevHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void main() {
  // Inicializa el binding básico para tests
  TestWidgetsFlutterBinding.ensureInitialized();

  // Mockear path_provider para que Isar use una carpeta temporal
  // Esto evita el error "MissingPluginException" al correr sin dispositivo
  setUpAll(() async {
    // Habilitar descargas reales e IGNORAR errores de certificado (SSL)
    // Esto soluciona el HandshakeException en Windows
    HttpOverrides.global = DevHttpOverrides();

    // Descargar/Inicializar binarios de Isar (necesario para tests en PC)
    await Isar.initializeIsarCore(download: true);

    const MethodChannel('plugins.flutter.io/path_provider')
        .setMockMethodCallHandler((MethodCall methodCall) async {
      return Directory.systemTemp.createTempSync().path;
    });
  });

  test('Verificar generación de clientes únicos', () async {
    print('🚀 Iniciando prueba de generación de datos...');

    // 1. Inicializar Base de Datos
    // Esto usa la BD real del dispositivo/ventana, así que cuidado con los datos existentes
    await IsarService.instance.isar;

    // Opcional: Limpiar antes de probar (descomentar si se desea empezar de cero)
    // await IsarService.instance.limpiarBaseDatos();
    // await IsarService.instance.isar; // Reabrir tras limpiar

    // 2. Ejecutar la lógica de generación directamente
    const cantidadAProbar = 10;
    final creados = await DatosPrueba.generarClientes(
      cobradorId: 'test_admin_id',
      cantidad: cantidadAProbar,
      soloLocal: true, // Evitar uso de Firebase/Repositorio
    );

    // 3. Verificaciones (Asserts)
    expect(creados, cantidadAProbar,
        reason: 'Debería haber creado exactamente $cantidadAProbar clientes');

    // Usar Isar directamente para verificar (evita instanciar Repository que requiere Firebase)
    final isar = await IsarService.instance.isar;
    final clientes = await isar.clientes.where().findAll();

    // Verificar que los nombres no sean todos iguales (solución al Problema 1)
    final nombresUnicos = clientes.map((c) => c.nombre).toSet();

    print('📊 Total clientes en BD: ${clientes.length}');
    print('📊 Nombres únicos: ${nombresUnicos.length}');

    // Si hay 10 clientes, debería haber 10 nombres distintos (o muy cerca si el azar repite alguno, pero no todos)
    expect(nombresUnicos.length, greaterThan(1),
        reason: 'ERROR: Todos los clientes tienen el mismo nombre');

    print('✅ PRUEBA EXITOSA: Los clientes se generaron correctamente.');
  });
}
