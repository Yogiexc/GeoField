import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geofield/core/theme/app_theme.dart';
import 'package:geofield/features/evidence/presentation/evidence_controller.dart';
import 'package:geofield/features/map/data/location_service.dart';

class EvidenceCameraScreen extends ConsumerStatefulWidget {
  final String objectId;

  const EvidenceCameraScreen({super.key, required this.objectId});

  @override
  ConsumerState<EvidenceCameraScreen> createState() => _EvidenceCameraScreenState();
}

class _EvidenceCameraScreenState extends ConsumerState<EvidenceCameraScreen> {
  final _descriptionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  XFile? _imageFile;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    // We use pickImage with ImageSource.camera
    // On Windows desktop, this falls back to a file picker dialog automatically
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      setState(() {
        _imageFile = photo;
      });
    }
  }

  void _submit() async {
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap ambil foto terlebih dahulu.'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    if (_descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap masukkan deskripsi.'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    // Try getting location
    double lat = 0.0;
    double lng = 0.0;
    try {
      final loc = await ref.read(locationServiceProvider).getCurrentLocation();
      if (loc != null) {
        lat = loc.latitude;
        lng = loc.longitude;
      }
    } catch (e) {
      // Ignore location error for simulation
    }

    ref.read(evidenceControllerProvider.notifier).submitEvidence(
          objectId: widget.objectId,
          imagePath: _imageFile!.path,
          latitude: lat,
          longitude: lng,
          description: _descriptionController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    // Listen to submission state
    ref.listen<AsyncValue<void>>(evidenceControllerProvider, (previous, next) {
      if (!next.isLoading && !next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bukti berhasil dikirim!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        context.pop(); // Go back
      } else if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error.toString()),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    });

    final isSubmitting = ref.watch(evidenceControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Bukti'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Preview Area
            GestureDetector(
              onTap: isSubmitting ? null : _takePhoto,
              child: Container(
                height: 250,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: _imageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(_imageFile!.path),
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt, size: 64, color: AppTheme.textSecondaryColor),
                          SizedBox(height: 16),
                          Text(
                            'Ketuk untuk mengambil foto',
                            style: TextStyle(color: AppTheme.textSecondaryColor),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),
            if (_imageFile != null && !isSubmitting)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _takePhoto,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Ulangi'),
                ),
              ),
            const SizedBox(height: 24),
            
            // Description Field
            Text(
              'Deskripsi',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              maxLines: 4,
              enabled: !isSubmitting,
              decoration: const InputDecoration(
                hintText: 'Deskripsikan kondisi, masalah yang ditemukan, dll.',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 32),
            
            // Submit Button
            ElevatedButton(
              onPressed: isSubmitting ? null : _submit,
              child: isSubmitting
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('Kirim Bukti'),
            ),
          ],
        ),
      ),
    );
  }
}
