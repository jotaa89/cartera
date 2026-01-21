// c:/Users/jemr1/Documents/carteras/test/presentation/widgets/prestamo_card_test.dart
import 'package:carteras/core/utils/formatters.dart';
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/presentation/widgets/estado_indicador.dart';
import 'package:carteras/presentation/widgets/prestamo_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PrestamoCard Widget Tests', () {
    // 1. Crear datos de prueba
    final clienteDePrueba =
        Cliente() // Use default constructor and assign properties
          ..id = '1' // Changed to String
          ..nombre = 'Juan Perez'
          ..cedula = ''
          ..telefono = ''
          ..direccion = ''
          ..sector = ''
          ..ref1Nombre = ''
          ..ref1Tel = ''
          ..ref2Nombre = ''
          ..ref2Tel = '';

    final prestamoDePrueba = Prestamo()
      ..id = '101'
      ..capital = 500000
      ..cuotaDiaria = 25000
      ..saldoPendiente = 250000
      ..estado = EstadoPrestamo.activo
      ..fechaInicio = DateTime.now().subtract(const Duration(days: 10))
      ..fechaVencimiento = DateTime.now().add(const Duration(days: 15));

    // Enlazar el cliente al préstamo
    prestamoDePrueba.cliente.value = clienteDePrueba;

    testWidgets('Muestra la información del préstamo correctamente',
        (WidgetTester tester) async {
      // 2. Construir el widget
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrestamoCard(
              prestamo: prestamoDePrueba,
              onTap: () {},
            ),
          ),
        ),
      );

      // 3. Verificar que la información se muestra
      expect(find.text('Juan Perez'), findsOneWidget);
      expect(
          find.text('Cuota: ${Formatters.formatMoney(25000)}'), findsOneWidget);
      expect(find.text('Saldo: ${Formatters.formatMoney(250000)}'),
          findsOneWidget);
      expect(find.byType(EstadoIndicador), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('Llama a onTap cuando se presiona la tarjeta',
        (WidgetTester tester) async {
      bool fuePresionado = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrestamoCard(
                prestamo: prestamoDePrueba, onTap: () => fuePresionado = true),
          ),
        ),
      );

      await tester.tap(find.byType(PrestamoCard));
      await tester.pump();

      expect(fuePresionado, isTrue);
    });
  });
}
