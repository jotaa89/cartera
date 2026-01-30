import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

enum TipoFoto {
  cedulaTitularFrente,
  cedulaTitularReverso,
  cedulaCodeudorFrente,
  cedulaCodeudorReverso,
  letra,
}

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Sube una foto comprimida a Firebase Storage
  /// Retorna la URL de descarga o null si falla
  Future<String?> subirFoto({
    required String clienteId,
    required TipoFoto tipoFoto,
    required File archivoOriginal,
  }) async {
    try {
      // 1. Comprimir imagen
      final archivoComprimido = await _comprimirImagen(archivoOriginal);
      if (archivoComprimido == null) return null;

      // 2. Definir ruta en Storage
      final String nombreArchivo = _obtenerNombreArchivo(tipoFoto);
      final String rutaStorage = 'clientes/$clienteId/$nombreArchivo';

      // 3. Subir a Firebase Storage
      final Reference ref = _storage.ref().child(rutaStorage);
      final UploadTask uploadTask = ref.putFile(archivoComprimido);

      // 4. Esperar a que termine y obtener URL
      final TaskSnapshot snapshot = await uploadTask;
      final String urlDescarga = await snapshot.ref.getDownloadURL();

      return urlDescarga;
    } catch (e) {
      print('Error al subir foto: $e');
      return null;
    }
  }

  /// Comprime una imagen a 800x800px con calidad 70%
  Future<File?> _comprimirImagen(File archivo) async {
    try {
      final String targetPath =
          '${archivo.parent.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final result = await FlutterImageCompress.compressAndGetFile(
        archivo.absolute.path,
        targetPath,
        quality: 70,
        minWidth: 800,
        minHeight: 800,
      );
      return result != null ? File(result.path) : null;
    } catch (e) {
      print('Error al comprimir imagen: $e');
      return null;
    }
  }

  /// Elimina todas las fotos de un cliente
  Future<void> eliminarFotosCliente(String clienteId) async {
    try {
      final Reference carpetaCliente =
          _storage.ref().child('clientes/$clienteId');
      final ListResult lista = await carpetaCliente.listAll();

      for (final Reference item in lista.items) {
        await item.delete();
      }
    } catch (e) {
      print('Error al eliminar fotos: $e');
    }
  }

  /// Convierte el tipo de foto en nombre de archivo
  String _obtenerNombreArchivo(TipoFoto tipo) {
    switch (tipo) {
      case TipoFoto.cedulaTitularFrente:
        return 'cedula_titular_frente.jpg';
      case TipoFoto.cedulaTitularReverso:
        return 'cedula_titular_reverso.jpg';
      case TipoFoto.cedulaCodeudorFrente:
        return 'cedula_codeudor_frente.jpg';
      case TipoFoto.cedulaCodeudorReverso:
        return 'cedula_codeudor_reverso.jpg';
      case TipoFoto.letra:
        return 'letra.jpg';
    }
  }
}
