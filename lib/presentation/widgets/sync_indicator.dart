import 'package:carteras/presentation/providers/sync_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SyncIndicator extends StatelessWidget {
  final Color? color;
  final VoidCallback? onSyncComplete;

  const SyncIndicator({super.key, this.color, this.onSyncComplete});

  @override
  Widget build(BuildContext context) {
    final syncProvider = Provider.of<SyncProvider>(context);

    if (syncProvider.isSyncing) {
      return Padding(
        padding: const EdgeInsets.all(12.0),
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
              strokeWidth: 2, color: color ?? Colors.white),
        ),
      );
    }

    final hasError = syncProvider.error != null;

    return IconButton(
      icon: Icon(
        hasError ? Icons.sync_problem : Icons.cloud_sync,
        color: hasError ? Colors.redAccent : color,
      ),
      tooltip: hasError ? 'Error: ${syncProvider.error}' : 'Sincronizar ahora',
      onPressed: () async {
        if (hasError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${syncProvider.error}')),
          );
        }
        await syncProvider.syncManual();
        onSyncComplete?.call();
      },
    );
  }
}
