import 'package:carteras/core/services/isar_service.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';

class MigradorUsuariosAuth {
  static Future<String> migrarTodos() async {
    debugPrint('\n🚀 Iniciando migración de usuarios sin authUid...\n');

    final isar = await IsarService.instance.isar;
    final firestore = FirebaseFirestore.instance;

    // Obtener todos los usuarios locales
    final usuarios = await isar.usuarios.where().findAll();

    debugPrint('📊 Total usuarios locales: ${usuarios.length}');

    int migrados = 0;
    int saltados = 0;
    int errores = 0;

    for (var usuario in usuarios) {
      if (usuario.authUid != null) {
        saltados++;
        continue;
      }

      try {
        debugPrint('\n📝 Migrando: ${usuario.nombre}');

        // Generar email único basado en el ID existente
        final email = '${usuario.id}@carteras.local';
        final pin = '000000'; // PIN temporal (min 6 chars para Firebase)

        debugPrint('   Creando en Firebase Auth...');

        // Crear en Firebase Auth
        // ⚠️ ADVERTENCIA: Esto cambiará la sesión actual al nuevo usuario creado
        final userCredential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: pin,
        );

        final authUid = userCredential.user!.uid;
        debugPrint('   ✅ AuthUid generado: $authUid');

        // Cerrar sesión del usuario recién creado
        await FirebaseAuth.instance.signOut();

        // Actualizar en Isar
        await isar.writeTxn(() async {
          usuario.authUid = authUid;
          await isar.usuarios.put(usuario);
        });

        // Actualizar en Firestore
        await firestore.collection('usuarios').doc(usuario.id).update({
          'authUid': authUid,
        });

        debugPrint('   ✅ Actualizado en BD Local y Nube');
        migrados++;
      } catch (e) {
        debugPrint('   ❌ Error migrando ${usuario.nombre}: $e');
        errores++;
      }
    }

    debugPrint('\n═══════════════════════════════════════');
    debugPrint('✅ Migración completada');
    debugPrint(
        '   Migrados: $migrados | Saltados: $saltados | Errores: $errores');
    debugPrint('═══════════════════════════════════════\n');

    return 'Migración: $migrados realizados, $saltados omitidos, $errores errores.';
  }
}
