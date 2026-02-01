import 'package:carteras/core/constants/app_version.dart';
import 'package:carteras/core/services/version_service.dart';
import 'package:carteras/main.dart' as runner;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

/// ENTRY POINT: FLAVOR PREMIUM
/// Ejecutar con: flutter run -t lib/main_premium.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicialización de servicios
  await Firebase.initializeApp();
  await initializeDateFormatting('es_CO');

  // 💎 CONFIGURACIÓN PREMIUM
  // Esto habilita las características exclusivas en toda la app
  VersionService.setVersion(AppVersion.premium);

  // Ejecutar la misma app base
  runApp(const runner.MyApp());
}
