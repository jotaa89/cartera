import 'package:carteras/core/router/app_router.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/presentation/providers/auth_provider.dart';
import 'package:carteras/presentation/screens/clientes_screen.dart';
import 'package:carteras/presentation/screens/configuracion_screen.dart';
import 'package:carteras/presentation/screens/lista_dia_screen.dart';
import 'package:carteras/presentation/screens/reportes_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final usuario = authProvider.currentUser;
    final esAdmin = usuario?.rol == RolUsuario.admin;

    // Definir las pantallas disponibles según el rol
    final List<Widget> screens = [
      const ListaDiaScreen(),
      const ClientesScreen(),
      const ReportesScreen(),
      if (esAdmin) const ConfiguracionScreen(),
    ];

    // Ajustar índice si se reduce la lista (ej. logout de admin a cobrador)
    if (_selectedIndex >= screens.length) {
      _selectedIndex = 0;
    }

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80, // Más alto para acomodar el header
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hola, ${usuario?.nombre ?? "Usuario"}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                Icon(
                  esAdmin ? Icons.admin_panel_settings : Icons.person,
                  size: 14,
                  color: Colors.white70,
                ),
                const SizedBox(width: 4),
                Text(
                  (usuario?.rol.name ?? "").toUpperCase(),
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: () {
              authProvider.logout();
              Navigator.of(context).pushReplacementNamed(AppRoutes.login);
            },
          ),
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.calendar_today),
            label: 'Mi Día',
          ),
          const NavigationDestination(
            icon: Icon(Icons.people),
            label: 'Clientes',
          ),
          const NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: 'Reportes',
          ),
          if (esAdmin)
            const NavigationDestination(
              icon: Icon(Icons.settings),
              label: 'Ajustes',
            ),
        ],
      ),
    );
  }
}
