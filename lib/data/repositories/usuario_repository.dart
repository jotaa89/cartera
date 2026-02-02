import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:carteras/core/services/isar_service.dart';
import 'package:carteras/core/services/version_service.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/data/models/fast_hash.dart';
import 'package:carteras/exceptions/app_exceptions.dart';
import 'package:isar/isar.dart';

class UsuarioRepository {
  final IsarService _isarService = IsarService.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Usuario>> listarActivos() async {
    // 1. Intentar Firestore (Prioridad)
    try {
      final snapshot = await _firestore
          .collection('usuarios')
          .where('activo', isEqualTo: true)
          .get();

      if (snapshot.docs.isNotEmpty) {
        // Ordenamos en memoria porque Firestore requiere índices para ordenar
        final usuarios = snapshot.docs.map((d) => _fromFirestore(d)).toList();
        usuarios.sort((a, b) => a.nombre.compareTo(b.nombre));
        return usuarios;
      }
    } catch (e) {
      print('⚠️ Error leyendo Firestore (listarActivos): $e');
    }

    // 2. Fallback a Isar (Local)
    try {
      final isar = await _isarService.isar;
      return await isar.usuarios
          .filter()
          .activoEqualTo(true)
          .sortByNombre()
          .findAll();
    } catch (e) {
      print('⚠️ Error leyendo Isar: $e');
      return [];
    }
  }

  Future<Usuario?> getUsuario(String id) async {
    try {
      final doc = await _firestore.collection('usuarios').doc(id).get();
      if (doc.exists) return _fromFirestore(doc);
    } catch (e) {
      print('⚠️ Error leyendo Firestore (getUsuario): $e');
    }

    try {
      final isar = await _isarService.isar;
      return await isar.usuarios.get(fastHash(id));
    } catch (e) {
      return null;
    }
  }

  Future<Usuario?> buscarPorPin(String pinHash) async {
    // 1. Intentar Firestore (Prioridad)
    try {
      final snapshot = await _firestore
          .collection('usuarios')
          .where('pinHash', isEqualTo: pinHash)
          .where('activo', isEqualTo: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return _fromFirestore(snapshot.docs.first);
      }
    } catch (e) {
      print('⚠️ Error leyendo Firestore (buscarPorPin): $e');
    }

    // 2. Fallback a Isar
    try {
      final isar = await _isarService.isar;
      return await isar.usuarios
          .filter()
          .pinHashEqualTo(pinHash)
          .activoEqualTo(true)
          .findFirst();
    } catch (e) {
      print('⚠️ Error crítico Isar: $e');
      return null;
    }
  }

  Future<Usuario?> buscarPorNombre(String nombre) async {
    // 1. Intentar Firestore (CRÍTICO PARA LOGIN)
    try {
      final snapshot = await _firestore
          .collection('usuarios')
          .where('nombre', isEqualTo: nombre)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return _fromFirestore(snapshot.docs.first);
      }
    } catch (e) {
      print('⚠️ Error leyendo Firestore (buscarPorNombre): $e');
    }

