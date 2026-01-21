// c:/Users/jemr1/Documents/carteras/lib/presentation/screens/backup_screen.dart
import 'dart:io';
import 'package:carteras/core/services/isar_service.dart';
// ignore: depend_on_referenced_packages
import 'package:file_picker/file_picker.dart' as fp;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _isLoading = false;
  List<FileSystemEntity> _backups = [];

  @override
  void initState() {
    super.initState();
    _loadBackups();
  }

  Future<void> _loadBackups() async {
    final dir = await getApplicationDocumentsDirectory();
    final backupDir = Directory('${dir.path}/backups');
    if (backupDir.existsSync()) {
      setState(() {
        _backups = backupDir.listSync();
        _backups.sort((a, b) => File(b.path)
            .lastModifiedSync()
            .compareTo(File(a.path).lastModifiedSync()));
      });
    } else {
      backupDir.createSync();
    }
  }

  Future<void> _crearBackup() async {
    setState(() => _isLoading = true);
    try {
      final dir = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${dir.path}/backups');
      if (!backupDir.existsSync()) {
        backupDir.createSync();
      }
      final now = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final backupFile = File('${backupDir.path}/backup_$now.isar');

      final isar = await IsarService.instance.isar;
      await isar.copyToFile(backupFile.path);

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup creado en ${backupFile.path}')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al crear el backup: $e')));
    } finally {
      setState(() => _isLoading = false);
      await _loadBackups();
    }
  }

  Future<void> _restaurarBackup(String path) async {
    try {
      await IsarService.instance.restaurarBackup(path);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Respaldo restaurado. La app se reiniciará para aplicar los cambios.')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al restaurar el backup: $e')));
    }
  }

  Future<void> _seleccionarArchivoYRestaurar() async {
    fp.FilePickerResult? result = await fp.FilePicker.platform.pickFiles(
      type: fp.FileType.custom,
      allowedExtensions: ['isar'],
    );

    if (result != null) {
      File file = File(result.files.single.path!);
      _restaurarBackup(file.path);
    } else {
      // El usuario canceló la selección del archivo
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Respaldo y Restauración'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ElevatedButton(
            onPressed: _isLoading ? null : _crearBackup,
            child: Text(_isLoading ? 'Creando Respaldo...' : 'Crear Respaldo'),
          ),
          const SizedBox(height: 20),
          const Text('Restaurar desde un archivo:'),
          ElevatedButton(
            onPressed: _seleccionarArchivoYRestaurar,
            child: const Text('Seleccionar Archivo .isar'),
          ),
          const SizedBox(height: 20),
          const Text('Backups Anteriores:'),
          ..._backups.map((backup) => ListTile(
                title: Text(backup.path.split('/').last),
                trailing: IconButton(
                  icon: const Icon(Icons.restore),
                  onPressed: () => _restaurarBackup(backup.path),
                ),
              )),
        ],
      ),
    );
  }
}
