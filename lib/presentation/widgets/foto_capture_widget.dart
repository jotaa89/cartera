import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class FotoCaptureWidget extends StatefulWidget {
  final String etiqueta;
  final Function(File) onFotoCambiada;
  final File? fotoActual;
  final IconData? icono;
  final Color? colorBorde;

  const FotoCaptureWidget({
    Key? key,
    required this.etiqueta,
    required this.onFotoCambiada,
    this.fotoActual,
    this.icono,
    this.colorBorde,
  }) : super(key: key);

  @override
  State<FotoCaptureWidget> createState() => _FotoCaptureWidgetState();
}

class _FotoCaptureWidgetState extends State<FotoCaptureWidget> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _tomarFoto() async {
    // Solicitar permiso de cámara
    final status = await Permission.camera.request();

    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Se necesita permiso de cámara para capturar fotos')),
        );
      }
      return;
    }

    // Capturar foto
    final XFile? foto = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (foto != null) {
      widget.onFotoCambiada(File(foto.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool tieneFoto = widget.fotoActual != null;
    final Color bordeColor = widget.colorBorde ?? Colors.blue;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: tieneFoto ? Colors.green : bordeColor,
          width: tieneFoto ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: _tomarFoto,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    widget.icono ?? Icons.camera_alt,
                    color: tieneFoto ? Colors.green : bordeColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.etiqueta,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: tieneFoto ? Colors.green : Colors.black87,
                      ),
                    ),
                  ),
                  if (tieneFoto)
                    const Icon(Icons.check_circle,
                        color: Colors.green, size: 20),
                ],
              ),
              const SizedBox(height: 8),
              tieneFoto
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        children: [
                          Image.file(
                            widget.fotoActual!,
                            height: 120,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.camera_alt,
                          size: 40, color: Colors.grey[600]),
                    ),
              const SizedBox(height: 8),
              Text(
                tieneFoto
                    ? 'Toca para cambiar la foto'
                    : 'Toca para capturar foto',
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
