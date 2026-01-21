class Validators {
  static String? validarCedula(String? value) {
    if (value == null || value.isEmpty) {
      return 'La cédula es requerida';
    }
    if (value.length < 5) {
      return 'Cédula inválida (muy corta)';
    }
    return null;
  }

  static String? validarTelefono(String? value) {
    if (value == null || value.isEmpty) {
      return 'El teléfono es requerido';
    }
    if (value.length < 7) {
      return 'Teléfono inválido (mínimo 7 dígitos)';
    }
    return null;
  }

  static String? validarMonto(String? value) {
    if (value == null || value.isEmpty) return 'Requerido';
    // Eliminar comas o símbolos si se usan formateadores visuales
    final cleanValue = value.replaceAll(',', '').replaceAll('\$', '').trim();
    final n = double.tryParse(cleanValue);
    if (n == null || n <= 0) return 'Monto inválido';
    return null;
  }
}