    // 2. Fallback a Isar
    try {
      final isar = await _isarService.isar;
      return await isar.usuarios.filter().nombreEqualTo(nombre).findFirst();
    } catch (e) {
      print('⚠️ Error crítico Isar: $e');
      return null;
    }
  }

  Future<Usuario> crear(Usuario usuario) async {
    await _validarLimites(usuario.rol);

    // Generar ID compatible con Firestore si no existe
    if (usuario.id.isEmpty) {
      usuario.id = _firestore.collection('usuarios').doc().id;
    }

    // 1. Guardar Local (Optimistic UI)
    try {
      final isar = await _isarService.isar;
      await isar.writeTxn(() async {
        await isar.usuarios.put(usuario);
      });
    } catch (e) {
      print('⚠️ Error guardando en Isar (posible incompatibilidad): $e');
    }

    // 2. Sincronizar con Firestore (Fire & Forget)
    try {
      await _firestore
          .collection('usuarios')
          .doc(usuario.id)
          .set(_toFirestore(usuario));
    } catch (e) {
      // TODO: Manejar cola de sincronización para reintento offline
      print('Error al guardar en Firestore (Offline): $e');
    }

    return usuario;
  }

  Future<void> actualizar(Usuario usuario) async {
    try {
      final isar = await _isarService.isar;
      await isar.writeTxn(() async {
        await isar.usuarios.put(usuario);
      });
    } catch (e) {
      print('⚠️ Error actualizando Isar: $e');
    }

    try {
      await _firestore
          .collection('usuarios')
          .doc(usuario.id)
          .update(_toFirestore(usuario));
    } catch (e) {
      print('Error al actualizar en Firestore (Offline): $e');
    }
  }

  Future<void> eliminar(String id) async {
    try {
      final isar = await _isarService.isar;
      await isar.writeTxn(() async {
        await isar.usuarios.delete(fastHash(id));
      });
    } catch (e) {
      print('⚠️ Error eliminando de Isar: $e');
    }

    try {
      await _firestore.collection('usuarios').doc(id).delete();
    } catch (e) {
      print('Error al eliminar en Firestore (Offline): $e');
    }
  }

  Future<int> contarPorRol(RolUsuario rol) async {
    // Intentar contar en Isar primero por velocidad
    try {
      final isar = await _isarService.isar;
      return await isar.usuarios
          .filter()
          .rolEqualTo(rol)
          .activoEqualTo(true)
          .count();
    } catch (e) {
      // Fallback a Firestore para validar límites correctamente
      try {
        final snapshot = await _firestore
            .collection('usuarios')
            .where('rol', isEqualTo: rol.name)
            .where('activo', isEqualTo: true)
            .count()
            .get();
        return snapshot.count ?? 0;
      } catch (e2) {
        return 0;
      }
    }
  }

  Future<void> _validarLimites(RolUsuario nuevoRol) async {
    final limites = VersionService.getLimites();

    if (nuevoRol == RolUsuario.admin) {
      final count = await contarPorRol(RolUsuario.admin);
      if (count >= limites.maxAdmins) {
        throw LimiteUsuariosException(
            'Se ha alcanzado el límite de ${limites.maxAdmins} administradores para la versión actual.',
            VersionService.currentVersion);
      }
    } else {
      final count = await contarPorRol(RolUsuario.cobrador);
      if (count >= limites.maxCobradores) {
        throw LimiteUsuariosException(
            'Se ha alcanzado el límite de ${limites.maxCobradores} cobradores para la versión actual.',
            VersionService.currentVersion);
      }
    }
  }

  // --- MÉTODOS DE SINCRONIZACIÓN ---

  Future<void> syncUsuarios() async {
    try {
      final snapshot = await _firestore.collection('usuarios').get();
      final isar = await _isarService.isar;

      await isar.writeTxn(() async {
        for (var doc in snapshot.docs) {
          final u = _fromFirestore(doc);
          await isar.usuarios.put(u);
        }
      });
    } catch (e) {
      print('Error en syncUsuarios: $e');
    }
  }

  /// Sube todos los usuarios locales a Firestore (Forzar Subida)
  /// Útil cuando se crearon usuarios Offline y se quiere respaldar en la nube.
  Future<int> subirUsuariosLocales() async {
    int subidos = 0;
    try {
      final isar = await _isarService.isar;
      final usuarios = await isar.usuarios.where().findAll();

      for (var u in usuarios) {
        // Usamos SetOptions(merge: true) para no borrar campos que quizás solo existan en nube
        await _firestore
            .collection('usuarios')
            .doc(u.id)
            .set(_toFirestore(u), SetOptions(merge: true));
        subidos++;
      }
    } catch (e) {
      print('Error subiendo usuarios locales: $e');
    }
    return subidos;
  }

  // Helper para convertir de Firestore a Modelo
  Usuario _fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};

    DateTime fecha = DateTime.now();
    final rawFecha = data['fechaCreacion'];
    if (rawFecha is Timestamp) {
      fecha = rawFecha.toDate();
    } else if (rawFecha is String) {
      fecha = DateTime.tryParse(rawFecha) ?? DateTime.now();
    }

    return Usuario()
      ..id = doc.id
      ..authUid = data['authUid'] as String?
      ..nombre = (data['nombre'] as String?) ?? 'Sin Nombre'
      ..pinHash = (data['pinHash'] as String?) ?? ''
      ..activo = (data['activo'] as bool?) ?? true
      ..rol = RolUsuario.values.firstWhere(
          (e) => e.name == (data['rol'] as String?),
          orElse: () => RolUsuario.cobrador)
      ..fechaCreacion = fecha;
  }

  Map<String, dynamic> _toFirestore(Usuario u) => {
        'nombre': u.nombre,
        'authUid': u.authUid,
        'pinHash': u.pinHash,
        'rol': u.rol.name,
        'activo': u.activo,
        'fechaCreacion': u.fechaCreacion != null
            ? Timestamp.fromDate(u.fechaCreacion!)
            : Timestamp.now(),
      };
}
