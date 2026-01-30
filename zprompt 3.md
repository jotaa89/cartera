DOCUMENTO DE REFERENCIA #3: CATÁLOGO DE ARCHIVOS - PARTE 2

Este es un documento de referencia permanente. NO lo modifiques sin autorización explícita.

# OBJETIVO
Documentar detalladamente cada archivo del proyecto (segunda mitad: Presentation).

# CRITERIO DE DIVISIÓN
Este documento cubre:
- Archivos de la carpeta `/lib/presentation` (Providers, Screens, Widgets, Dialogs, BottomSheets)

# FORMATO POR ARCHIVO

## 📂 PRESENTATION / PROVIDERS

### 📄 auth_provider.dart
**Ubicación**: `/lib/presentation/providers/auth_provider.dart`
**Propósito**: Gestionar el estado de autenticación del usuario actual.

#### Métodos/Funciones detalladas:
1. **login(String pin)**
   - Descripción: Hashea el PIN ingresado, busca el usuario en el repositorio y actualiza el estado si es válido y activo.
   - Descripción: Hashea el PIN. Busca en local. Si falla, sincroniza usuarios (Cloud) y reintenta. Si es válido, inicia sesión y dispara `syncAll` en background.
2. **logout()**
   - Descripción: Limpia el usuario actual y el estado de autenticación.

### 📄 usuario_provider.dart
**Ubicación**: `/lib/presentation/providers/usuario_provider.dart`
**Propósito**: Gestión de usuarios (CRUD) para la administración.

#### Métodos/Funciones detalladas:
1. **loadUsuarios()**
   - Descripción: Carga la lista de usuarios activos desde el repositorio.
2. **crearUsuario(String nombre, String pin, RolUsuario rol)**
   - Descripción: Genera ID único (UUID), hash del PIN y persiste el nuevo usuario. Maneja `LimiteUsuariosException`.
3. **cambiarEstadoUsuario(String usuarioId, bool nuevoEstado, String currentUserId)**
   - Descripción: Activa/Desactiva usuarios. Valida que no se desactive al propio usuario o al último administrador.

### 📄 cliente_provider.dart
**Ubicación**: `/lib/presentation/providers/cliente_provider.dart`
**Propósito**: Gestión del estado de clientes.

#### Métodos/Funciones detalladas:
1. **loadClientesPorCobrador(String cobradorId)**
2. **crear(Cliente cliente, String cobradorId)**
3. **actualizar(Cliente cliente)**
4. **transferirCliente(String clienteId, String nuevoCobradorId)**
5. **loadClienteById(String id)**
   - Descripción: Establece el `selectedCliente` para la vista de detalle.
6. **filterClientes(String query)**
7. **loadClientes()**

### 📄 estado_especial_provider.dart
**Ubicación**: `/lib/presentation/providers/estado_especial_provider.dart`
**Propósito**: Gestión de estados especiales (etiquetas) de clientes.

#### Métodos/Funciones detalladas:
1. **loadEstadosPorCliente(String clienteId)**
2. **crearEstadoEspecial(String clienteId, TipoEstadoEspecial tipo, String? notas)**

### 📄 prestamo_provider.dart
**Ubicación**: `/lib/presentation/providers/prestamo_provider.dart`
**Propósito**: Gestión centralizada de préstamos y operaciones de caja.

#### Métodos/Funciones detalladas:
1. **loadPrestamosDelDia(String cobradorId, DateTime fecha, String filtro)**
   - Descripción: Carga préstamos activos y filtra según criterios.
2. **registrarPago(String prestamoId, double monto, double moraExtra, String? notas)**
   - Retorna: `Future<bool>`
   - Descripción: Registra el pago y actualiza el estado local del préstamo seleccionado.
3. **renovarPrestamo(Prestamo prestamoOriginal, double abono)**
   - Retorna: `Future<bool>`
   - Descripción: Ejecuta la renovación y refresca la lista.
4. **refreshPrestamosList(...)**
   - Descripción: Recarga tanto la lista del día como el préstamo seleccionado.

### 📄 reporte_provider.dart
**Ubicación**: `/lib/presentation/providers/reporte_provider.dart`
**Propósito**: Orquestar la generación de reportes.

#### Métodos/Funciones detalladas:
1. **cargarReporteDiario(String cobradorId, DateTime fecha)**
   - Carga pagos y calcula totales (`resumenDiario`) para visualización.
