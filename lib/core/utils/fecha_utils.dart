class FechaUtils {
  // Festivos fijos: Día, Mes
  static const List<Map<String, int>> _festivosFijos = [
    {'d': 1, 'm': 1}, // Año Nuevo
    {'d': 1, 'm': 5}, // Día del Trabajo
    {'d': 20, 'm': 7}, // Independencia
    {'d': 7, 'm': 8}, // Batalla de Boyacá
    {'d': 8, 'm': 12}, // Inmaculada Concepción
    {'d': 25, 'm': 12}, // Navidad
  ];

  // Festivos que se mueven al siguiente lunes (Ley Emiliani): Día, Mes
  static const List<Map<String, int>> _festivosEmiliani = [
    {'d': 6, 'm': 1}, // Reyes Magos
    {'d': 19, 'm': 3}, // San José
    {'d': 29, 'm': 6}, // San Pedro y San Pablo
    {'d': 15, 'm': 8}, // Asunción
    {'d': 12, 'm': 10}, // Raza
    {'d': 1, 'm': 11}, // Todos los Santos
    {'d': 11, 'm': 11}, // Independencia Cartagena
  ];

  /// Calcula la fecha de vencimiento sumando días hábiles (excluye domingos y festivos)
  static DateTime calcFechaVenc(DateTime fechaInicio, int diasPlazo) {
    DateTime fecha = fechaInicio;
    int diasHabiles = 0;

    while (diasHabiles < diasPlazo) {
      fecha = fecha.add(const Duration(days: 1));
      // Si no es domingo (7) ni festivo, cuenta como día hábil
      if (fecha.weekday != 7 && !esFestivo(fecha)) {
        diasHabiles++;
      }
    }
    return fecha;
  }

  static int diasMora(DateTime fechaVencimiento) {
    final hoy = DateTime.now();
    final vencimiento = DateTime(
        fechaVencimiento.year, fechaVencimiento.month, fechaVencimiento.day);
    final fechaHoy = DateTime(hoy.year, hoy.month, hoy.day);

    if (fechaHoy.isAfter(vencimiento)) {
      return fechaHoy.difference(vencimiento).inDays;
    }
    return 0;
  }

  static bool esFestivo(DateTime fecha) {
    // Verificar festivos fijos
    for (var f in _festivosFijos) {
      if (fecha.day == f['d'] && fecha.month == f['m']) return true;
    }

    // Calcular festivos del año para verificar móviles y religiosos
    final festivosAnio = festivosColombia(fecha.year);
    for (var f in festivosAnio) {
      if (f.year == fecha.year &&
          f.month == fecha.month &&
          f.day == fecha.day) {
        return true;
      }
    }

    return false;
  }

  static List<DateTime> festivosColombia(int anio) {
    List<DateTime> festivos = [];

    // 1. Fijos
    for (var f in _festivosFijos) {
      festivos.add(DateTime(anio, f['m']!, f['d']!));
    }

    // 2. Emiliani (se mueven al lunes siguiente)
    for (var f in _festivosEmiliani) {
      festivos.add(_moverALunes(DateTime(anio, f['m']!, f['d']!)));
    }

    // 3. Religiosos (basados en Pascua)
    final pascua = _calcularPascua(anio);
    festivos.add(pascua.subtract(const Duration(days: 3))); // Jueves Santo
    festivos.add(pascua.subtract(const Duration(days: 2))); // Viernes Santo
    festivos.add(
        _moverALunes(pascua.add(const Duration(days: 43)))); // Ascensión (+43)
    festivos.add(_moverALunes(
        pascua.add(const Duration(days: 64)))); // Corpus Christi (+64)
    festivos.add(_moverALunes(
        pascua.add(const Duration(days: 71)))); // Sagrado Corazón (+71)

    return festivos;
  }

  static DateTime _moverALunes(DateTime fecha) {
    if (fecha.weekday == 1) return fecha; // Ya es lunes
    // Mueve al siguiente lunes
    return fecha.add(Duration(days: 8 - fecha.weekday));
  }

  static DateTime _calcularPascua(int anio) {
    final a = anio % 19;
    final b = anio ~/ 100;
    final c = anio % 100;
    final d = b ~/ 4;
    final e = b % 4;
    final f = (b + 8) ~/ 25;
    final g = (b - f + 1) ~/ 3;
    final h = (19 * a + b - d - g + 15) % 30;
    final i = c ~/ 4;
    final k = c % 4;
    final l = (32 + 2 * e + 2 * i - h - k) % 7;
    final m = (a + 11 * h + 22 * l) ~/ 451;
    final month = (h + l - 7 * m + 114) ~/ 31;
    final day = ((h + l - 7 * m + 114) % 31) + 1;
    return DateTime(anio, month, day);
  }
}
