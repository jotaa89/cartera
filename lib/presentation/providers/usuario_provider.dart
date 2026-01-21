import 'dart:convert';
import 'package:carteras/data/repositories/usuario_repository.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/data/models/fast_hash.dart';
import 'package:carteras/exceptions/app_exceptions.dart';
import 'package:crypto/crypto.dart';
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
    notifyListeners();
    try {
      _usuarios = await _usuarioRepository.listarActivos();
    } catch (e) {
      _error = "Error al cargar los usuarios: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> crearUsuario(String nombre, String pin, RolUsuario rol) async {
    final pinHash = sha256.convert(utf8.encode(pin)).toString();
    final nuevoUsuario = Usuario()
      ..id = const Uuid().v4()
      ..nombre = nombre
      ..pinHash = pinHash
      ..rol = rol
      ..fechaCreacion = DateTime.now()
      ..activo = true;

    try {
      await _usuarioRepository.crear(nuevoUsuario);
      await loadUsuarios(); // Recargar la lista
    } on LimiteUsuariosException {
      // Relanzamos la excepción para que la UI la capture
      rethrow;
    } catch (e) {
      _error = "Error al guardar el usuario: $e";
      notifyListeners();
      rethrow;
    }
  }

  Future<String?> cambiarEstadoUsuario(
      String usuarioId, bool nuevoEstado, String currentUserId) async {
    if (usuarioId == currentUserId) {
      return "No puedes desactivarte a ti mismo.";
    }

    final usuario = await _usuarioRepository.getUsuario(usuarioId);
    if (usuario == null) return "Usuario no encontrado";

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
      return "Error al eliminar usuario: $e";
    }
  }
}