2. **exportarReporteDiarioPDF(String cobradorId, DateTime fecha)**
   - Sincroniza pagos y préstamos antes de generar el PDF.
   - Usa `Printing.sharePdf` para compartir.
2. **exportarReporteMensualExcel(...)**
   - Sincroniza pagos y genera Excel mensual.
3. **exportarCarteraExcel(...)**
   - Sincroniza clientes y préstamos antes de exportar.
   - Gestiona estados de carga (`isLoading`, `mensajeEstado`).

### 📄 sync_provider.dart
**Ubicación**: `/lib/presentation/providers/sync_provider.dart`
**Propósito**: Gestionar el estado de la sincronización manual.

#### Métodos/Funciones detalladas:
1. **sync()**
   - Descripción: Invoca `SyncService.instance.syncAll()` gestionando el estado `isSyncing` y capturando errores.

---

## 📂 PRESENTATION / SCREENS

### 📄 splash_screen.dart
**Ubicación**: `/lib/presentation/screens/splash_screen.dart`
**Propósito**: Pantalla de carga inicial.

#### Funcionalidad:
- Ejecuta `SyncService.syncUsuarios()` para asegurar datos de login actualizados.
- Redirige a `LoginScreen` tras la inicialización.

### 📄 login_screen.dart
**Ubicación**: `/lib/presentation/screens/login_screen.dart`
**Propósito**: Pantalla de autenticación mediante PIN.

#### Componentes clave:
- `PinKeypad`: Widget para ingreso numérico.
- Lógica de navegación a `AppRoutes.home` tras login exitoso.

### 📄 home_screen.dart
**Ubicación**: `/lib/presentation/screens/home_screen.dart`
**Propósito**: Estructura principal con navegación inferior (BottomNavigationBar).

#### Lógica:
- Muestra vistas según el índice seleccionado: `ListaDiaScreen`, `ClientesScreen`, `ReportesScreen`, `ConfiguracionScreen`.
- Oculta opciones administrativas si el usuario es Cobrador.

### 📄 reportes_screen.dart
**Ubicación**: `/lib/presentation/screens/reportes_screen.dart`
**Propósito**: Generación y exportación de reportes operativos y gerenciales.

#### Funcionalidad:
- **Filtros**: Por cobrador (solo Admin) y fecha.
- **Tipos de Reporte**:
  - **Diario (PDF)**: Resumen de cobros, gastos y moras del día.
  - **Mensual (Excel)**: Consolidado de mes completo.
  - **Cartera (Excel)**: Estado actual de todos los clientes y saldos.
- **Integración**: Usa `ReporteProvider` para la lógica de generación y `Printing`/`Excel` para la salida.

### 📄 lista_dia_screen.dart
**Ubicación**: `/lib/presentation/screens/lista_dia_screen.dart`
**Propósito**: Listado operativo diario de cobros.

#### Funcionalidad:
- Filtros por estado (Pendiente, Cobrado, Mora).
- Navegación a `DetallePrestamoScreen`.

### 📄 registrar_abono_screen.dart
**Ubicación**: `/lib/presentation/screens/registrar_abono_screen.dart`
**Propósito**: Formulario para ingresar un pago.

#### Funcionalidad:
- Validación de monto (no mayor al saldo).
- Cálculo automático de totales (Monto + Mora).
- Feedback visual (SnackBar) al guardar.

### 📄 detalle_prestamo_screen.dart
**Ubicación**: `/lib/presentation/screens/detalle_prestamo_screen.dart`
**Propósito**: Vista detallada de un préstamo específico.

#### Funcionalidad:
- Visualización de datos personales (`InfoClienteCard`).
- Listado de préstamos asociados (`PrestamoCard`).
- Navegación a edición de cliente y creación de nuevos préstamos.

#### Componentes clave:
- `ResumenPrestamoCard`: Saldos y fechas.
- `TablaPagosWidget`: Historial visual de 31 días.
- Botones de acción: "Registrar Pago", "Renovar".

### 📄 clientes_screen.dart
**Ubicación**: `/lib/presentation/screens/clientes_screen.dart`
**Propósito**: Directorio de clientes.

#### Funcionalidad:
- Búsqueda por nombre/cédula.
- Navegación a `CrearClienteScreen` (FAB) o `DetalleClienteScreen` (Item).

### 📄 detalle_cliente_screen.dart
**Ubicación**: `/lib/presentation/screens/detalle_cliente_screen.dart`
**Propósito**: Vista 360° del cliente, historial y gestión individual.

