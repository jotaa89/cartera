DOCUMENTO DE REFERENCIA #1: ARQUITECTURA Y ESTRUCTURA DEL PROYECTO

Este es un documento de referencia permanente. NO lo modifiques sin autorización explícita.

# OBJETIVO
Mantener un mapa actualizado de la arquitectura, jerarquía de carpetas y organización general del proyecto.

# CONTENIDO REQUERIDO

## 1. JERARQUÍA DE CARPETAS
/lib
├── /core
│   ├── /constants
│   │   ├── app_constants.dart
│   │   └── app_version.dart
│   ├── /exceptions
│   │   └── app_exceptions.dart
│   ├── /router
│   │   └── app_router.dart
│   ├── /services
│   │   ├── excel_service.dart
│   │   ├── isar_service.dart
│   │   ├── pdf_service.dart
│   │   ├── sync_service.dart
│   │   └── version_service.dart
│   ├── /theme
│   │   ├── app_theme.dart
│   │   └── text_styles.dart
│   └── /utils
│       ├── debouncer.dart
│       ├── fecha_utils.dart
│       ├── formatters.dart
│       ├── image_utils.dart
│       ├── permission_handler.dart
│       └── validators.dart
├── /data
│   ├── /models
│   │   ├── cliente.dart
│   │   ├── estado_especial.dart
│   │   ├── fast_hash.dart
│   │   ├── pago.dart
│   │   ├── prestamo.dart
│   │   ├── renovacion.dart
│   │   └── usuario.dart
│   └── /repositories
│       ├── cliente_repository.dart
│       ├── estado_especial_repository.dart
│       ├── pago_repository.dart
│       ├── prestamo_repository.dart
│       └── usuario_repository.dart
├── /presentation
│   ├── /bottom_sheets
│   │   ├── detalle_pago_bottom_sheet.dart
│   │   └── opciones_cliente_bottom_sheet.dart
│   ├── /dialogs
│   │   ├── confirmar_renovacion_dialog.dart
│   │   ├── confirmar_eliminacion_dialog.dart
│   │   └── seleccionar_estado_especial_dialog.dart
│   ├── /providers
│   │   ├── auth_provider.dart
│   │   ├── cliente_provider.dart
│   │   ├── estado_especial_provider.dart
│   │   ├── prestamo_provider.dart
│   │   ├── reporte_provider.dart
│   │   ├── repository_providers.dart
│   │   └── usuario_provider.dart
│   ├── /screens
│   │   ├── backup_screen.dart
│   │   ├── clientes_screen.dart
│   │   ├── configuracion_screen.dart
│   │   ├── crear_cliente_screen.dart
│   │   ├── crear_prestamo_screen.dart
│   │   ├── crear_usuario_screen.dart
│   │   ├── detalle_cliente_screen.dart
│   │   ├── detalle_prestamo_screen.dart
│   │   ├── gestion_usuarios_screen.dart
│   │   ├── home_screen.dart
│   │   ├── lista_dia_screen.dart
│   │   ├── login_screen.dart
│   │   ├── registrar_abono_screen.dart
│   │   ├── renovacion_screen.dart
│   │   └── reportes_screen.dart
│   └── /widgets
│       ├── boton_grande.dart
│       ├── cliente_card.dart
│       ├── cliente_search_dropdown.dart
│       ├── empty_state_widget.dart
│       ├── estado_especial_card.dart
│       ├── estado_especial_chip.dart
│       ├── estado_indicador.dart
│       ├── image_picker_widget.dart
│       ├── info_cliente_card.dart
│       ├── pin_input_field.dart
│       ├── pin_keypad.dart
│       ├── prestamo_card.dart
│       ├── resumen_prestamo_card.dart
│       ├── tabla_pagos_widget.dart
│       └── usuario_card.dart
└── main.dart

## 2. ARQUITECTURA GENERAL
- **Estado**: ⚠️ EN TRANSICIÓN A CLOUD (FIREBASE) ⚠️
- **Patrón de diseño**: MVVM con Provider.
  - **Model**: Entidades de Datos (Actualmente Isar -> Migrando a Firestore POJOs).
  - **View**: Screens y Widgets (`/presentation`).
  - **ViewModel**: Providers (`/presentation/providers`) usando `ChangeNotifier`.
  - **Stack tecnológico**: Flutter, Provider. Base de datos: Migrando de Isar (Local) a Firebase Firestore (Cloud).
  - **Flujo de datos**: Repository Pattern. Se requiere refactorizar Repositorios para consumir `cloud_firestore`.
- **Puntos de entrada**: `lib/main.dart` (inicialización de servicios, configuración de rutas y tema).

## 3. CONVENCIONES DEL PROYECTO
- **Nomenclatura de archivos**: `snake_case` (ej. `cliente_repository.dart`).
- **Nomenclatura de clases**: `PascalCase` (ej. `ClienteRepository`).
- **Gestión de estado**: `ChangeNotifier` a través de `Provider`.
- **Manejo de rutas**: Rutas nombradas definidas en `AppRouter` (`/core/router/app_router.dart`).
- **IDs**: Uso de `String` (UUID/Firestore ID). El uso de `fastHash` (int) se mantiene como **prioridad** para la arquitectura híbrida (Offline First) para mapear UUIDs a índices locales de Isar.

## 4. DEPENDENCIAS CRÍTICAS
- **Base de datos (Legacy)**: `isar`, `isar_flutter_libs`.
- **Base de datos (Target)**: `cloud_firestore`, `firebase_core`.
- **Estado**: `provider` (v6.x).
- **Utilidades UI**: `image_picker`, `intl`.
- **Documentos**: `pdf`, `printing`, `excel`.
- **Permisos**: `permission_handler`.

## 5. ÍNDICE DE ARCHIVOS POR CATEGORÍA

- **Configuración**: `app_constants.dart`, `app_version.dart`, `app_theme.dart`, `text_styles.dart`.
- **Componentes UI**: Todos los archivos en `/presentation/widgets`, `/presentation/dialogs`, `/presentation/bottom_sheets`.
- **Lógica de negocio**: Providers en `/presentation/providers`.
- **Servicios/API**: `isar_service.dart`, `pdf_service.dart`, `excel_service.dart`, `version_service.dart`.
- **Repositorios**: Todos los archivos en `/data/repositories`.
- **Utilidades**: `fecha_utils.dart`, `formatters.dart`, `validators.dart`, `fast_hash.dart`, `debouncer.dart`, `image_utils.dart`, `permission_handler.dart`.
- **Tipos/Modelos**: Todos los archivos en `/data/models`.

---

INSTRUCCIONES DE ACTUALIZACIÓN:
- Este documento debe actualizarse solo cuando se agreguen/eliminen carpetas o archivos
- Cuando modifiques este documento, indica la fecha y el cambio realizado al final

REGISTRO DE ACTUALIZACIONES:
- 03/01/2026: Creación inicial del documento basado en el estado actual del proyecto.
- 03/01/2026: Limpieza de archivos duplicados (registrar_pago_screen) y consolidación de backup_screen.
- 05/01/2026: Corrección de stack tecnológico (Riverpod -> Provider) y actualización de dependencias.
- 06/01/2026: Redefinición de fastHash como componente crítico para arquitectura híbrida.
- 09/01/2026: Eliminación de referencia a filter_chip_group.dart (archivo fantasma) y confirmación de utilidades.