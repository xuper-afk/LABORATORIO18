import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/entities/captured_photo_entity.dart';

class PhotoPreviewCard extends StatelessWidget {
  final CapturedPhotoEntity photo;

  const PhotoPreviewCard({super.key, required this.photo});

  @override
  Widget build(BuildContext context) {
    // Calcular tamaño en MB
    final sizeInMB = photo.fileSizeBytes / (1024 * 1024);
    final sourceText = photo.source == PhotoSource.camera ? '📷 Cámara' : '🖼️ Galería';
    final isOverSize = !photo.isWithinSizeLimit;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Imagen
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
              child: Image.file(
                File(photo.localPath),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.broken_image, size: 48),
                ),
              ),
            ),
          ),
          // Información de la foto
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(10)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 4),
                    Text(
                      sourceText,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                    const Spacer(),
                    if (isOverSize)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '⚠️ Excede 5 MB',
                          style: TextStyle(fontSize: 10, color: Colors.red.shade700),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Tamaño: ${sizeInMB.toStringAsFixed(2)} MB',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}