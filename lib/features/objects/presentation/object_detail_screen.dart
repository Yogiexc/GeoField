import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geofield/core/theme/app_theme.dart';
import 'package:geofield/features/objects/presentation/object_list_controller.dart';
import 'package:intl/intl.dart';

class ObjectDetailScreen extends ConsumerWidget {
  final String objectId;

  const ObjectDetailScreen({super.key, required this.objectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final objectsAsync = ref.watch(objectListControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Objek'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: objectsAsync.when(
        data: (objects) {
          final obj = objects.firstWhere((e) => e.id == objectId, orElse: () => throw Exception('Object not found'));
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context, obj.name, obj.id, obj.status),
                const SizedBox(height: 24),
                _buildSectionTitle(context, 'Informasi Umum'),
                _buildInfoRow('Jenis', obj.type),
                _buildInfoRow('Wilayah', obj.region),
                _buildInfoRow('Terakhir Diperbarui', DateFormat('dd MMMM yyyy').format(obj.updatedAt)),
                const SizedBox(height: 24),
                _buildSectionTitle(context, 'Lokasi'),
                _buildInfoRow('Koordinat', '${obj.latitude}, ${obj.longitude}'),
                const SizedBox(height: 24),
                _buildSectionTitle(context, 'Deskripsi'),
                Text(
                  obj.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 48),
                ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Open Location in Map
                    context.pop();
                  },
                  icon: const Icon(Icons.map),
                  label: const Text('Buka Lokasi'),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () {
                    context.push('/object/${obj.id}/evidence');
                  },
                  icon: const Icon(Icons.edit_document),
                  label: const Text('Perbarui Data'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                    minimumSize: const Size.fromHeight(50),
                    side: const BorderSide(color: AppTheme.primaryColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String name, String id, String status) {
    Color statusColor = status == 'Verified'
        ? AppTheme.successColor
        : (status == 'Invalid' ? AppTheme.errorColor : Colors.orange);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'ID: $id',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 10, color: statusColor),
                  const SizedBox(width: 6),
                  Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textPrimaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
