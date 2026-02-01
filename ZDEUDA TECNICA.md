# 📉 DEUDA TÉCNICA Y FUNCIONALIDADES PENDIENTES

## 1. DASHBOARD GLOBAL (ADMINISTRADOR)
**Estado Actual:** ✅ **COMPLETADO**. Implementado en `DashboardScreen` con lógica en `DashboardProvider`.

**Requerimiento:**
Crear un panel principal exclusivo para el rol `admin` que consolide la información de todas las rutas:
- **Dinero en la Calle (Total):** Sumatoria del `saldoPendiente` de todos los préstamos activos en el sistema.
- **Recaudo Diario Global:** Sumatoria de los pagos registrados en la fecha actual por *todos* los cobradores.
- **Ganancia Neta Mensual:** Cálculo de la utilidad (intereses recaudados) del mes en curso.

**Acciones Técnicas:**
- ✅ Implementar consultas de agregación (Realizado directamente en `DashboardProvider` vía `IsarService`).
- ✅ Crear `DashboardProvider` para manejar estos cálculos pesados.
- ✅ Crear `DashboardScreen` para visualizar los datos.

## 2. VISUALIZACIÓN GLOBAL DE COBROS (ADMIN) - PREMIUM
**Estado Actual:** ✅ Implementado.
**Requerimiento:**
Permitir al administrador ver los préstamos pendientes de todos los cobradores en la pantalla "Mi Día".
**Acciones Técnicas:**
- Modificado `ListaDiaScreen` para enviar `cobradorId: null` si es Admin.
- Modificado `PrestamoProvider` para consultar directamente Isar cuando `cobradorId` es null.

 ## 3. REASIGNACIÓN DE RUTAS (GESTIÓN DE CARTERA)
**Estado Actual:** ✅ Implementado. Se permite transferir clientes individualmente desde `DetalleClienteScreen` usando `TransferirClienteDialog`.

**Requerimiento:**
Permitir cambiar un cliente (y sus deudas activas) de una cartera a otra.

**Acciones Técnicas:**
- ✅ Crear método `transferirCliente(String clienteId, String nuevoCobradorId)` en `ClienteRepository`.
- ✅ Actualizar en cascada:
  1. El campo `cobradorId` del Cliente.
  2. El campo `cobradorId` de todos los `Prestamos` activos asociados a ese cliente (para que aparezcan en la lista diaria del nuevo cobrador).
- ✅ Crear UI (Dialog o Pantalla) para seleccionar el nuevo cobrador destino.
```

#### 2. Actualización de Referencia #1 (Arquitectura)
Se actualiza para marcar la arquitectura actual como "En Transición".

```diff
│   └── /widgets
│       ├── boton_grande.dart
│       ├── cliente_card.dart
│       ├── cliente_search_dropdown.dart
│       ├── empty_state_widget.dart
│       ├── estado_especial_card.dart
│       ├── estado_especial_chip.dart
│       ├── info_cliente_card.dart
│       ├── pin_input_field.dart
│       ├── pin_keypad.dart
│       ├── prestamo_card.dart
│       ├── resumen_prestamo_card.dart
│       ├── tabla_pagos_widget.dart
└── main.dart

## 2. ARQUITECTURA GENERAL
- **Estado**: ⚠️ EN TRANSICIÓN A CLOUD (FIREBASE) ⚠️
- **Patrón de diseño**: MVVM con Riverpod.
  - **Model**: Entidades de Datos (Actualmente Isar -> Migrando a Firestore POJOs).
  - **View**: Screens y Widgets (`/presentation`).
  - **ViewModel**: Providers (`/presentation/providers`).
  - **Stack tecnológico**: Flutter, Riverpod. Base de datos: Migrando de Isar (Local) a Firebase Firestore (Cloud).
  - **Flujo de datos**: Repository Pattern. Se requiere refactorizar Repositorios para consumir `cloud_firestore`.
- **Puntos de entrada**: `lib/main.dart` (inicialización de servicios, configuración de rutas y tema).

## 3. CONVENCIONES DEL PROYECTO
- **Gestión de estado**: `ChangeNotifier` y `StateNotifier` a través de `Provider`/`Riverpod`.
- **Manejo de rutas**: Rutas nombradas definidas en `AppRouter` (`/core/router/app_router.dart`).
- **IDs**: Uso de `String` (UUID/Firestore ID). El uso de `fastHash` (int) está DEPRECADO y se eliminará.

## 4. DEPENDENCIAS CRÍTICAS
- **Base de datos (Legacy)**: `isar`, `isar_flutter_libs`.
- **Base de datos (Target)**: `cloud_firestore`, `firebase_core`.
- **Estado**: `flutter_riverpod` (v2.5.1).
- **Utilidades UI**: `image_picker`, `intl`.
