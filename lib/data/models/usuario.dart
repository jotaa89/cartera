// c:/Users/jemr1/Documents/carteras/lib/data/models/usuario.dart
import 'package:isar/isar.dart';
import 'package:carteras/data/models/fast_hash.dart';

part 'usuario.g.dart';

enum RolUsuario { admin, cobrador }

@collection
class Usuario {
  Id get isarId => fastHash(id);

  @Index(unique: true, replace: true)
  late String id;

  String? authUid;

  @Index()
  late String nombre;

  @Index()
  late String pinHash;

  @Enumerated(EnumType.name)
  late RolUsuario rol;

  late bool activo;

  late DateTime fechaCreacion;
}
