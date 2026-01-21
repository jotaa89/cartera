DOCUMENTO DE REFERENCIA #2: CATÁLOGO DE ARCHIVOS - PARTE 1

Este es un documento de referencia permanente. NO lo modifiques sin autorización explícita.

# OBJETIVO
Documentar detalladamente cada archivo del proyecto (primera mitad: Core y Data).

# CRITERIO DE DIVISIÓN
Este documento cubre:
- Archivos de la carpeta `/lib/core` (Configuración, Servicios, Utilidades, Router, Theme)
- Archivos de la carpeta `/lib/data` (Modelos, Repositorios)

# FORMATO POR ARCHIVO

## 📂 CORE / CONSTANTS

### 📄 app_constants.dart
**Ubicación**: `/lib/core/constants/app_constants.dart`
**Propósito**: Definir constantes globales de configuración y negocio.

#### Exportaciones principales:
- `AppConstants` - Clase contenedora.
- `APP_NAME: String` - "Préstamos Colombia".
- `TASA_INTERES: double` - Valor por defecto (25.0).
- `DIAS_PLAZO: int` - Valor por defecto (25).
- `MORA_DIARIA: double` - Factor de mora (0.05).
- `MIN_ABONO_RENOVACION: double` - Monto mínimo (10000.0).

### 📄 app_version.dart
**Ubicación**: `/lib/core/constants/app_version.dart`
**Propósito**: Definir los niveles de suscripción y límites de la aplicación.

#### Exportaciones principales:
- `AppVersion` - Enum { basica, estandar, premium }.
- `AppFeature` - Enum { exportPDF, exportExcel, dashboard, ... }.
- `LimitesUsuarios` - Clase con propiedades `maxAdmins`, `maxCobradores`.

---

## 📂 CORE / EXCEPTIONS

### 📄 app_exceptions.dart
**Ubicación**: `/lib/core/exceptions/app_exceptions.dart`
**Propósito**: Definir excepciones personalizadas para el manejo de errores de negocio.

#### Exportaciones principales:
- `LimiteUsuariosException` - Error al intentar crear usuarios excediendo el plan.
- `ValidationException` - Error en validación de campos.
- `DatabaseException` - Error en operaciones de Isar.
- `BackupException` - Error en generación/restauración de backups.

---

## 📂 CORE / ROUTER

### 📄 app_router.dart
**Ubicación**: `/lib/core/router/app_router.dart`
**Propósito**: Centralizar la definición de rutas y la navegación de la app.

#### Exportaciones principales:
- `AppRoutes` - Clase con constantes de rutas (ej. `/home`, `/login`).
- `AppRouter` - Clase con la configuración de rutas.

#### Métodos/Funciones detalladas:
1. **routes**
   - Tipo: `Map<String, WidgetBuilder>`
   - Descripción: Mapa estático de rutas básicas.

2. **onGenerateRoute(RouteSettings settings)**
   - Retorna: `Route<dynamic>?`
   - Descripción: Maneja rutas con argumentos dinámicos (ej. `detallePrestamo` recibiendo `id`).

---

## 📂 CORE / SERVICES

### 📄 isar_service.dart
**Ubicación**: `/lib/core/services/isar_service.dart`
**Propósito**: Singleton para la gestión de la base de datos local Isar.

#### Métodos/Funciones detalladas:
1. **instance**
   - Retorna: `IsarService` (Singleton).
2. **isar**
   - Retorna: `Future<Isar>`
   - Descripción: Inicializa la BD si no está abierta, registrando los esquemas.
3. **crearBackup()**
   - Retorna: `Future<File>`
   - Descripción: Genera una copia de la BD.
4. **restaurarBackup(String path)**
   - Descripción: Cierra la instancia actual y reemplaza el archivo de BD.

### 📄 version_service.dart
**Ubicación**: `/lib/core/services/version_service.dart`
**Propósito**: Gestionar la lógica de features y límites según la versión actual.

#### Métodos/Funciones detalladas:
1. **setVersion(AppVersion version)**
   - Descripción: Establece la versión actual de la app.
2. **isFeatureAvailable(AppFeature feature)**
   - Retorna: `bool`
3. **getLimites()**
   - Retorna: `LimitesUsuarios`

### 📄 pdf_service.dart
**Ubicación**: `/lib/core/services/pdf_service.dart`
**Propósito**: Generación de documentos PDF (reportes, contratos).

#### Dependencias:
- `pdf`, `printing`, `intl`.

#### Métodos/Funciones detalladas:
1. **generarReporteDiaPDF(...)**
   - Parámetros: `DateTime fecha, String cobrador, Map resumen, List<Pago> pagos`.
   - Descripción: Crea y comparte/abre un PDF con el reporte diario.

