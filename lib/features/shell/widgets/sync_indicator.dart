import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/catalog_snapshot.dart';
import '../catalog_controller.dart';

/// Індикатор стану синхронізації з Cloud Firestore у бічній панелі
/// (FR-23): усе збережено, зміни ще надсилаються або немає зв'язку.
class SyncIndicator extends StatelessWidget {
  const SyncIndicator({super.key, this.compact = false});

  /// У вузькій розкладці показується лише іконка з підказкою.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final status = context.select<CatalogController, SyncStatus>(
      (catalog) => catalog.snapshot.syncStatus,
    );
    final (iconData, label, hint) = switch (status) {
      SyncStatus.synced => (
        Icons.cloud_done_outlined,
        AppStrings.synced,
        AppStrings.syncedHint,
      ),
      SyncStatus.pending => (
        Icons.cloud_upload_outlined,
        AppStrings.syncPending,
        AppStrings.syncPendingHint,
      ),
      SyncStatus.offline => (
        Icons.cloud_off_outlined,
        AppStrings.offline,
        AppStrings.offlineHint,
      ),
    };
    final theme = Theme.of(context);
    final color = status == SyncStatus.offline
        ? theme.colorScheme.error
        : theme.colorScheme.onSurfaceVariant;
    final icon = Icon(iconData, size: 18, color: color);

    return Tooltip(
      message: compact ? '$label. $hint' : hint,
      child: compact
          ? icon
          : Row(
              children: [
                icon,
                const SizedBox(width: AppSpacing.small),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(color: color),
                ),
              ],
            ),
    );
  }
}
