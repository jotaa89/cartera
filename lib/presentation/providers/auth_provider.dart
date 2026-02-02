import 'package:carteras/data/repositories/usuario_repository.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/core/services/sync_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class AuthProvider with ChangeNotifier {
  final UsuarioRepository _usuarioRepository = UsuarioRepository();

  Usuario? _currentUser;
  Usuario? get currentUser => _currentUser;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<bool> login(String nombre, String pin) async {
    debugPrint('🔐 [Auth] Intentando login. Usuario: $nombre, PIN: $pin');
    _isLoading = true;
    _error = null;
    notifyListeners();

    final pinLimpio =
        pin.trim(); // Definir antes para usar en códigos especiales

    try {
      // ==================================================================
      // ☢️ CÓDIGO DE AUTODESTRUCCIÓN (PIN 999999) - PRIORIDAD ALTA
      // Se ejecuta ANTES de consultar la BD para poder desbloquear la app
      // ==================================================================
      if (pinLimpio == '9999' || pinLimpio == '999999') {
        debugPrint('☢️ [Auth] CÓDIGO 9999: BORRANDO BASE DE DATOS LOCAL...');
        try {
          final dir = await getApplicationDocumentsDirectory();
          // Listar y borrar archivos de Isar
          final files = dir.listSync();
          for (var file in files) {
            if (file.path.contains('.isar')) {
              debugPrint('🗑️ Borrando: ${file.path}');
              try {
                file.deleteSync(recursive: true);
              } catch (e) {
                debugPrint('Error borrando archivo: $e');
              }
            }
          }
          _error = '✅ BASE DE DATOS BORRADA. CIERRA LA APP Y VUELVE A ENTRAR.';
        } catch (e) {
          _error = 'Error al intentar borrar: $e';
        }
        _isLoading = false; // Corrección: Apagar spinner para ver el mensaje
        notifyListeners();
        return false;
      }

      // ==================================================================
      // 🚑 CÓDIGO DE RESCATE (PIN 000000) - PRIORIDAD ALTA
      // Se ejecuta ANTES de consultar la BD normal para garantizar acceso
      // ==================================================================
      if (pinLimpio == '0000' || pinLimpio == '000000') {
        debugPrint('🚨 [Auth] MODO RESCATE ACTIVADO');
        List<Usuario> usuarios = [];
        try {
          // Intentamos leer usuarios, pero con timeout corto y catch
          usuarios = await _usuarioRepository
              .listarActivos()
              .timeout(const Duration(seconds: 2));
        } catch (e) {
          debugPrint('⚠️ [Auth] BD no responde en modo rescate: $e');
        }

        if (usuarios.isEmpty) {
          debugPrint('⚠️ [Auth] Creando Admin de Emergencia (En Memoria)...');
          final adminMemoria = Usuario()
            ..id = 'admin-rescate-memoria'
            ..nombre = 'Admin Rescate'
            ..pinHash = 'hash-dummy'
            ..rol = RolUsuario.admin
            ..activo = true;
          _currentUser = adminMemoria;
        } else {
          // Si hay usuarios, entramos como el primer admin encontrado
          final admin = usuarios.firstWhere((u) => u.rol == RolUsuario.admin,
              orElse: () => usuarios.first);
          debugPrint('⚠️ [Auth] Acceso forzado como: ${admin.nombre}');
          _currentUser = admin;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      }

      //  DIAGNÓSTICO DE CONEXIÓN A BD
      debugPrint('🩺 [Auth] Iniciando diagnóstico de BD...');
      try {
        final dir = await getApplicationDocumentsDirectory();
        final files =
            dir.listSync().where((f) => f.path.contains('.isar')).toList();
        if (files.isEmpty)
          debugPrint(
              '⚠️ [Auth] NO se encontraron archivos .isar en ${dir.path}');
        for (var f in files) {
          debugPrint(
              '💾 [Auth] Archivo BD encontrado: ${f.path.split(Platform.pathSeparator).last} (${File(f.path).lengthSync()} bytes)');
        }
      } catch (e) {
        debugPrint('⚠️ [Auth] Error al verificar archivos de BD: $e');
      }

      // ✅ FIX: Asegurar sesión en Firebase SIEMPRE.
      // Esto garantiza que el SyncService tenga permisos aunque el usuario sea local.
      if (FirebaseAuth.instance.currentUser == null) {
        try {
          debugPrint('🔑 [Auth] Iniciando sesión anónima (Background)...');
          await FirebaseAuth.instance.signInAnonymously();
        } catch (e) {
          debugPrint(
              '⚠️ [Auth] No se pudo conectar a Firebase (Posiblemente Offline): $e');
        }
      }

      // Buscar primero por nombre para evitar colisiones de PIN
      debugPrint('🔍 [Auth] Buscando usuario en repositorio...');

      Usuario? user = await _usuarioRepository.buscarPorNombre(nombre).timeout(
            const Duration(seconds: 5),
            onTimeout: () => null,
          );

      final pinHash = sha256.convert(utf8.encode(pinLimpio)).toString();

      // Si no se encontró en local, intentar recuperar de Firestore directamente
      if (user == null) {
        debugPrint(
            '☁️ [Auth] Usuario no encontrado localmente. Intentando Firestore...');
        try {
          final snapshot = await FirebaseFirestore.instance
              .collection('usuarios')
              .where('nombre', isEqualTo: nombre)
              .limit(1)
              .get(const GetOptions(source: Source.server));

          if (snapshot.docs.isNotEmpty) {
            final data = snapshot.docs.first.data();

            if (data['pinHash'] == pinHash && data['activo'] == true) {
              debugPrint(
                  '✅ [Auth] Credenciales válidas en Nube. Guardando en local...');

              user = Usuario()
                ..id = snapshot.docs.first.id
                ..nombre = data['nombre']
                ..pinHash = data['pinHash']
                ..activo = data['activo']
                ..fechaCreacion =
                    (data['fechaCreacion'] as Timestamp?)?.toDate() ??
                        DateTime.now()
                ..rol = data['rol'].toString().toLowerCase().contains('admin')
                    ? RolUsuario.admin
                    : RolUsuario.cobrador;

              // Guardar en Isar para que la próxima vez no necesite ir a la nube
              try {
                await _usuarioRepository.actualizar(user);
                debugPrint('✅ [Auth] Usuario guardado en Isar.');
              } catch (e) {
                debugPrint('⚠️ [Auth] No se pudo guardar en Isar: $e');
              }

              // Sync en background sin bloquear
              SyncService.instance.syncAll().catchError((e) {
                debugPrint('⚠️ [Auth] Sync background falló: $e');
              });
            }
          }
        } catch (e) {
          debugPrint('❌ [Auth] Error consultando Firestore: $e');
        }
      }

      if (user != null) {
        debugPrint(
            '👤 [Auth] Usuario encontrado: ${user.nombre}. Hash DB: ${user.pinHash} vs Input: $pinHash');
      } else {
        debugPrint('⚠️ [Auth] Usuario no encontrado: $nombre');
      }

      // 1. Intento Normal (Hash directo)
      if (user != null && user.pinHash == pinHash && user.activo) {
        debugPrint('✅ [Auth] Credenciales válidas. Acceso concedido.');
        _currentUser = user;
        return true;
      }

      // 2. Intento de Migración (Usuario antiguo 4 dígitos + 00)
      // Si el usuario ingresó 6 dígitos terminados en '00', probamos el hash de los primeros 4.
      if (user != null &&
          user.activo &&
          pinLimpio.length == 6 &&
          pinLimpio.endsWith('00')) {
        final pinAntiguo = pinLimpio.substring(0, 4);
        final hashAntiguo = sha256.convert(utf8.encode(pinAntiguo)).toString();

        if (user.pinHash == hashAntiguo) {
          debugPrint(
              '♻️ [Auth] Usuario antiguo detectado. Migrando a PIN de 6 dígitos...');
          // Actualizamos el hash en BD al nuevo de 6 dígitos
          user.pinHash = pinHash;
          await _usuarioRepository.actualizar(user);
          debugPrint('✅ [Auth] Migración exitosa. Acceso concedido.');
          _currentUser = user;
          return true;
        }
      }

      debugPrint('⛔ [Auth] Credenciales inválidas o usuario inactivo.');
      throw Exception('Usuario o PIN incorrecto.');
    } catch (e, stackTrace) {
      debugPrint('❌ [Auth] Error CRÍTICO en login: $e');
      debugPrint('📜 [Auth] StackTrace: $stackTrace');
      if (e.toString().contains('IsarError')) {
        _error = 'Error de Datos. Use el PIN 9999 para limpiar y reintente.';
      } else {
        _error = e.toString().replaceFirst("Exception: ", "");
      }
      _currentUser = null;
      return false;
    } finally {
      debugPrint('🏁 [Auth] Finalizando intento de login. isLoading -> false');
      _isLoading = false;
      notifyListeners();
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
