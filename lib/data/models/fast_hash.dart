// c:\Users\jemr1\Documents\carteras\lib\data\models\fast_hash.dart

/// Generates a 64-bit hash from a string.
///
/// This is a non-cryptographic hash function, designed for speed.
/// It's used to convert the public-facing String IDs of Isar objects
/// into the internal 64-bit integer IDs that Isar requires.
int fastHash(String string) {
  var hash = 0xcbf29ce484222325;
  var i = 0;
  while (i < string.length) {
    final codeUnit = string.codeUnitAt(i++);
    hash ^= codeUnit >> 8;
    hash *= 0x100000001b3;
    hash ^= codeUnit & 0xFF;
    hash *= 0x100000001b3;
  }
  return hash;
}
