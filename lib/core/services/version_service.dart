import '../constants/app_version.dart';

class VersionService {
  static AppVersion _currentVersion = AppVersion.basica;

  static final Map<AppVersion, LimitesUsuarios> _limites = {
    AppVersion.basica: const LimitesUsuarios(maxAdmins: 2, maxCobradores: 8),
    AppVersion.estandar: const LimitesUsuarios(maxAdmins: 2, maxCobradores: 15),
    AppVersion.premium: const LimitesUsuarios(maxAdmins: 5, maxCobradores: 45),
  };

  static final Map<AppFeature, AppVersion> _featureAvailability = {
    AppFeature.exportExcel: AppVersion.estandar,
    AppFeature.dashboard: AppVersion.premium,
    AppFeature.analisisAvanzado: AppVersion.premium,
  };

  static void setVersion(AppVersion version) {
    _currentVersion = version;
  }

  static AppVersion get currentVersion => _currentVersion;

  static bool isFeatureAvailable(AppFeature feature) {
    final requiredVersion = _featureAvailability[feature];
    if (requiredVersion == null)
      return true; // Features sin requerimiento son para todos
    return _currentVersion.index >= requiredVersion.index;
  }

  static LimitesUsuarios getLimites() {
    return _limites[_currentVersion]!;
  }
}
