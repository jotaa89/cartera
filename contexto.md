```dart
====================================
PRESTAMOS COLOMBIA - ARQUITECTURA ULTRA-COMPACTA
Flutter 3.24.5 | Riverpod 2.5.1 | Isar 3.1.0
====================================

=== pubspec.yaml ===
name: prestamos_colombia
version: 1.0.0+1
environment:
  sdk: '>=3.5.0 <4.0.0'
  flutter: 3.24.5

dependencies:
  flutter:
    sdk: flutter
  
  # STATE MANAGEMENT
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5
  
  # DATABASE
  isar: ^3.1.0+1
  isar_flutter_libs: ^3.1.0+1
  path_provider: ^2.1.4
  
  # UI
  image_picker: ^1.1.2
  cached_network_image: ^3.3.1
  
  # PDF
  pdf: ^3.11.1
  printing: ^5.13.2
  
  # UTILS
  intl: ^0.19.0
  crypto: ^3.0.5
  excel: ^4.0.3

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  build_runner: ^2.4.12
  isar_generator: ^3.1.0+1
  riverpod_generator: ^2.4.3
  riverpod_lint: ^2.3.13

flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/fonts/

====================================
MODELOS ISAR
====================================

=== lib/data/models/usuario.dart ===
[T] @collection [R] Usuario con roles [D] isar, crypto
Id id | nombre*[@Index] | pinHash*[@Index] | rol*[@Enumerated] | activo*=true | fechaCreacion*
LINKS: clientes←1:N[@Backlink] | prestamos←1:N[@Backlink]
ENUM: RolUsuario{admin,cobrador}
HASH: SHA256(pin4digitos)
⚠️ Validar pin antes hash | No guardar pin plano

=== lib/data/models/cliente.dart ===
[T] @collection [R] Cliente con referencias [D] isar
Id id | codigo*[@Index unique]"CLT-0001" | nombre*[@Index caseSensitive=false] 
cedula*[@Index unique] | telefono*[@Index] | direccion* | sector*
ref1Nombre* | ref1Tel* | ref2Nombre* | ref2Tel* | fotoPath? | observaciones?
fechaCreacion* | activo*=true
LINKS: cobrador→N:1 | prestamos←1:N[@Backlink] | estadosEsp←1:N[@Backlink]
⚠️ Validar cedula única | Foto<500KB comprimida

=== lib/data/models/prestamo.dart ===
[T] @collection [R] Préstamo con cuotas [D] isar
Id id | codigo*[@Index unique]"P-0001" | capital* | tipoPrestamo*[@Enumerated]
tasaInteres*=25.0 | cuotaDiaria*[calc] | fechaInicio*[@Index] | fechaVenc*[@Index]
diasPlazo*=25 | saldoPendiente* | estado*[@Index @Enumerated] | prestamoPadreId?
LINKS: cliente→N:1 | cobrador→N:1 | pagos←1:N[@Backlink] | renovacion←1:1[@Backlink]
ENUMS: TipoPrestamo{diario,semanal,quincenal} | Estado{activo,completado,renovado,moroso}
CALC: cuotaDiaria=(capital*1.25)/25 | mora=diasVencidos*cuota*0.05
⚠️ Recalc cuota si cambia capital | Transacción atómica en renovación

=== lib/data/models/pago.dart ===
[T] @collection [R] Registro pago diario [D] isar
Id id | fecha*[@Index] | monto* | moraExtra*=0.0 | notas? | sincronizado*=false
LINKS: prestamo→N:1
CALC: totalPago=monto+moraExtra
⚠️ Actualizar saldoPrestamo en transacción

=== lib/data/models/estado_especial.dart ===
[T] @collection [R] Estados cliente [D] isar
Id id | fecha*[@Index] | tipoEstado*[@Enumerated] | notas? | resuelto*=false
LINKS: cliente→N:1
ENUM: TipoEstadoEspecial{noEncontrado,mudado,promesa,telefonoApagado,enfermo,otro}
⚠️ Filtrar no resueltos en reportes

=== lib/data/models/renovacion.dart ===
[T] @collection [R] Vínculo préstamo viejo→nuevo [D] isar
Id id | abonoRealizado* | fechaRenovacion* | saldoAnterior* | saldoNuevo*
LINKS: prestamoOriginal→1:1 | prestamoNuevo→1:1
CALC: saldoNuevo=saldoAnterior-abono | capitalNuevo=saldoNuevo
⚠️ Validar ambos links existen | Marcar original como 'renovado'

====================================
SERVICIOS CORE
====================================

=== lib/core/services/isar_service.dart ===
[T] Singleton [R] Gestión BD Isar [D] isar, path_provider
static IsarService instance | Isar? _isar
MÉTODOS: get isar→Future<Isar>[lazy] | puedeCrearUsuario(ver)→Future<bool>
conteoUsuariosPorRol()→Future<Map<Rol,int>> | crearBackup()→Future<File>
restaurarBackup(path)→Future<void>[⚠️cerrar isar antes]
SCHEMAS: [Usuario,Cliente,Prestamo,Pago,EstadoEspecial,Renovacion]
INIT: await Isar.open(schemas, directory: dir.path)
⚠️ Singleton lazy | Cerrar antes restaurar | Índices auto por @Index

=== lib/core/services/version_service.dart ===
[T] Static [R] Feature flags + límites [D] app_version
static AppVersion _current=basica
MÉTODOS: setVersion(ver) | isFeatureAvailable(feat)→bool | getLimites()→LimitesUsuarios
FEATURES: exportExcel≥estandar | dashboard=premium | analisisAvanzado=premium
LÍMITES: basica(10usr:2admin+8cob) | estandar(17:2+15) | premium(50:5+45)
⚠️ Validar límites antes crear usuario

=== lib/core/services/pdf_service.dart ===
[T] Service [R] Generación PDFs [D] pdf, printing, intl
MÉTODOS: generarContratoPDF(pres,cli)→Future<File> | generarReporteDiaPDF(fecha,cob,tot)→Future<File>
FORMATO: A4 | Arial 10pt | Logo empresa | Términos legales
PATH: /Download/prestamos_colombia/contratos/ | /reportes/
⚠️ Validar permisos storage antes | Incluir fecha generación

=== lib/core/services/excel_service.dart ===
[T] Service [R] Exportar Excel [D] excel
MÉTODOS: exportarReporteMensual(mes,año,cob)→Future<File>
exportarCartera(cobradorId?)→Future<File>
SHEETS: Resumen|Cobros|Moras|Renovaciones
PATH: /Download/prestamos_colombia/reportes/
⚠️ Solo disponible ≥estandar | Validar en VersionService

====================================
UTILIDADES
====================================

=== lib/core/utils/fecha_utils.dart ===
[T] Static Utils [R] Fechas hábiles Colombia [D] intl
MÉTODOS: calcFechaVenc(inicio,dias)→DateTime[excluye dom+fest] | diasMora(venc)→int
esFestivo(fecha)→bool | festivosColombia(año)→List<DateTime>
calcJuevesSanto(año)→DateTime | calcCorpus(año)→DateTime[Pascua+60]
moverLunesSig(fecha)→DateTime[Ley Emiliani]
FESTIVOS_FIJOS: 1/1,1/5,20/7,7/8,25/12
FESTIVOS_MOV: 6/1,19/3,29/6,15/8,12/10,1/11,11/11,8/12
FESTIVOS_VAR: JuevesSanto,ViernesSanto,Corpus,SagradoCorazón
⚠️ Actualizar anual | Domingos siempre inhábiles

=== lib/core/utils/validators.dart ===
[T] Static Utils [R] Validaciones [D] -
MÉTODOS: validarCedula(str)→bool[10dígitos] | validarTel(str)→bool[7-10dígitos]
validarPin(str)→bool[4dígitos] | validarMonto(double)→bool[>0]
validarEmail(str)→bool[regex]
⚠️ Sanitizar inputs antes validar

=== lib/core/utils/image_utils.dart ===
[T] Static Utils [R] Compresión imágenes [D] image_picker, dart:io
MÉTODOS: comprimirImagen(File,quality=70)→Future<File> | pickAndCompress()→Future<File?>
LIMITS: maxWidth=1024 | maxHeight=1024 | quality=70 | maxSize=500KB
⚠️ Validar permisos cámara/galería

=== lib/core/constants/app_version.dart ===
[T] Enums+Config [R] Versiones app [D] -
ENUM: AppVersion{basica,estandar,premium}
ENUM: AppFeature{exportPDF,exportExcel,dashboard,estadisticas,analisisAvanzado}
CLASS: LimitesUsuarios{maxAdmins:int, maxCobradores:int, maxClientes:int?}
CONST: BASICA_MAX_USR=10 | ESTANDAR_MAX_USR=17 | PREMIUM_MAX_USR=50

=== lib/core/constants/app_constants.dart ===
[T] Constants [R] Constantes globales [D] -
CONST: APP_NAME="Préstamos Colombia" | TASA_INTERES=25.0 | DIAS_PLAZO=25
MORA_DIARIA=0.05 | MIN_ABONO_RENOVACION=10000.0
COLORS: colorPrimary | colorSecondary | colorError | colorSuccess | colorWarning
⚠️ No hardcodear en lógica de negocio

====================================
EXCEPCIONES
====================================

=== lib/core/exceptions/app_exceptions.dart ===
[T] Exceptions [R] Excepciones personalizadas [D] -
class LimiteUsuariosException implements Exception {
  final String message; final AppVersion version;
  LimiteUsuariosException(this.message, this.version);
}
class ValidationException implements Exception {
  final String field; final String message;
  ValidationException(this.field, this.message);
}
class DatabaseException implements Exception {
  final String operation; final String message;
  DatabaseException(this.operation, this.message);
}
class BackupException implements Exception {
  final String message;
  BackupException(this.message);
}
⚠️ Capturar específicamente | Logear errores

====================================
REPOSITORIOS
====================================

=== lib/data/repositories/usuario_repository.dart ===
[T] Repository [R] CRUD usuarios + validación límites [D] IsarService, VersionService
MÉTODOS: crear(Usuario)→Future<Usuario>[valida límites+rol] 
listarActivos()→Future<List<Usuario>>[activo=true order nombre]
buscarPorPin(pinHash)→Future<Usuario?> | actualizar(Usuario)→Future<void>
eliminar(id)→Future<void>[softDelete activo=false] | contarPorRol(rol)→Future<int>
VALIDACIONES: límites por versión | máx admins por rol | pin único
THROWS: LimiteUsuariosException | ValidationException
⚠️ NUNCA crear sin validar límites | Hash pin antes buscar

=== lib/data/repositories/cliente_repository.dart ===
[T] Repository [R] CRUD clientes [D] IsarService
MÉTODOS: crear(Cliente)→Future<Cliente>[genera CLT-XXXX]
listarPorCobrador(cobrId)→Future<List<Cliente>>[activo=true]
buscarPorCedula(ced)→Future<Cliente?> | buscarPorTelefono(tel)→Future<Cliente?>
actualizar(Cliente)→Future<void> | eliminar(id)→Future<void>[softDelete]
buscarPorNombre(query)→Future<List<Cliente>>[ilike] | contarActivos(cobrId)→Future<int>
VALIDACIONES: cedula única | min 2 refs completas | foto<500KB
GEN_CODIGO: CLT-{contador_padded_4}
⚠️ Validar unicidad cedula | Comprimir foto antes guardar

=== lib/data/repositories/prestamo_repository.dart ===
[T] Repository [R] CRUD préstamos + renovaciones [D] IsarService, FechaUtils
MÉTODOS: crear(Prestamo)→Future<Prestamo>[genera P-XXXX, calc cuota+fechaVenc]
listarActivosPorCobrador(id)→Future<List<Prestamo>>[estado=activo]
listarDelDia(cobrId,fecha)→Future<List<Prestamo>>[activos order mora DESC]
renovar(presId,abono)→Future<Prestamo>[transacción: marca renovado+crea nuevo+link]
actualizarSaldo(id,saldo)→Future<void> | marcarCompletado(id)→Future<void>
obtenerConMora()→Future<List<Prestamo>>[fechaVenc<hoy && estado=activo]
calcularEstadisticas(cobrId,fechaIni,fechaFin)→Future<Map>
GEN_CODIGO: P-{contador_padded_4}
CALC_RENOVACION: saldoNuevo=saldoActual-abono | capitalNuevo=saldoNuevo
⚠️ Renovación en transacción única | Calc cuota al crear/actualizar

=== lib/data/repositories/pago_repository.dart ===
[T] Repository [R] Registro pagos [D] IsarService, PrestamoRepository
MÉTODOS: registrar(presId,monto,moraExtra,notas?)→Future<Pago>[transacción: crea pago+actualiza saldo]
listarPorPrestamo(presId)→Future<List<Pago>>[order fecha DESC]
calcTotalCobradoHoy(cobrId)→Future<double>[suma pagos fecha=hoy]
obtenerHistorial31Dias(presId)→Future<Map<DateTime,Pago?>>[31 días con pago|null]
calcTotalMesCobrador(cobrId,mes,año)→Future<double>
TRANSACCIÓN: Pago+actualizarSaldo+marcarCompletado(si saldo=0)
⚠️ Siempre usar transacción | Validar monto>0

=== lib/data/repositories/estado_especial_repository.dart ===
[T] Repository [R] CRUD estados especiales [D] IsarService
MÉTODOS: crear(cliId,tipo,notas?)→Future<EstadoEspecial>
listarPorCliente(cliId,incluirResueltos=false)→Future<List<EstadoEspecial>>
marcarResuelto(id)→Future<void> | eliminar(id)→Future<void>
obtenerActivos()→Future<List<EstadoEspecial>>[resuelto=false]
⚠️ Filtrar resueltos en reportes diarios

====================================
PROVIDERS RIVERPOD
====================================

=== lib/presentation/providers/auth_provider.dart ===
[T] StateNotifier [R] Estado autenticación [D] riverpod, UsuarioRepository
class AuthState{Usuario? user; bool isAuth; bool isLoading;}
class AuthNotifier extends StateNotifier<AuthState> {
  final UsuarioRepository _repo;
  AuthNotifier(this._repo) : super(AuthState(null,false,false));
  Future<bool> login(String pin) async {
    state = state.copyWith(isLoading:true);
    final hash = sha256.convert(utf8.encode(pin)).toString();
    final user = await _repo.buscarPorPin(hash);
    if(user!=null && user.activo) {
      state = AuthState(user,true,false);
      return true;
    }
    state = AuthState(null,false,false);
    return false;
  }
  void logout() => state = AuthState(null,false,false);
}
final authProvider = StateNotifierProvider<AuthNotifier,AuthState>((ref) {
  final repo = ref.watch(usuarioRepositoryProvider);
  return AuthNotifier(repo);
});
⚠️ Hash pin antes buscar | Validar usuario activo

=== lib/presentation/providers/prestamo_provider.dart ===
[T] StateNotifier [R] Estado préstamos día [D] riverpod, PrestamoRepository
class PrestamosDelDiaState{List<Prestamo> prestamos; bool isLoading; String? error;}
class PrestamosDelDiaNotifier extends StateNotifier<PrestamosDelDiaState> {
  final PrestamoRepository _repo;
  Future<void> cargarDelDia(int cobrId, DateTime fecha) async {...}
  Future<bool> registrarPago(int presId, double monto, double mora) async {...}
  Future<Prestamo?> renovar(int presId, double abono) async {...}
}
final prestamosDelDiaProvider = StateNotifierProvider<PrestamosDelDiaNotifier,PrestamosDelDiaState>((ref) {
  final repo = ref.watch(prestamoRepositoryProvider);
  return PrestamosDelDiaNotifier(repo);
});
⚠️ Refresh después registrar pago | Validar monto>0

=== lib/presentation/providers/cliente_provider.dart ===
[T] StateNotifier [R] Estado clientes [D] riverpod, ClienteRepository
class ClienteState{List<Cliente> clientes; bool isLoading; Cliente? selected;}
class ClienteNotifier extends StateNotifier<ClienteState> {
  Future<void> cargarPorCobrador(int cobrId) async {...}
  Future<Cliente?> crear(Cliente cliente) async {...}
  Future<void> actualizar(Cliente cliente) async {...}
  Future<void> marcarEstadoEspecial(int cliId, TipoEstadoEspecial tipo, String? notas) async {...}
  void seleccionar(Cliente? cliente) => state = state.copyWith(selected: cliente);
}
final clienteProvider = StateNotifierProvider<ClienteNotifier,ClienteState>((ref) {...});
⚠️ Validar cedula única antes crear

=== lib/presentation/providers/repository_providers.dart ===
[T] Providers [R] Inyección dependencias repos [D] riverpod, repositories
final isarServiceProvider = Provider<IsarService>((ref) => IsarService.instance);
final usuarioRepositoryProvider = Provider<UsuarioRepository>((ref) {
  final isar = ref.watch(isarServiceProvider);
  return UsuarioRepository(isar);
});
final clienteRepositoryProvider = Provider<ClienteRepository>((ref) {...});
final prestamoRepositoryProvider = Provider<PrestamoRepository>((ref) {...});
final pagoRepositoryProvider = Provider<PagoRepository>((ref) {...});
final estadoEspecialRepositoryProvider = Provider<EstadoEspecialRepository>((ref) {...});
⚠️ Usar ref.watch para reactivity | Providers globales

====================================
SCREENS
====================================

=== lib/presentation/screens/login_screen.dart ===
[T] ConsumerStatefulWidget [R] Login con PIN [D] riverpod, AuthProvider
STATE: String _pin=""; bool _isLoading=false;
WIDGETS: PinKeypadWidget(onDigit,onDelete) | CircularProgressIndicator
LOGIC: acumula 4 dígitos → authProvider.login(_pin) → Navigator.pushReplacementNamed('/home')
VALIDATE: pin.length==4
⚠️ Limpiar pin después intento fallido | Mostrar error

=== lib/presentation/screens/home_screen.dart ===
[T] ConsumerStatefulWidget [R] Pantalla principal nav [D] riverpod
STATE: int _selectedIndex=0;
SCREENS: [ListaDiaScreen, ClientesScreen, ReportesScreen, ConfigScreen]
WIDGETS: BottomNavigationBar(4 items) | AppBar(title,logout)
PERMISOS_ROL: admin→todas | cobrador→oculta ConfigScreen
LOGOUT: authProvider.logout() → Navigator.pushReplacementNamed('/')
⚠️ Validar rol para mostrar opciones

=== lib/presentation/screens/lista_dia_screen.dart ===
[T] ConsumerStatefulWidget [R] Lista préstamos día [D] riverpod, PrestamosProvider
STATE: DateTime _fecha=DateTime.now(); String _filtro='todos';
WIDGETS: DatePicker | FilterChips(todos,pendiente,cobrado,mora)
ListView.builder(PrestamoCard) | FAB→RegistrarPagoScreen
COLORS_ESTADO: verde=cobradoHoy | amarillo=pendiente | rojo=mora | gris=noCobróAyer
ON_INIT: cargarDelDia(cobradorId, _fecha)
ON_TAP_CARD: Navigator.push(DetallePrestamoScreen)
⚠️ Refresh después registrar pago | Ordenar por mora DESC

=== lib/presentation/screens/detalle_prestamo_screen.dart ===
[T] ConsumerStatefulWidget [R] Detalle préstamo + historial [D] riverpod
PROPS: int prestamoId
WIDGETS: ResumenCard(capital,cuota,saldo,diasMora) | TablaPageos31Widget
BotonGrande("Registrar Pago")→RegistrarAbonoScreen
BotonGrande("Renovar",visible=saldo>0)→RenovacionScreen
InfoClienteCard(nombre,tel,sector)
TABS: [Resumen, Historial, Cliente]
⚠️ Actualizar después pago/renovación

=== lib/presentation/screens/registrar_abono_screen.dart ===
[T] ConsumerStatefulWidget [R] Form pago [D] riverpod
PROPS: int prestamoId
FORM: double _monto=cuotaDiaria[readonly] | double _moraExtra=0 | String? _notas
WIDGETS: TextField(moraExtra,teclado numérico) | TextField(notas,multiline)
ElevatedButton("Guardar")→pagoRepo.registrar() → Navigator.pop()
VALIDATE: moraExtra≥0
⚠️ Mostrar total=monto+mora | Deshabilitar botón si guardando

=== lib/presentation/screens/renovacion_screen.dart ===
[T] ConsumerStatefulWidget [R] Form renovación [D] riverpod
PROPS: int prestamoId
STATE: double _saldoActual[readonly]; double _abono=0; double _saldoNuevo[calc]
WIDGETS: Text(saldoActual) | TextField(abono,numérico) | Text(saldoNuevo,style bold)
ElevatedButton("Confirmar Renovación")→prestamoRepo.renovar() → Navigator.popUntil('/home')
CALC: saldoNuevo=saldoActual-abono
VALIDATE: abono>MIN_ABONO && abono≤saldoActual
⚠️ NO restricción por mora | Confirmar con Dialog antes renovar

=== lib/presentation/screens/clientes_screen.dart ===
[T] ConsumerStatefulWidget [R] Lista clientes cobrador [D] riverpod, ClienteProvider
STATE: String _query="";
WIDGETS: SearchBar(onChange) | ListView.builder(ClienteCard)
FAB→CrearClienteScreen | FilterChip(conPrestamos,sinPrestamos,conMora)
ON_TAP_CARD: Navigator.push(DetalleClienteScreen)
ON_LONG_PRESS: showModalBottomSheet(marcarEstadoEspecial)
⚠️ Refresh después crear/actualizar | Search con debounce 300ms

=== lib/presentation/screens/crear_cliente_screen.dart ===
[T] ConsumerStatefulWidget [R] Form crear/editar cliente [D] riverpod, ImagePicker
PROPS: Cliente? clienteEditar
FORM: nombre*, cedula*, telefono*, direccion*, sector*
ref1Nombre*, ref1Tel*, ref2Nombre*, ref2Tel* | File? _foto
WIDGETS: TextFormField(validators) | ImagePickerWidget(onPick,onDelete)
ElevatedButton("Guardar")→clienteRepo.crear() → Navigator.pop()
VALIDATE: cedula única | tel 7-10 dígitos | foto<500KB
⚠️ Comprimir foto antes guardar | Mostrar preview foto

=== lib/presentation/screens/crear_prestamo_screen.dart ===
[T] ConsumerStatefulWidget [R] Form crear préstamo [D] riverpod
PROPS: int? clienteId
FORM: Cliente? _cliente[dropdown o prop] | double _capital | TipoPrestamo _tipo=diario
DateTime _fechaInicio=hoy | int _diasPlazo=25
WIDGETS: ClienteSearchDropdown | TextField(capital,numérico)
DropdownButton(TipoPrestamo) | DatePicker(fechaInicio)
Text("Cuota diaria: ${_cuotaCalc}",style bold) | Text("Fecha venc: ${_fechaVencCalc}")
ElevatedButton("Crear Préstamo")→prestamoRepo.crear() → Navigator.pop()
CALC: cuota=(capital*1.25)/diasPlazo | fechaVenc=FechaUtils.calcVenc(inicio,plazo)
VALIDATE: capital≥50000 && capital≤10000000 | cliente!=null
⚠️ Mostrar cuota y vencimiento en tiempo real | Validar cliente sin préstamo activo

=== lib/presentation/screens/detalle_cliente_screen.dart ===
[T] ConsumerStatefulWidget [R] Detalle cliente + préstamos [D] riverpod
PROPS: int clienteId
WIDGETS: InfoClienteCard(foto,datos) | TabView[Préstamos,Referencias,Estados]
ListaPrestamos(activos,completados) | ListaEstadosEspeciales(activos,historial)
FAB→CrearPrestamoScreen(clienteId) | EditButton→CrearClienteScreen(cliente)
⚠️ Refresh después crear préstamo | Mostrar foto cliente grande

=== lib/presentation/screens/reportes_screen.dart ===
[T] ConsumerStatefulWidget [R] Reportes + exports [D] riverpod, PdfService
STATE: DateTime _fecha=hoy; String _tipoReporte='diario';
WIDGETS: SegmentedButton(diario,mensual) | DatePicker
ResumenCard(totalCobrado,numCobros,mora,renovaciones)
ListaTile(clientes por estado) | IconButton(downloadPDF,downloadExcel)
PERMISOS: PDF=todas | Excel≥estandar
ON_DOWNLOAD_PDF: PdfService.generarReporteDia() → share/open
ON_DOWNLOAD_EXCEL: ExcelService.exportarReporte() → share/open
⚠️ Validar feature disponible antes export | Mostrar loading durante generación

=== lib/presentation/screens/configuracion_screen.dart ===
[T] ConsumerStatefulWidget [R] Config app + gestión usuarios [D] riverpod
PERMISOS: solo admin
WIDGETS: ListTile(versión app) | ListTile(usuarios)→GestionUsuariosScreen
ListTile(backup)→BackupScreen | SwitchListTile(notificaciones)
⚠️ Validar rol admin en onInit | Redirect si no admin

=== lib/presentation/screens/gestion_usuarios_screen.dart ===
[T] ConsumerStatefulWidget [R] CRUD usuarios [D] riverpod
WIDGETS: ListView.builder(UsuarioCard[nombre,rol,activo])
FAB→CrearUsuarioScreen | SwipeToDelete(desactivar)
InfoCard(límites versión: X/Y usuarios)
VALIDATE: no eliminar último admin | validar límites antes crear
⚠️ Mostrar warning si cerca límite | No permitir reactivar si excede límite

=== lib/presentation/screens/crear_usuario_screen.dart ===
[T] ConsumerStatefulWidget [R] Form crear usuario [D] riverpod
FORM: String _nombre* | String _pin*[4 dígitos] | String _confirmPin* | RolUsuario _rol
WIDGETS: TextField(nombre) | PinInputField(pin,obscure) | PinInputField(confirm,obscure)
DropdownButton(RolUsuario) | ElevatedButton("Crear")
VALIDATE: pin==confirmPin | pin.length==4 | validar límites rol
HASH: sha256(pin) antes guardar
⚠️ Mostrar límites disponibles por rol | Limpiar pins si error

=== lib/presentation/screens/backup_screen.dart ===
[T] ConsumerStatefulWidget [R] Backup/Restaurar BD [D] riverpod, IsarService
WIDGETS: ElevatedButton("Crear Respaldo")→IsarService.crearBackup()
ListTile(últimos backups) | IconButton(restaurar,eliminar)
PERMISOS: storage read/write
ON_CREAR: genera .isar → /Download/backups/ → mostrar success
ON_RESTAURAR: showDialog(confirm) → IsarService.restaurarBackup() → restart app
⚠️ Cerrar isar antes restaurar | Validar integridad archivo

====================================
WIDGETS REUTILIZABLES
====================================

=== lib/presentation/widgets/prestamo_card.dart ===
[T] StatelessWidget [R] Card préstamo en lista [D] -
PROPS: Prestamo prestamo; VoidCallback onTap;
WIDGETS: Card(elevation 2) | Row[EstadoIndicador | Column(clienteNombre,cuota,saldo) | Icon(→)]
STYLE: padding 12 | borderRadius 8
⚠️ Formato moneda con NumberFormat

=== lib/presentation/widgets/cliente_card.dart ===
[T] StatelessWidget [R] Card cliente en lista [D] -
PROPS: Cliente cliente; VoidCallback onTap; VoidCallback? onLongPress;
WIDGETS: Card | ListTile[CircleAvatar(foto?) | title(nombre) | subtitle(tel+sector) | trailing(codigo)]
⚠️ Mostrar foto placeholder si null | Badge con num préstamos activos

=== lib/presentation/widgets/tabla_pagos_widget.dart ===
[T] ConsumerStatefulWidget [R] Tabla 31 días pagos [D] riverpod, PagoRepository
PROPS: int prestamoId
STATE: Map<DateTime,Pago?> _historial={}; bool _isLoading=true;
WIDGETS: GridView.builder(31 celdas 7x5) | cada celda: Container[día+ícono]
ICONS: ✓(verde)=cobrado | ✗(rojo)=noCobrado+mora | ○(gris)=futuro | -(amarillo)=hoy pendiente
LEGEND: Row[4 chips explicando colores]
ON_INIT: pagoRepo.obtenerHistorial31Dias()
ON_TAP_CELDA: showDialog(detalle pago) si existe
⚠️ Marcar día actual con borde | Scroll horizontal si overflow

=== lib/presentation/widgets/estado_indicador.dart ===
[T] StatelessWidget [R] Círculo color según estado [D] -
PROPS: Prestamo prestamo; bool? cobradoHoy;
LOGIC: 
  cobradoHoy==true → verde
  diasMora>0 → rojo
  estado==activo → amarillo
  estado==completado → verde con ✓
  !cobróAyer → gris
WIDGET: Container(24x24, circular, color) | Icon(check/warning) opcional
⚠️ Calcular diasMora con FechaUtils

=== lib/presentation/widgets/pin_keypad.dart ===
[T] StatelessWidget [R] Teclado numérico PIN [D] -
PROPS: Function(String) onDigitPressed; VoidCallback onDeletePressed;
WIDGETS: GridView(4x3) | TextButton(0-9) circular | IconButton(backspace)
LAYOUT: [1,2,3] [4,5,6] [7,8,9] [vacio,0,delete]
STYLE: números grandes bold | botones 60x60
⚠️ Haptic feedback al presionar | Sonido opcional

=== lib/presentation/widgets/pin_input_field.dart ===
[T] StatefulWidget [R] Input PIN con círculos [D] -
PROPS: Function(String) onChanged; bool obscure=true; int length=4;
STATE: String _value="";
WIDGETS: Row[4 Container(círculos)] | TextField invisible focus
VISUAL: círculos vacíos(borde) → llenos(filled) según _value.length
⚠️ Auto-focus | Limpiar al completar 4 dígitos

=== lib/presentation/widgets/resumen_prestamo_card.dart ===
[T] StatelessWidget [R] Card resumen préstamo [D] -
PROPS: Prestamo prestamo
WIDGETS: Card | Column[
  Row(label:"Capital" | valor bold)
  Row("Cuota diaria" | valor)
  Row("Días mora" | valor rojo si >0)
  Row("Saldo pendiente" | valor bold grande)
  Divider | Row("Pagado" | valor verde) ]
STYLE: padding 16 | colores semánticos
⚠️ Formato moneda | Resaltar saldo

=== lib/presentation/widgets/cliente_search_dropdown.dart ===
[T] ConsumerStatefulWidget [R] Dropdown búsqueda clientes [D] riverpod
PROPS: int cobradorId; Function(Cliente?) onSelected; Cliente? initialValue;
STATE: String _query=""; List<Cliente> _results=[];
WIDGETS: DropdownSearch<Cliente>(
  asyncItems: (q) → clienteRepo.buscarPorNombre(q)
  itemAsString: (c) → "${c.nombre} - ${c.cedula}"
  onChanged: onSelected )
⚠️ Debounce 300ms | Mostrar "Sin resultados" | Filtrar solo activos

=== lib/presentation/widgets/info_cliente_card.dart ===
[T] StatelessWidget [R] Card info cliente [D] -
PROPS: Cliente cliente
WIDGETS: Card | Column[
  Row[CircleAvatar(foto,radio 40) | Column(nombre bold, cedula)]
  Divider
  ListTile(Icon phone, tel, onTap: launchUrl)
  ListTile(Icon location, direccion+sector)
  ExpansionTile("Referencias") | Column(ref1,ref2) ]
STYLE: padding 16 | elevation 2
⚠️ Foto placeholder | Launch tel con url_launcher

=== lib/presentation/widgets/estado_especial_chip.dart ===
[T] StatelessWidget [R] Chip estado especial [D] -
PROPS: TipoEstadoEspecial tipo
COLORS: noEncontrado=rojo | mudado=naranja | promesa=azul | telefonoApagado=gris | enfermo=morado
WIDGETS: Chip(label,color,icon)
ICONS: noEncontrado=person_off | mudado=moving | promesa=handshake | telefonoApagado=phone_disabled | enfermo=sick
⚠️ Texto capitalizado | Tamaño compacto

=== lib/presentation/widgets/boton_grande.dart ===
[T] StatelessWidget [R] Botón acción principal [D] -
PROPS: String text; VoidCallback onPressed; IconData? icon; Color? color; bool isLoading=false;
WIDGETS: ElevatedButton(
  child: isLoading ? CircularProgressIndicator(white) : Row[Icon | Text]
  style: height 56, padding 24, borderRadius 12 )
⚠️ Deshabilitar si isLoading | Colores semánticos

=== lib/presentation/widgets/filter_chip_group.dart ===
[T] StatefulWidget [R] Grupo chips filtro [D] -
PROPS: List<String> options; String selected; Function(String) onChanged;
STATE: String _selected
WIDGETS: Wrap(spacing 8, chips FilterChip(
  label,
  selected: _selected==option,
  onSelected: (bool) → onChanged(option) ))
⚠️ Scroll horizontal si muchas opciones

=== lib/presentation/widgets/empty_state_widget.dart ===
[T] StatelessWidget [R] Estado vacío [D] -
PROPS: String message; IconData icon; String? actionText; VoidCallback? onAction;
WIDGETS: Center | Column[
  Icon(icon, size 80, color grey)
  SizedBox(16)
  Text(message, style subtitle grey)
  if(actionText) ElevatedButton(actionText, onAction) ]
⚠️ Usar cuando lista vacía

====================================
DIALOGS Y BOTTOM SHEETS
====================================

=== lib/presentation/dialogs/confirmar_renovacion_dialog.dart ===
[T] StatelessWidget [R] Dialog confirmación renovación [D] -
PROPS: double saldoActual; double abono; double saldoNuevo;
WIDGETS: AlertDialog(
  title: "Confirmar Renovación"
  content: Column[Text("Saldo actual: $saldoActual") | Text("Abono: $abono") | Divider | Text("Nuevo préstamo: $saldoNuevo",bold)]
  actions: [TextButton("Cancelar"), ElevatedButton("Confirmar")] )
⚠️ Formato moneda | Resaltar nuevo monto

=== lib/presentation/dialogs/seleccionar_estado_especial_dialog.dart ===
[T] StatefulWidget [R] Dialog seleccionar estado [D] -
PROPS: Function(TipoEstadoEspecial,String?) onConfirm;
STATE: TipoEstadoEspecial? _selected; String _notas="";
WIDGETS: AlertDialog(
  content: Column[
    DropdownButton<TipoEstadoEspecial>(items, onChanged)
    TextField(notas, multiline, decoration: "Notas opcionales") ]
  actions: [TextButton("Cancelar"), ElevatedButton("Guardar")] )
⚠️ Validar selección antes confirmar

=== lib/presentation/bottom_sheets/opciones_cliente_bottom_sheet.dart ===
[T] StatelessWidget [R] Bottom sheet opciones cliente [D] -
PROPS: Cliente cliente; Function(String) onOptionSelected;
WIDGETS: Container | Column[
  ListTile(Icon edit, "Editar cliente", onTap)
  ListTile(Icon add, "Nuevo préstamo", onTap)
  ListTile(Icon warning, "Marcar estado especial", onTap)
  ListTile(Icon history, "Ver historial", onTap)
  if(admin) ListTile(Icon delete, "Desactivar", onTap, red) ]
PERMISOS: delete solo admin
⚠️ Navigator.pop() después onTap

=== lib/presentation/bottom_sheets/detalle_pago_bottom_sheet.dart ===
[T] StatelessWidget [R] Bottom sheet detalle pago [D] -
PROPS: Pago pago
WIDGETS: Container | Column[
  Text("Pago ${DateFormat.yMd().format(pago.fecha)}",style title)
  Divider
  Row("Cuota:" | Text("\$${pago.monto}"))
  if(pago.moraExtra>0) Row("Mora:" | Text("\$${pago.moraExtra}",red))
  Divider
  Row("Total:" | Text("\$${pago.monto+pago.moraExtra}",bold))
  if(pago.notas!=null) Text("Notas: ${pago.notas}",style caption) ]
⚠️ Formato moneda | Mostrar hora también

====================================
NAVEGACIÓN Y RUTAS
====================================

=== lib/core/router/app_router.dart ===
[T] Class [R] Definición rutas [D] -
class AppRoutes {
  static const String login = '/';
  static const String home = '/home';
  static const String listaDia = '/lista-dia';
  static const String detallePrestamo = '/detalle-prestamo';
  static const String registrarAbono = '/registrar-abono';
  static const String renovacion = '/renovacion';
  static const String clientes = '/clientes';
  static const String crearCliente = '/crear-cliente';
  static const String detalleCliente = '/detalle-cliente';
  static const String crearPrestamo = '/crear-prestamo';
  static const String reportes = '/reportes';
  static const String configuracion = '/configuracion';
  static const String gestionUsuarios = '/gestion-usuarios';
  static const String crearUsuario = '/crear-usuario';
  static const String backup = '/backup';
}

static Map<String, WidgetBuilder> routes = {
  AppRoutes.login: (ctx) => LoginScreen(),
  AppRoutes.home: (ctx) => HomeScreen(),
  // ... resto de rutas
};

static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  // Manejo de rutas con parámetros
  switch(settings.name) {
    case AppRoutes.detallePrestamo:
      final id = settings.arguments as int;
      return MaterialPageRoute(builder: (_) => DetallePrestamoScreen(prestamoId: id));
    // ... resto
  }
}
⚠️ Usar constantes para evitar typos | Validar argumentos

====================================
TEMA Y ESTILOS
====================================

=== lib/core/theme/app_theme.dart ===
[T] Class [R] Tema aplicación [D] flutter/material
class AppTheme {
  static const Color primaryColor = Color(0xFF2196F3);
  static const Color secondaryColor = Color(0xFF03A9F4);
  static const Color errorColor = Color(0xFFE53935);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color moraColor = Color(0xFFD32F2F);
  
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      error: errorColor,
    ),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    cardTheme: CardTheme(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      filled: true,
      fillColor: Colors.grey[100],
    ),
  );
  
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.dark,
      error: errorColor,
    ),
    // ... resto config dark
  );
}
⚠️ Colores semánticos consistentes | Material 3

=== lib/core/theme/text_styles.dart ===
[T] Class [R] Estilos texto [D] flutter/material
class AppTextStyles {
  static const TextStyle titleLarge = TextStyle(fontSize: 24, fontWeight: FontWeight.bold);
  static const TextStyle titleMedium = TextStyle(fontSize: 20, fontWeight: FontWeight.w600);
  static const TextStyle bodyLarge = TextStyle(fontSize: 16, fontWeight: FontWeight.normal);
  static const TextStyle bodyMedium = TextStyle(fontSize: 14, fontWeight: FontWeight.normal);
  static const TextStyle caption = TextStyle(fontSize: 12, color: Colors.grey);
  
  static TextStyle moneyStyle(double amount) => TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: amount < 0 ? AppTheme.errorColor : Colors.black,
  );
  
  static TextStyle moraStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.moraColor);
}
⚠️ Usar theme extensions para consistencia

====================================
FORMATTERS Y HELPERS
====================================

=== lib/core/utils/formatters.dart ===
[T] Static Utils [R] Formateo datos [D] intl
class Formatters {
  static final NumberFormat moneyFormat = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );
  
  static final DateFormat dateFormat = DateFormat('dd/MM/yyyy', 'es_CO');
  static final DateFormat dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm', 'es_CO');
  static final DateFormat shortDateFormat = DateFormat('dd/MMM', 'es_CO');
  
  static String formatMoney(double amount) => moneyFormat.format(amount);
  static String formatDate(DateTime date) => dateFormat.format(date);
  static String formatDateTime(DateTime date) => dateTimeFormat.format(date);
  
  static String formatTelefono(String tel) {
    if(tel.length == 10) return '${tel.substring(0,3)} ${tel.substring(3,6)} ${tel.substring(6)}';
    return tel;
  }
  
  static String formatCedula(String cedula) {
    if(cedula.length >= 7) {
      return cedula.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
    }
    return cedula;
  }
}
⚠️ Locale español Colombia | Formato sin centavos

=== lib/core/utils/debouncer.dart ===
[T] Class [R] Debounce para búsquedas [D] -
class Debouncer {
  final Duration delay;
  Timer? _timer;
  
  Debouncer({this.delay = const Duration(milliseconds: 300)});
  
  void call(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }
  
  void dispose() => _timer?.cancel();
}
⚠️ Disponer en dispose() del widget

=== lib/core/utils/permission_handler.dart ===
[T] Static Utils [R] Manejo permisos [D] permission_handler
class PermissionHandler {
  static Future<bool> requestCamera() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }
  
  static Future<bool> requestStorage() async {
    if(Platform.isAndroid) {
      if(await Permission.storage.request().isGranted) return true;
      if(await Permission.manageExternalStorage.request().isGranted) return true;
    }
    return false;
  }
  
  static Future<void> openAppSettings() async {
    await openAppSettings();
  }
}
⚠️ Android 11+ requiere manageExternalStorage | Mostrar rationale antes request

====================================
MAIN Y CONFIGURACIÓN
====================================

=== lib/main.dart ===
[T] Entry Point [R] Inicialización app [D] flutter, riverpod, isar
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar Isar
  await IsarService.instance.isar;
  
  // Configurar versión
  VersionService.setVersion(AppVersion.basica);
  
  // Configurar orientación
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  runApp(
    ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.APP_NAME,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      initialRoute: AppRoutes.login,
      routes: AppRoutes.routes,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      locale: Locale('es', 'CO'),
      supportedLocales: [Locale('es', 'CO')],
    );
  }
}
⚠️ Async main | Inicializar Isar antes runApp | Portrait only

====================================
CONFIGURACIÓN ANDROID
====================================

=== android/app/src/main/AndroidManifest.xml ===
[T] Config [R] Permisos y configuración [D] -
<manifest>
  <uses-permission android:name="android.permission.INTERNET"/>
  <uses-permission android:name="android.permission.CAMERA"/>
  <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
  <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
  <uses-permission android:name="android.permission.MANAGE_EXTERNAL_STORAGE"
      tools:ignore="ScopedStorage"/>
  
  <application
    android:label="Préstamos Colombia"
    android:icon="@mipmap/ic_launcher"
    android:requestLegacyExternalStorage="true">
    <activity
      android:name=".MainActivity"
      android:configChanges="orientation|keyboardHidden|keyboard|screenSize|locale"
      android:hardwareAccelerated="true"
      android:windowSoftInputMode="adjustResize"
      android:screenOrientation="portrait">
      <intent-filter>
        <action android:name="android.intent.action.MAIN"/>
        <category android:name="android.intent.category.LAUNCHER"/>
      </intent-filter>
    </activity>
  </application>
</manifest>
⚠️ Android 11+ scoped storage | requestLegacyExternalStorage

=== android/app/build.gradle ===
[T] Config [R] Build configuración [D] -
android {
    compileSdkVersion 34
    defaultConfig {
        applicationId "com.tuempresa.prestamos_colombia"
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
        multiDexEnabled true
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            shrinkResources true
        }
    }
}
⚠️ minSdk 21 para Isar | multiDex | ProGuard rules

====================================
MEJORES PRÁCTICAS Y WARNINGS
====================================

🔒 SEGURIDAD:
- NUNCA guardar PINs en texto plano (siempre SHA-256)
- Validar entrada usuario antes queries BD
- Sanitizar datos antes mostrar en UI
- No logear información sensible (PINs, cédulas)

⚡ PERFORMANCE:
- Usar .where() índices Isar para queries rápidas
- Lazy load listas grandes con pagination
- Comprimir imágenes antes guardar
- Cachear cálculos costosos (cuotas, moras)

🔄 ESTADO RIVERPOD:
- Usar StateNotifier para lógica compleja
- Provider para dependencias
- FutureProvider para data async
- ConsumerWidget para escuchar cambios
- ref.watch para reactividad, ref.read para eventos

💾 BASE DE DATOS:
- SIEMPRE usar transacciones para operaciones múltiples
- Cerrar Isar antes restaurar backup
- Validar integridad datos antes writes
- Índices en campos de búsqueda frecuente

🎨 UI/UX:
- Loading states en operaciones async
- Error states con mensajes claros
- Empty states con call-to-action
- Confirmación en acciones destructivas
- Feedback visual inmediato (snackbars)

📱 RESPONSIVE:
- SafeArea para notch/bottom bar
- MediaQuery para tamaños dinámicos
- LayoutBuilder para responsive layout
- Scroll widgets para overflow
- Keyboard handling (resize, dismiss)

🧪 TESTING (siguiente fase):
- Unit tests para utils y cálculos
- Widget tests para componentes
- Integration tests para flujos críticos
- Mock repositories para tests

====================================
ESTRUCTURA DE CARPETAS FINAL
====================================

lib/
├── main.dart
├── core/
│   ├── constants/
│   │   ├── app_constants.dart
│   │   └── app_version.dart
│   ├── exceptions/
│   │   └── app_exceptions.dart
│   ├── router/
│   │   └── app_router.dart
│   ├── services/
│   │   ├── excel_service.dart
│   │   ├── isar_service.dart
│   │   ├── pdf_service.dart
│   │   └── version_service.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── text_styles.dart
│   └── utils/
│       ├── debouncer.dart
│       ├── fecha_utils.dart
│       ├── formatters.dart
│       ├── image_utils.dart
│       ├── permission_handler.dart
│       └── validators.dart
├── data/
│   ├── models/
│   │   ├── cliente.dart
│   │   ├── estado_especial.dart
│   │   ├── pago.dart
│   │   ├── prestamo.dart
│   │   ├── renovacion.dart
│   │   └── usuario.dart
│   └── repositories/
│       ├── cliente_repository.dart
│       ├── estado_especial_repository.dart
│       ├── pago_repository.dart
│       ├── prestamo_repository.dart
│       └── usuario_repository.dart
└── presentation/
    ├── bottom_sheets/
    │   ├── detalle_pago_bottom_sheet.dart
    │   └── opciones_cliente_bottom_sheet.dart
    ├── dialogs/
    │   ├── confirmar_renovacion_dialog.dart
    │   └── seleccionar_estado_especial_dialog.dart
    ├── providers/
    │   ├── auth_provider.dart
    │   ├── cliente_provider.dart
    │   ├── prestamo_provider.dart
    │   └── repository_providers.dart
    ├── screens/
    │   ├── backup_screen.dart
    │   ├── clientes_screen.dart
    │   ├── configuracion_screen.dart
    │   ├── crear_cliente_screen.dart
    │   ├── crear_prestamo_screen.dart
    │   ├── crear_usuario_screen.dart
    │   ├── detalle_cliente_screen.dart
    │   ├── detalle_prestamo_screen.dart
    │   ├── gestion_usuarios_screen.dart
    │   ├── home_screen.dart
    │   ├── lista_dia_screen.dart
    │   ├── login_screen.dart
    │   ├── registrar_abono_screen.dart
    │   ├── renovacion_screen.dart
    │   └── reportes_screen.dart
    └── widgets/
        ├── boton_grande.dart
        ├── cliente_card.dart
        ├── cliente_search_dropdown.dart
        ├── empty_state_widget.dart
        ├── estado_especial_chip.dart
        ├── estado_indicador.dart
        ├── filter_chip_group.dart
        ├── info_cliente_card.dart
        ├── pin_input_field.dart
        ├── pin_keypad.dart
        ├── prestamo_card.dart
        ├── resumen_prestamo_card.dart
        └── tabla_pagos_widget.dart

====================================
CHECKLIST IMPLEMENTACIÓN
====================================

✅ FASE 1 - CORE (Día 1-2):
□ Configurar pubspec.yaml
□ Crear modelos Isar + generadores
□ Implementar IsarService
□ Implementar VersionService
□ Crear utils (FechaUtils, Validators, Formatters)
□ Crear excepciones personalizadas

✅ FASE 2 - REPOSITORIOS (Día 3):
□ UsuarioRepository
□ ClienteRepository
□ PrestamoRepository
□ PagoRepository
□ EstadoEspecialRepository

✅ FASE 3 - PROVIDERS (Día 4):
□ AuthProvider
□ ClienteProvider
□ PrestamoProvider
□ Repository providers

✅ FASE 4 - UI BÁSICA (Día 5-6):
□ Theme + TextStyles
□ Router + rutas
□ LoginScreen + PinKeypad
□ HomeScreen + navegación
□ Widgets reutilizables básicos

✅ FASE 5 - FLUJO PRÉSTAMOS (Día 7-8):
□ ListaDiaScreen
□ DetallePrestamoScreen
□ RegistrarAbonoScreen
□ RenovacionScreen
□ TablaPagosWidget

✅ FASE 6 - FLUJO CLIENTES (Día 9-10):
□ ClientesScreen
□ CrearClienteScreen
□ DetalleClienteScreen
□ CrearPrestamoScreen
□ Estados especiales

✅ FASE 7 - REPORTES (Día 11-12):
□ PdfService
□ ExcelService
□ ReportesScreen
□ Generación documentos

✅ FASE 8 - ADMIN (Día 13):
□ ConfiguracionScreen
□ GestionUsuariosScreen
□ CrearUsuarioScreen
□ BackupScreen

✅ FASE 9 - PULIDO (Día 14-15):
□ Dialogs y BottomSheets
□ Error handling completo
□ Loading states
□ Empty states
□ Permisos Android
□ Testing básico
□ Optimización performance

====================================
FIN ARQUITECTURA ULTRA-COMPACTA
====================================