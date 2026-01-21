import 'package:carteras/core/constants/app_version.dart';

class LimiteUsuariosException implements Exception {
  final String message;
  final AppVersion version;
  LimiteUsuariosException(this.message, this.version);

  @override
  String toString() =>
      'LimiteUsuariosException: $message (Version: ${version.name})';
}

class ValidationException implements Exception {
  final String field;
  final String message;
  ValidationException(this.field, this.message);

  @override
  String toString() => 'ValidationException on $field: $message';
}

class DatabaseException implements Exception {
  final String operation;
  final String message;
  DatabaseException(this.operation, this.message);

  @override
  String toString() => 'DatabaseException during $operation: $message';
}

class BackupException implements Exception {
  final String message;
  BackupException(this.message);

  @override
  String toString() => 'BackupException: $message';
}
