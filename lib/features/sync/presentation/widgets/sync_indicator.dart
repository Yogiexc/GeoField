import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geofield/core/network/connectivity_service.dart';
import 'package:geofield/core/theme/app_theme.dart';
import 'package:geofield/features/sync/presentation/sync_manager.dart';

class SyncIndicator extends ConsumerWidget {
  const SyncIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnlineAsync = ref.watch(isOnlineProvider);
    final syncState = ref.watch(syncManagerProvider);

    return isOnlineAsync.when(
      data: (isOnline) {
        if (!isOnline) {
          return _buildBadge(
            context,
            icon: Icons.wifi_off,
            text: 'Offline',
            color: Colors.orange,
            textColor: Colors.white,
          );
        }

        return syncState.when(
          data: (pendingCount) {
            if (pendingCount > 0) {
              return _buildBadge(
                context,
                icon: Icons.sync,
                text: '$pendingCount Tertunda',
                color: Colors.blue,
                textColor: Colors.white,
              );
            }
            return _buildBadge(
              context,
              icon: Icons.cloud_done,
              text: 'Tersinkronisasi',
              color: AppTheme.successColor,
              textColor: Colors.white,
            );
          },
          loading: () => _buildBadge(
            context,
            icon: Icons.sync,
            text: 'Menyinkronkan...',
            color: AppTheme.primaryColor,
            textColor: Colors.white,
            isSpinning: true,
          ),
          error: (e, st) => const SizedBox.shrink(),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (e, st) => const SizedBox.shrink(),
    );
  }

  Widget _buildBadge(
    BuildContext context, {
    required IconData icon,
    required String text,
    required Color color,
    required Color textColor,
    bool isSpinning = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isSpinning)
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: textColor,
              ),
            )
          else
            Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
