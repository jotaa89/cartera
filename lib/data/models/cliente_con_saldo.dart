class ClienteConSaldo {
  final String id;
  final String nombre;
  final String cedula;
  final String telefono;
  double saldoTotal;
  DateTime fechaVencimiento;

  ClienteConSaldo({
    required this.id,
    required this.nombre,
    required this.cedula,
    required this.telefono,
    required this.saldoTotal,
    required this.fechaVencimiento,
  });

  // Getters auxiliares para lógica de UI
  bool get estaMora {
    final hoy = DateTime.now();
    final inicioHoy = DateTime(hoy.year, hoy.month, hoy.day);
    // Si la fecha de vencimiento es ANTES de hoy a las 00:00, está en mora
    return fechaVencimiento.isBefore(inicioHoy);
  }

  bool get debeHoy {
    final hoy = DateTime.now();
    final inicioHoy = DateTime(hoy.year, hoy.month, hoy.day);
    final finHoy = inicioHoy.add(const Duration(days: 1));
    // Si vence hoy (entre 00:00 hoy y 00:00 mañana)
    return fechaVencimiento
            .isAfter(inicioHoy.subtract(const Duration(seconds: 1))) &&
        fechaVencimiento.isBefore(finHoy);
  }
}
