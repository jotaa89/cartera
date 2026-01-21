// c:/Users/jemr1/Documents/carteras/test/core/utils/fecha_utils_test.dart
import 'package:carteras/core/utils/fecha_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FechaUtils Tests', () {
    // Pruebas para el año 2024, un año bisiesto.
    final festivos2024 = FechaUtils.festivosColombia(2024);

    test('esFestivo() should return true for fixed holidays', () {
      expect(FechaUtils.esFestivo(DateTime(2024, 1, 1)), isTrue,
          reason: '1 de Enero es festivo');
      expect(FechaUtils.esFestivo(DateTime(2024, 5, 1)), isTrue,
          reason: '1 de Mayo es festivo');
      expect(FechaUtils.esFestivo(DateTime(2024, 12, 25)), isTrue,
          reason: '25 de Diciembre es festivo');
    });

    test('esFestivo() should return true for moved holidays (Ley Emiliani)',
        () {
      // Reyes Magos (6 de Enero) se mueve al lunes 8
      expect(FechaUtils.esFestivo(DateTime(2024, 1, 8)), isTrue);
      // San José (19 de Marzo) se mueve al lunes 25
      expect(FechaUtils.esFestivo(DateTime(2024, 3, 25)), isTrue);
    });

    test('esFestivo() should return true for calculated religious holidays',
        () {
      // Jueves Santo 2024
      expect(FechaUtils.esFestivo(DateTime(2024, 3, 28)), isTrue);
      // Viernes Santo 2024
      expect(FechaUtils.esFestivo(DateTime(2024, 3, 29)), isTrue);
      // Corpus Christi 2024 (se mueve a lunes 3 de Junio)
      expect(FechaUtils.esFestivo(DateTime(2024, 6, 3)), isTrue);
    });

    test('esFestivo() should return false for non-holidays', () {
      expect(FechaUtils.esFestivo(DateTime(2024, 1, 2)), isFalse);
      expect(FechaUtils.esFestivo(DateTime(2024, 10, 31)), isFalse);
    });

    test('festivosColombia() should return the correct number of holidays', () {
      // Colombia tiene 18 festivos al año.
      expect(festivos2024.length, 18);
    });

    group('calcFechaVenc()', () {
      test('should calculate vencimiento with no weekends or holidays', () {
        final inicio = DateTime(2024, 2, 5); // Lunes
        final esperado = DateTime(2024, 3, 1); // 25 días hábiles después
        expect(FechaUtils.calcFechaVenc(inicio, 20), esperado);
      });

      test('should skip Sundays', () {
        final inicio = DateTime(2024, 2, 9); // Viernes
        // 2 días hábiles después debería ser Martes 13, saltando Dom 11.
        final esperado = DateTime(2024, 2, 13);
        expect(FechaUtils.calcFechaVenc(inicio, 2), esperado);
      });

      test('should skip holidays', () {
        final inicio = DateTime(2024, 4, 30); // Martes
        // 2 días hábiles después debería ser Viernes 3, saltando festivo del 1 de Mayo.
        final esperado = DateTime(2024, 5, 3);
        expect(FechaUtils.calcFechaVenc(inicio, 2), esperado);
      });

      test('should skip long weekends (holiday + sunday)', () {
        final inicio = DateTime(2024, 6, 28); // Viernes
        // 2 días hábiles después debería ser Miércoles 3 de Julio.
        // Salta: Sáb 29, Dom 30, Lun 1 (Festivo San Pedro y San Pablo)
        final esperado = DateTime(2024, 7, 2);
        expect(FechaUtils.calcFechaVenc(inicio, 2), esperado);
      });
    });

    group('diasMora()', () {
      final hoy = DateTime.now();

      test('should return 0 for a future due date', () {
        final vencimiento = hoy.add(const Duration(days: 5));
        expect(FechaUtils.diasMora(vencimiento), 0);
      });

      test('should return 0 for today due date', () {
        expect(FechaUtils.diasMora(hoy), 0);
      });

      test('should return positive value for a past due date', () {
        final vencimiento = hoy.subtract(const Duration(days: 5));
        expect(FechaUtils.diasMora(vencimiento), 5);
      });
    });
  });
}
