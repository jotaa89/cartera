import 'package:flutter/material.dart';

class EmptyStateWidget extends StatelessWidget {
  final String mensaje;
  final IconData icon;
  final String? submensaje;
  final VoidCallback? onAction;
  final String? message;
  final String? actionText;

  const EmptyStateWidget({
    super.key,
    this.mensaje = '',
    this.icon = Icons.inbox,
    this.submensaje,
    this.onAction,
    this.message,
    this.actionText,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              mensaje.isNotEmpty ? mensaje : (message ?? ''),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600,
              ),
            ),
            if (submensaje != null) ...[
              const SizedBox(height: 8),
              Text(
                submensaje!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade500,
                ),
              ),
            ],
            if (onAction != null &&
                actionText != null &&
                actionText!.isNotEmpty) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionText!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
