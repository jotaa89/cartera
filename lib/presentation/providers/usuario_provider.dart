import 'dart:convert';
import 'package:carteras/data/repositories/usuario_repository.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/data/models/fast_hash.dart';
import 'package:carteras/exceptions/app_exceptions.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

class UsuarioProvider with ChangeNotifier {
  final UsuarioRepository _usuarioRepository = UsuarioRepository();

  List<Usuario> _usuarios = [];
  List<Usuario> get usuarios => _usuarios;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> loadUsuarios() async {
    _isLoading = true;
    _error = null;
    debugPrint('📥 [UsuarioProvider] Iniciando carga de usuarios...');
    notifyListeners();
    try {
      _usuarios = await _usuarioRepository.listarActivos();
      debugPrint('✅ [UsuarioProvider] ${_usuarios.length} usuarios cargados.');
    } catch (e) {
      debugPrint('❌ [UsuarioProvider] Error al cargar usuarios: $e');
      _error = "Error al cargar los usuarios: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Método para forzar la sincronización con la nube
  Future<void> syncUsuarios() async {
    debugPrint(
        '☁️ [UsuarioProvider] Iniciando sincronización manual de usuarios...');
    _isLoading = true;
    notifyListeners();

    try {
      await _usuarioRepository.syncUsuarios(); // Descarga de Firestore
      await loadUsuarios(); // Recarga la lista local
    } catch (e) {
      debugPrint('❌ [UsuarioProvider] Error sincronizando usuarios: $e');
      _error = "Error de conexión: No se pudieron descargar los datos.";
      await loadUsuarios(); // Intentamos mostrar lo local al menos
    }
  }

  // Método para subir usuarios locales a la nube manualmente
  Future<String> subirUsuariosNube() async {
    debugPrint('☁️ [UsuarioProvider] Subiendo usuarios locales a la nube...');
    _isLoading = true;
    notifyListeners();
    try {
      final count = await _usuarioRepository.subirUsuariosLocales();
      return "Se subieron/actualizaron $count usuarios en la nube.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> crearUsuario(String nombre, String pin, RolUsuario rol) async {
    debugPrint(
        '➕ [UsuarioProvider] Intentando crear usuario: $nombre (Rol: ${rol.name})');

    try {
      // 1. Generar UUID para offline-first
      final uuid = const Uuid().v4();
      debugPrint('🆔 [UsuarioProvider] UUID generado: $uuid');

      // 2. Generar email único para Firebase Auth
      final emailTemp = '$uuid@carteras.local';

      // 3. Crear usuario en Firebase Auth
      String? authUid;
      try {
        final userCredential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailTemp,
          password: pin, // Ahora son 6 caracteres, cumple requisito Firebase.
        );

        authUid = userCredential.user!.uid;
        debugPrint('✅ [UsuarioProvider] Firebase Auth UID: $authUid');

        // Cerrar sesión inmediatamente
        await FirebaseAuth.instance.signOut();
      } catch (e) {
        debugPrint(
            '⚠️ [UsuarioProvider] No se pudo crear en Firebase Auth: $e');
        authUid = null; // En modo offline quedará null
      }

      // 4. Calcular hash del PIN
      final pinHash = sha256.convert(utf8.encode(pin)).toString();

      // 5. Crear objeto Usuario con AMBOS IDs
      final nuevoUsuario = Usuario()
        ..id = uuid
        ..authUid = authUid
        ..nombre = nombre
        ..pinHash = pinHash
        ..rol = rol
        ..fechaCreacion = DateTime.now()
        ..activo = true;

      await _usuarioRepository.crear(nuevoUsuario);
      debugPrint(
          '✅ [UsuarioProvider] Usuario creado en BD. Recargando lista...');
      await loadUsuarios(); // Recargar la lista
    } on LimiteUsuariosException {
      debugPrint('⚠️ [UsuarioProvider] Límite de usuarios alcanzado.');
      // Relanzamos la excepción para que la UI la capture
      rethrow;
    } catch (e) {
      debugPrint('❌ [UsuarioProvider] Error crítico al crear usuario: $e');
      _error = "Error al guardar el usuario: $e";
      notifyListeners();
      rethrow;
    }
  }

  Future<void> editarUsuario(
      String id, String nombre, String? nuevoPin, RolUsuario rol) async {
    debugPrint('✏️ [UsuarioProvider] Editando usuario: $nombre');
    _isLoading = true;
    notifyListeners();

    try {
      final usuario = await _usuarioRepository.getUsuario(id);
      if (usuario == null) throw Exception("Usuario no encontrado");

      usuario.nombre = nombre;
      usuario.rol = rol;

      if (nuevoPin != null && nuevoPin.isNotEmpty) {
        usuario.pinHash = sha256.convert(utf8.encode(nuevoPin)).toString();
      }

      await _usuarioRepository.actualizar(usuario);
      await loadUsuarios();
    } catch (e) {
      debugPrint('❌ [UsuarioProvider] Error al editar usuario: $e');
      _error = "Error al editar usuario: $e";
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> cambiarEstadoUsuario(
      String usuarioId, bool nuevoEstado, String currentUserId) async {
    debugPrint(
        '🔄 [UsuarioProvider] Cambiando estado usuario $usuarioId a $nuevoEstado');
    if (usuarioId == currentUserId) {
      return "No puedes desactivarte a ti mismo.";
    }

    final usuario = await _usuarioRepository.getUsuario(usuarioId);
    if (usuario == null) {
      debugPrint(
          '⚠️ [UsuarioProvider] Usuario no encontrado para cambio de estado.');
      return "Usuario no encontrado";
    }

    if (usuario.rol == RolUsuario.admin && !nuevoEstado) {
      final adminCount =
          await _usuarioRepository.contarPorRol(RolUsuario.admin);
      if (adminCount <= 1) {
        return "No puedes desactivar al único administrador.";
      }
    }

    try {
      usuario.activo = nuevoEstado;
      await _usuarioRepository.actualizar(usuario);
      await loadUsuarios(); // Recargar la lista para reflejar el cambio
      return null; // Éxito
    } catch (e) {
      debugPrint('❌ [UsuarioProvider] Error al cambiar estado: $e');
      return "Error al cambiar el estado: $e";
    }
  }

  int getAdminCount() {
    return _usuarios.where((u) => u.rol == RolUsuario.admin && u.activo).length;
  }

  int getCobradorCount() {
    return _usuarios
        .where((u) => u.rol == RolUsuario.cobrador && u.activo)
        .length;
  }

  Future<String?> eliminarUsuario(
      String usuarioId, String currentUserId) async {
    debugPrint('🗑️ [UsuarioProvider] Eliminando usuario $usuarioId');
    if (usuarioId == currentUserId) {
      return "No puedes eliminar tu propio usuario.";
    }

    try {
      final usuario = await _usuarioRepository.getUsuario(usuarioId);
      if (usuario == null) return "Usuario no encontrado.";

      if (usuario.rol == RolUsuario.admin) {
        final adminCount =
            await _usuarioRepository.contarPorRol(RolUsuario.admin);
        if (adminCount <= 1) {
          return "No puedes eliminar al único administrador del sistema.";
        }
      }

      await _usuarioRepository.eliminar(usuarioId);
      await loadUsuarios();
      return null;
    } catch (e) {
      debugPrint('❌ [UsuarioProvider] Error al eliminar usuario: $e');
      return "Error al eliminar usuario: $e";
    }
  }
}
