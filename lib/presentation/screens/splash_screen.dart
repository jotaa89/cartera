import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/core/services/sync_service.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _inicializarApp();
  }

  Future<void> _inicializarApp() async {
    // 1. Espera visual mínima para mostrar el logo
    await Future.delayed(const Duration(seconds: 2));

    // 2. Intenta sincronizar usuarios para asegurar login actualizado
    try {
      await SyncService.instance.syncUsuarios();
    } catch (e) {
      debugPrint('Error en sincronización inicial (Splash): $e');
    }

    // 3. Navegar al Login
    if (mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
