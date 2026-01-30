# 📦 INVENTARIO TÉCNICO GLOBAL DEL PROYECTO
**Fecha de generación:** 24 Enero 2026
**Propósito:** Contexto maestro para integración de IAs (Gemini/Claude).

## 1. ARQUITECTURA GENERAL
- **Tipo de aplicación:** Mobile (Android)
- **Framework:** Flutter 3.24.5
- **Lenguaje:** Dart 3.5.0
- **Gestión de Estado:** `Provider` (ChangeNotifier) con patrón MVVM.
  - *Nota:* Documentación antigua menciona Riverpod, pero el código activo (`login_screen.dart`, `auth_provider.dart`) usa `package:provider`.
- **Persistencia de Datos:** Híbrida / Offline-First.
  - **Local:** Isar Database (NoSQL).
  - **Nube:** Firebase Firestore (En transición/sincronización).
- **Estructura de Carpetas:**
  - `lib/core`: Configuración, constantes, utilidades, servicios globales.
  - `lib/data`: Modelos (Entidades) y Repositorios (Acceso a datos).
  - `lib/presentation`: UI (Screens, Widgets) y Lógica de Vista (Providers).

## 2. FLUJO DE LA APLICACIÓN
- **Punto de Entrada:** `lib/main.dart` (Inicializa Isar, Servicios y `MultiProvider`).
- **Autenticación:**
  1. `LoginScreen`: Captura usuario y PIN (4 dígitos).
  2. `AuthProvider.login()`: Valida credenciales contra Isar (o memoria en modo rescate).
  3. Éxito -> Navegación a `/home`.
- **Ciclo de Vida de Datos:**
  - **Input:** UI (Forms/Dialogs) -> Validaciones (`Validators`) -> Provider.
  - **Proceso:** Provider -> Repository (Lógica de negocio/transformación).
  - **Persistencia:** Repository -> Isar (Síncrono/Async local) -> SyncService -> Firestore (Async background).

## 3. INVENTARIO DE FUNCIONES Y MÉTODOS

### 🔐 Autenticación y Seguridad

**login(nombre: String, pin: String): Future<bool>**
📁 `lib/presentation/providers/auth_provider.dart`
🎯 Propósito: Autenticar usuario, manejar códigos especiales (9999 autodestrucción, 0000 rescate) y gestionar estado de carga.
🔗 Llama a: `UsuarioRepository.buscarPorNombre`, `sha256.convert`, `getApplicationDocumentsDirectory`.

**logout(): void**
📁 `lib/presentation/providers/auth_provider.dart`
🎯 Propósito: Limpiar el usuario actual y notificar a la UI para redirigir al login.
🔗 Llama a: `notifyListeners`.

**_attemptLogin(): Future<void>**
📁 `lib/presentation/screens/login_screen.dart`
🎯 Propósito: Manejar la interacción del botón/evento de login en la UI.
🔗 Llama a: `AuthProvider.login`, `Navigator.pushReplacementNamed`, `ScaffoldMessenger.showSnackBar`.

**_onKeyPressed(value: String): void**
📁 `lib/presentation/screens/login_screen.dart`
🎯 Propósito: Gestionar la entrada del teclado numérico virtual (PIN).
🔗 Llama a: `setState`.

### 📅 Utilidades de Fecha (Core)

**calcFechaVenc(fechaInicio: DateTime, diasPlazo: int): DateTime**
📁 `lib/core/utils/fecha_utils.dart`
🎯 Propósito: Calcular fecha de vencimiento saltando domingos y festivos colombianos.
🔗 Llama a: `esFestivo`.

**diasMora(fechaVencimiento: DateTime): int**
📁 `lib/core/utils/fecha_utils.dart`
🎯 Propósito: Calcular días de atraso respecto a la fecha actual (si hoy > vencimiento).
🔗 Llama a: `DateTime.now`.

**esFestivo(fecha: DateTime): bool**
📁 `lib/core/utils/fecha_utils.dart`
🎯 Propósito: Determinar si una fecha es festivo (fijo, Emiliani o religioso) en Colombia.
🔗 Llama a: `festivosColombia`.

**festivosColombia(anio: int): List<DateTime>**
📁 `lib/core/utils/fecha_utils.dart`
🎯 Propósito: Generar la lista completa de festivos para un año dado.
🔗 Llama a: `_moverALunes`, `_calcularPascua`.

### 💾 Repositorios (Data Layer)
*[Basado en Documentos de Referencia]*

