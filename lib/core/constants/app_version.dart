enum AppVersion { basica, estandar, premium }

enum AppFeature {
  exportPDF,
  exportExcel,
  dashboard,
  estadisticas,
  analisisAvanzado
}

class LimitesUsuarios {
  final int maxAdmins;
  final int maxCobradores;
  final int? maxClientes;

  const LimitesUsuarios(
      {required this.maxAdmins, required this.maxCobradores, this.maxClientes});
}

const int BASICA_MAX_USR = 8;
const int ESTANDAR_MAX_USR = 17;
const int PREMIUM_MAX_USR = 50;
