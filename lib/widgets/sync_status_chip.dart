// PURPOSE:  The Synced / Syncing / Offline badge.
// USES:     Provider.
// STRATEGY: Watch the database service and change colour with its state.
// DOES:     Shows sync state; tap for details and retry.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';

/// Compact cloud-sync indicator shown in the AppBar of every main tab.
/// Tapping it explains the current state and offers a manual retry.
class SyncStatusChip extends StatelessWidget {
  const SyncStatusChip({super.key});

  void _showDetails(BuildContext context, DatabaseService dbService) {
    final String message;
    if (!dbService.isCloudAvailable) {
      message = 'Offline mode: data is saved on this device only.';
    } else if (!dbService.isOnline) {
      message = 'No internet. Changes are saved on this device and will sync automatically.';
    } else if (dbService.pendingQueueCount > 0) {
      message = '${dbService.pendingQueueCount} change(s) waiting to sync.'
          '${dbService.lastError != null ? ' ${dbService.lastError}' : ''}';
    } else {
      message = 'All meals are synced with the cloud.';
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: dbService.isCloudAvailable
              ? SnackBarAction(label: 'Sync now', onPressed: () => dbService.syncData())
              : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context);
    final (IconData icon, Color color, String label) = switch (dbService.syncStatus) {
      SyncStatus.synced => (Icons.cloud_done_rounded, AppColors.success, 'Synced'),
      SyncStatus.syncing => (Icons.cloud_sync_rounded, AppColors.primary, 'Syncing'),
      SyncStatus.offline => (Icons.cloud_off_rounded, Colors.orange, 'Offline'),
    };

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Tooltip(
        message: 'Sync status',
        child: Material(
          color: color.withValues(alpha: 0.12),
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => _showDetails(context, dbService),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16, color: color),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