**UsuarioRepository**
📁 `lib/data/repositories/usuario_repository.dart`
- `crear(usuario: Usuario): Future<Usuario>`
  🎯 Valida límites de versión y guarda usuario.
- `listarActivos(): Future<List<Usuario>>`
  🎯 Retorna usuarios con `activo = true`.
- `buscarPorNombre(nombre: String): Future<Usuario?>`
  🎯 Busca usuario por nombre exacto (usado en Login).
- `buscarPorPin(pinHash: String): Future<Usuario?>`
  🎯 Busca usuario por hash de PIN.

**ClienteRepository**
📁 `lib/data/repositories/cliente_repository.dart`
- `crear(cliente: Cliente): Future<Cliente>`
  🎯 Genera código `CLT-XXXX` y guarda en Isar/Firestore.
- `actualizar(cliente: Cliente): Future<void>`
  🎯 Actualiza datos y marca para sincronización.
- `transferirCliente(clienteId: String, nuevoCobradorId: String): Future<void>`
  🎯 Reasigna un cliente y sus préstamos activos a otro cobrador.
- `getClientesByCobradorId(cobradorId: String): Future<List<Cliente>>`
  🎯 Filtra clientes asignados a un cobrador específico.

**PrestamoRepository**
📁 `lib/data/repositories/prestamo_repository.dart`
- `crear(prestamo: Prestamo): Future<Prestamo>`
  🎯 Genera código `P-XXXX`, calcula cuotas y guarda.
- `renovarPrestamo(prestamoId: String, abono: double): Future<Prestamo>`
  🎯 Transacción compleja: Cierra actual, crea nuevo, vincula renovación.
- `listarDelDia(cobradorId: String, fecha: DateTime, filtro: String): Future<List<Prestamo>>`
  🎯 Obtiene préstamos activos para la gestión diaria (cobros).

**PagoRepository**
📁 `lib/data/repositories/pago_repository.dart`
- `registrar(prestamoId: String, monto: double, mora: double, notas: String?): Future<Pago>`
  🎯 Registra abono, actualiza saldo del préstamo y sincroniza.
- `obtenerHistorial31Dias(prestamoId: String): Future<Map<DateTime, Pago?>>`
  🎯 Genera la matriz de pagos para la UI de tarjeta de cobro.

### ⚙️ Servicios Core

**IsarService**
📁 `lib/core/services/isar_service.dart`
- `instance: IsarService` (Getter estático)
- `isar: Future<Isar>` (Getter asíncrono, inicializa DB)
- `crearBackup(): Future<File>`
- `restaurarBackup(path: String): Future<void>`
- `limpiarBaseDatos(): Future<void>`
  🎯 Método de emergencia: Elimina archivo .isar y lockfile para resetear la app.

**SyncService**
📁 `lib/core/services/sync_service.dart`
- `syncAll({usuarioId: String?}): Future<void>`
  🎯 Orquestador maestro de sincronización (Usuarios -> Clientes -> Préstamos -> Pagos).

## 4. CONVENCIONES DE TIPOS Y VARIABLES

### Modelos Principales
- **Usuario:** `{ id: String, nombre: String, pinHash: String, rol: RolUsuario, activo: bool }`
- **Cliente:** `{ id: String, codigo: String, nombre: String, cobradorId: String, ... }`
- **Prestamo:** `{ id: String, codigo: String, capital: double, saldoPendiente: double, fechaVencimiento: DateTime, ... }`

### Enums
- `RolUsuario`: `{ admin, cobrador }`
- `EstadoPrestamo`: `{ activo, completado, renovado, moroso }`
- `AppVersion`: `{ basica, estandar, premium }`

### Reglas de Negocio Críticas
1. **IDs:** Siempre `String` (UUID o Timestamp). No usar `int` autoincrementable para nuevas entidades.
2. **Fechas:** Usar siempre `FechaUtils` para cálculos de plazos (días hábiles).
3. **Moneda:** Formato sin decimales para visualización, `double` para cálculos.
4. **Offline-First:** Escribir siempre en Isar (`await`) y luego intentar Sync (`fire-and-forget` o background).

## 5. DEPENDENCIAS CRÍTICAS (Librerías)
- `provider`: Gestión de estado.
- `isar` / `isar_flutter_libs`: Base de datos local.
- `crypto`: Hashing SHA-256.
- `intl`: Formato de fechas y monedas.
- `path_provider`: Acceso al sistema de archivos.

---
*Este documento debe ser actualizado si se agregan nuevos métodos públicos en Providers o Repositorios.*