### 📄 excel_service.dart
**Ubicación**: `/lib/core/services/excel_service.dart`
**Propósito**: Exportación de datos a formato Excel.

#### Dependencias:
- `excel`.

#### Métodos/Funciones detalladas:
1. **exportarCartera(String? cobradorId)**
   - Descripción: Genera un Excel con el estado actual de la cartera.

### 📄 sync_service.dart
**Ubicación**: `/lib/core/services/sync_service.dart`
**Propósito**: Coordinar la sincronización de datos entre local (Isar) y nube (Firestore).

#### Métodos principales:
1. **syncAll({String? usuarioId})**
   - Orquesta la sincronización de Usuarios, Clientes, Préstamos y Estados Especiales.
2. **syncUsuarios()**
3. **syncClientes(String? usuarioId)**
4. **syncPrestamos(String? usuarioId)**
5. **syncEstadosEspeciales()**
6. **syncPagos(String? usuarioId)**

---

## 📂 CORE / THEME

### 📄 app_theme.dart
**Ubicación**: `/lib/core/theme/app_theme.dart`
**Propósito**: Definición del tema visual (Material 3).

#### Exportaciones principales:
- `AppTheme.lightTheme` - `ThemeData` claro.
- `AppTheme.darkTheme` - `ThemeData` oscuro.
- Colores estáticos: `primaryColor`, `errorColor`, `moraColor`.

### 📄 text_styles.dart
**Ubicación**: `/lib/core/theme/text_styles.dart`
**Propósito**: Estilos de texto reutilizables.

#### Exportaciones principales:
- `AppTextStyles` - Clase con estilos estáticos (`titleLarge`, `moneyStyle`, etc.).

---

## 📂 CORE / UTILS

### 📄 fecha_utils.dart
**Ubicación**: `/lib/core/utils/fecha_utils.dart`
**Propósito**: Cálculos relacionados con fechas y festivos en Colombia.

#### Métodos/Funciones detalladas:
1. **calcFechaVenc(DateTime inicio, int dias)**
   - Retorna: `DateTime`
   - Descripción: Calcula vencimiento saltando domingos y festivos.
2. **esFestivo(DateTime fecha)**
   - Retorna: `bool`
   - Descripción: Determina si una fecha es festivo en Colombia (incluye Ley Emiliani).

### 📄 validators.dart
**Ubicación**: `/lib/core/utils/validators.dart`
**Propósito**: Validaciones para formularios.

#### Métodos/Funciones detalladas:
- `validarCedula(String?)`
- `validarTelefono(String?)`
- `validarMonto(String?)`

### 📄 formatters.dart
**Ubicación**: `/lib/core/utils/formatters.dart`
**Propósito**: Formateo de moneda y fechas.

#### Exportaciones principales:
- `Formatters.formatMoney(double)`
- `Formatters.formatDate(DateTime)`

### 📄 fast_hash.dart
**Ubicación**: `/lib/data/models/fast_hash.dart` (Nota: Ubicado en data/models pero es utilidad)
**Propósito**: Generación de IDs numéricos para Isar a partir de Strings. **CRÍTICO**: Esencial para el mapeo entre UUIDs de Firestore y los IDs enteros requeridos por Isar en la arquitectura híbrida.

#### Exportaciones principales:
- `fastHash(String string): int` - Algoritmo FNV-1a de 64 bits.

---

## 📂 DATA / MODELS

### 📄 usuario.dart
**Ubicación**: `/lib/data/models/usuario.dart`
**Propósito**: Entidad de usuario del sistema.

#### Propiedades principales:
- `id: String` (con getter `isarId` usando `fastHash`).
- `nombre: String`.
- `pinHash: String`.
- `rol: RolUsuario` (Enum).
- `activo: bool`.

### 📄 cliente.dart
**Ubicación**: `/lib/data/models/cliente.dart`
**Propósito**: Entidad de cliente.

#### Propiedades principales:
- `id: String`.
- `codigo: String` (ej. "CLT-0001").
- `cedula: String`.
- `cobradorId: String`.
- `estadosEsp: IsarLinks<EstadoEspecial>`.

### 📄 prestamo.dart
**Ubicación**: `/lib/data/models/prestamo.dart`
**Propósito**: Entidad de préstamo.

#### Propiedades principales:
- `id: String`.
- `codigo: String` (ej. "P-0001").
- `capital: double`.
- `saldoPendiente: double`.
- `estado: EstadoPrestamo` (Enum: activo, completado, renovado, moroso).
- `cliente: IsarLink<Cliente>`.
- `clienteId: String` (Sync).
- `cobradorId: String` (Sync).

### 📄 pago.dart
**Ubicación**: `/lib/data/models/pago.dart`
**Propósito**: Registro de abonos.

