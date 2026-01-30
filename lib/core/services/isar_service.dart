import 'dart:io';
import 'package:carteras/data/models/renovacion.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:carteras/data/models/usuario.dart';
import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/data/models/prestamo.dart';
import 'package:carteras/data/models/pago.dart';
import 'package:carteras/data/models/estado_especial.dart';

class IsarService {
  static final IsarService _instance = IsarService._internal();
  static IsarService get instance => _instance;

  Isar? _isar;

  IsarService._internal();

  Future<Isar> get isar async {
    if (_isar != null && _isar!.isOpen) {
      return _isar!;
    }
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [
        UsuarioSchema,
        ClienteSchema,
        PrestamoSchema,
        PagoSchema,
        RenovacionSchema,
        EstadoEspecialSchema,
      ],
      directory: dir.path,
    );
    return _isar!;
  }

  Future<void> close() async {
    if (_isar != null && _isar!.isOpen) {
      await _isar!.close();
    }
  }

  Future<void> restaurarBackup(String path) async {
    await close();
    final dbFile = File(path);
    final dir = await getApplicationDocumentsDirectory();
    await dbFile.copy('${dir.path}/default.isar');
  }

  /// MÉTODO DE EMERGENCIA: Elimina completamente la BD local
  Future<void> limpiarBaseDatos() async {
    try {
      // Cerrar la instancia actual
      if (_isar != null) {
        await _isar!.close();
        _isar = null;
      }

      // Eliminar el archivo de BD
      final dir = await getApplicationDocumentsDirectory();
      final dbPath = '${dir.path}/default.isar';
      final dbFile = File(dbPath);

      if (await dbFile.exists()) {
        await dbFile.delete();
        print('✅ Base de datos eliminada');
      }

      // Eliminar archivos auxiliares
      final lockFile = File('$dbPath.lock');
      if (await lockFile.exists()) {
        await lockFile.delete();
      }
    } catch (e) {
      print('❌ Error al limpiar BD: $e');
      throw Exception('Error al limpiar base de datos: $e');
    }
  }
}