#### Funcionalidad:
- **Visualización**: Datos personales (`InfoClienteCard`) y lista histórica de préstamos.
- **Acciones (Admin)**:
  - **Editar**: Navega a `CrearClienteScreen` con argumentos.
  - **Transferir Ruta**: Abre `TransferirClienteDialog` para cambiar de cobrador.
  - **Nuevo Préstamo**: Acceso directo a `CrearPrestamoScreen`.

### 📄 crear_cliente_screen.dart
**Ubicación**: `/lib/presentation/screens/crear_cliente_screen.dart`
**Propósito**: Formulario de creación y edición de clientes.

#### Funcionalidad:
- Uso de `Validators` para campos requeridos.
- Integración con `ImagePickerWidget` para foto.
- Modo edición si se recibe un argumento `cliente`.

### 📄 crear_prestamo_screen.dart
**Ubicación**: `/lib/presentation/screens/crear_prestamo_screen.dart`
**Propósito**: Formulario para formalizar un nuevo crédito.

#### Funcionalidad:
- Selección de cliente (Dropdown con búsqueda).
  - Si es Admin: Busca en todos los clientes.
  - Si es Cobrador: Filtra por su ID.
- Cálculo en tiempo real de cuota y fecha de vencimiento.
- Asignación automática de `cobradorId` basado en el cliente seleccionado.

### 📄 crear_usuario_screen.dart
**Ubicación**: `/lib/presentation/screens/crear_usuario_screen.dart`
**Propósito**: Formulario para registrar nuevos usuarios.

#### Funcionalidad:
- Campos para nombre, PIN (4 dígitos) y rol.
- Validación de entradas.
- Manejo de `LimiteUsuariosException` para respetar el plan de suscripción.

### 📄 renovacion_screen.dart
**Ubicación**: `/lib/presentation/screens/renovacion_screen.dart`
**Propósito**: Interfaz para gestionar la renovación de un préstamo activo.

#### Funcionalidad:
- Muestra el saldo pendiente y permite ingresar el abono inicial para el nuevo crédito.
- **Validación**: Verifica que el abono cumpla con `MIN_ABONO_RENOVACION` y no exceda el saldo.
- Calcula el saldo a refinanciar.
- Integra `ConfirmarRenovacionDialog` antes de procesar la renovación.

### 📄 configuracion_screen.dart
**Ubicación**: `/lib/presentation/screens/configuracion_screen.dart`
**Propósito**: Menú de opciones administrativas.

#### Funcionalidad:
- **Dashboard Global**: (Deshabilitado/Premium) Métricas en tiempo real.
- **Gestión de Usuarios**: ABM de cobradores y administradores.
- **Respaldo**: Acceso a herramientas de Backup/Restore.
- **Info**: Visualización de versión de la app y modo operativo.
- **Seguridad**: Redirección automática si el usuario no es Admin.

### 📄 gestion_usuarios_screen.dart
**Ubicación**: `/lib/presentation/screens/gestion_usuarios_screen.dart`
**Propósito**: Listado y control de usuarios del sistema.

### 📄 backup_screen.dart
**Ubicación**: `/lib/presentation/screens/backup_screen.dart`
**Propósito**: Pantalla completa para la gestión de copias de seguridad (creación, listado y restauración).

#### Métodos/Funciones detalladas:
1. **_loadBackups()**
   - Descripción: Lista los archivos de respaldo existentes en el directorio de documentos.
2. **_crearBackup()**
   - Descripción: Genera una copia de la base de datos Isar actual con timestamp.
3. **_restaurarBackup(String path)**
   - Descripción: Invoca a `IsarService` para reemplazar la BD actual con el archivo seleccionado.
4. **_seleccionarArchivoYRestaurar()**
   - Descripción: Permite seleccionar un archivo `.isar` externo mediante `FilePicker`.

---

## 📂 PRESENTATION / WIDGETS

### 📄 estado_indicador.dart
**Ubicación**: `/lib/presentation/widgets/estado_indicador.dart`
**Propósito**: Indicador visual (semáforo) del estado de un préstamo.

#### Lógica visual:
- **Verde (Check)**: Completado.
- **Rojo (Warning)**: En mora (vencido y con saldo).
- **Ámbar**: Activo y al día.

### 📄 tabla_pagos_widget.dart
**Ubicación**: `/lib/presentation/widgets/tabla_pagos_widget.dart`
**Propósito**: Grid visual que muestra el comportamiento de pago de los últimos 31 días.