#### Propiedades principales:
- `id: String`.
- `monto: double`.
- `moraExtra: double`.
- `prestamo: IsarLink<Prestamo>`.

### 📄 estado_especial.dart
**Ubicación**: `/lib/data/models/estado_especial.dart`
**Propósito**: Registro de eventos del cliente (ej. "No encontrado").

#### Propiedades principales:
- `tipoEstado: TipoEstadoEspecial` (Enum).
- `cliente: IsarLink<Cliente>`.

### 📄 renovacion.dart
**Ubicación**: `/lib/data/models/renovacion.dart`
**Propósito**: Histórico de renovaciones.

#### Propiedades principales:
- `prestamoOriginal: IsarLink<Prestamo>`.
- `prestamoNuevo: IsarLink<Prestamo>`.
- `abonoRealizado: double`.

---

## 📂 DATA / REPOSITORIES

### 📄 usuario_repository.dart
**Ubicación**: `/lib/data/repositories/usuario_repository.dart`
**Propósito**: Acceso a datos de usuarios.

#### Métodos principales:
1. **crear(Usuario usuario)**
   - Valida límites de versión antes de guardar.
2. **listarActivos()**
   - Retorna usuarios con `activo = true`.
3. **buscarPorPin(String pinHash)**
4. **eliminar(String id)**
   - Elimina física y permanentemente el usuario de Isar y Firestore.
5. **syncUsuarios()**
   - Sincroniza usuarios entre Firestore e Isar.

### 📄 cliente_repository.dart
**Ubicación**: `/lib/data/repositories/cliente_repository.dart`
**Propósito**: Acceso a datos de clientes.

#### Métodos principales:
1. **crear(Cliente cliente)**
   - Genera código único `CLT-XXXX` y ID de Firestore. Guarda en local y nube.
2. **actualizar(Cliente cliente)**
   - Actualiza datos en local y nube.
3. **getAllClientes()**
4. **getClientesByCobradorId(String cobradorId)**
5. **getClienteById(String id)**
6. **syncClientes(String? usuarioId)**
   - Descarga clientes asignados desde Firestore.

### 📄 prestamo_repository.dart
**Ubicación**: `/lib/data/repositories/prestamo_repository.dart`
**Propósito**: Gestión de préstamos y renovaciones.

#### Métodos principales:
1. **crear(Prestamo prestamo)**
   - Genera código único `P-XXXX`.
2. **listarDelDia(String cobradorId, DateTime fecha, String filtro)**
3. **renovarPrestamo(String prestamoId, double abono)**
   - Ejecuta transacción: Actualiza original -> Crea nuevo -> Vincula.
   - Sincronización Batch: Sube los 3 cambios (Original, Nuevo, Renovación) atómicamente a Firestore.
4. **syncPrestamos(String? usuarioId)**
   - Descarga préstamos y actualiza estados locales manejando **Conflictos de Edición**.
   - Estrategia: Last Write Wins basado en `ultimaActualizacion`. Si Local > Nube, se conserva Local.
   - Reconstruye enlaces IsarLink usando `clienteId`.

### 📄 pago_repository.dart
**Ubicación**: `/lib/data/repositories/pago_repository.dart`
**Propósito**: Gestión de pagos y cálculos de caja.

#### Métodos principales:
1. **registrar(String prestamoId, double monto, double mora, String? notas)**
   - Transacción Híbrida: Guarda en Isar y Firestore. Actualiza saldo y estado en ambos sistemas.
2. **obtenerHistorial31Dias(String prestamoId)**
3. **getPagosByCobradorAndFecha(...)**
4. **syncPagos(String? usuarioId)**
   - Descarga pagos de Firestore y actualiza la BD local.

### 📄 estado_especial_repository.dart
**Ubicación**: `/lib/data/repositories/estado_especial_repository.dart`
**Propósito**: Gestión de estados especiales.

#### Métodos principales:
- `crear(EstadoEspecial estado)`: Guarda en Isar y Firestore.
- `listarPorCliente(String clienteId)`
- `syncEstadosEspeciales()`: Descarga actualizaciones de la nube.

---

REGISTRO DE ACTUALIZACIONES:
- 03/01/2026: Creación inicial del catálogo (Parte 1: Core y Data).
- 05/01/2026: Inclusión de SyncService y métodos de sincronización en repositorios.
 - 05/01/2026: Actualización de EstadoEspecialRepository con métodos de sincronización.
 - 05/01/2026: Actualización de SyncService para incluir estados especiales.
 - 05/01/2026: Actualización de ClienteRepository con métodos de sincronización y CRUD completo.
 - 05/01/2026: Actualización de PrestamoRepository y Modelo para soporte de sincronización híbrida.
 - 06/01/2026: Actualización de PagoRepository y SyncService para incluir sincronización de pagos.