#### Lógica:
- Muestra iconos indicando si se pagó, no se pagó o es fecha futura.

### 📄 prestamo_card.dart
**Ubicación**: `/lib/presentation/widgets/prestamo_card.dart`
**Propósito**: Tarjeta resumen para listas de préstamos.

### 📄 cliente_card.dart
**Ubicación**: `/lib/presentation/widgets/cliente_card.dart`
**Propósito**: Tarjeta resumen para listas de clientes.

### 📄 boton_grande.dart
**Ubicación**: `/lib/presentation/widgets/boton_grande.dart`
**Propósito**: Botón de acción principal estilizado (ancho completo, altura fija) con soporte para estado de carga.
**Props**: `text`, `icon`, `onPressed`, `isLoading`.

### 📄 cliente_search_dropdown.dart
**Ubicación**: `/lib/presentation/widgets/cliente_search_dropdown.dart`
**Propósito**: Widget de búsqueda autocompletada para seleccionar clientes.

### 📄 pin_keypad.dart
**Ubicación**: `/lib/presentation/widgets/pin_keypad.dart`
**Propósito**: Teclado numérico personalizado para la pantalla de login.

### 📄 image_picker_widget.dart
**Ubicación**: `/lib/presentation/widgets/image_picker_widget.dart`
**Propósito**: Botón/Preview para capturar fotos de clientes.

### 📄 info_cliente_card.dart
**Ubicación**: `/lib/presentation/widgets/info_cliente_card.dart`
**Propósito**: Tarjeta de presentación con foto y datos de contacto del cliente.
**Props**: `cliente`, `onTap` (opcional, habilita edición).

### 📄 empty_state_widget.dart
**Ubicación**: `/lib/presentation/widgets/empty_state_widget.dart`
**Propósito**: Widget genérico para mostrar mensajes cuando no hay datos.

---

## 📂 PRESENTATION / DIALOGS & BOTTOM SHEETS

### 📄 confirmar_renovacion_dialog.dart
**Ubicación**: `/lib/presentation/dialogs/confirmar_renovacion_dialog.dart`
**Propósito**: Modal para confirmar los valores financieros antes de renovar.
**Props**: `saldoActual`, `abono`, `saldoNuevo`, `onConfirm`.

### 📄 confirmar_eliminacion_dialog.dart
**Ubicación**: `/lib/presentation/dialogs/confirmar_eliminacion_dialog.dart`
**Propósito**: Modal genérico de confirmación para acciones destructivas.
**Props**: `titulo`, `contenido`.

### 📄 transferir_cliente_dialog.dart
**Ubicación**: `/lib/presentation/dialogs/transferir_cliente_dialog.dart`
**Propósito**: Modal para reasignar un cliente de un cobrador a otro.

#### Funcionalidad:
- Lista desplegable de cobradores activos (excluyendo al actual).
- Ejecuta la transferencia a través de `ClienteProvider`.

### 📄 detalle_pago_bottom_sheet.dart
**Ubicación**: `/lib/presentation/bottom_sheets/detalle_pago_bottom_sheet.dart`
**Propósito**: Vista rápida de la información de un pago al tocar una celda de la tabla.

---

REGISTRO DE ACTUALIZACIONES:
- 03/01/2026: Creación inicial del catálogo (Parte 2: Presentation).
- 03/01/2026: Actualización de `backup_screen.dart` con lógica completa de respaldo.
- 03/01/2026: Inclusión de `renovacion_screen.dart` en el catálogo.
- 05/01/2026: Actualización de AuthProvider (Sync) e inclusión de SplashScreen.
- 05/01/2026: Inclusión de EstadoEspecialProvider.
- 06/01/2026: Actualización de RenovacionScreen y ConfirmarRenovacionDialog con lógica de validación y provider.
- 22/01/2026: Actualización de ClienteProvider con métodos de transferencia, actualización y filtrado.
- 22/01/2026: Corrección en CrearPrestamoScreen (campo fechaVencimiento) e inclusión de BotonGrande en catálogo.
- 23/01/2026: Inclusión de `transferir_cliente_dialog.dart`, documentación detallada de `reportes_screen.dart` y `detalle_cliente_screen.dart`.
- 23/01/2026: Actualización de `ConfiguracionScreen` (Dashboard deshabilitado para versión básica).
- 24/01/2026: Inclusión de `sync_provider.dart` y actualización de lógica en `crear_prestamo_screen.dart` (asignación cobrador).