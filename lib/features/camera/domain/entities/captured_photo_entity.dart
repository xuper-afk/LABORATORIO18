import 'package:equatable/equatable.dart';

enum PhotoSource { camera, gallery }

class CapturedPhotoEntity extends Equatable {
  final String localPath;        // Ruta local de la foto en el dispositivo
  final int fileSizeBytes;       // Tamaño del archivo en bytes
  final DateTime capturedAt;     // Fecha y hora de captura
  final PhotoSource source;      // Origen: cámara o galería
  final String? productId;       // ID del producto asociado (opcional)

  const CapturedPhotoEntity({
    required this.localPath,
    required this.fileSizeBytes,
    required this.capturedAt,
    required this.source,
    this.productId,
  });

  // REGLA DE NEGOCIO 1: La foto no debe superar los 5 MB
  bool get isWithinSizeLimit => fileSizeBytes <= 5 * 1024 * 1024;

  // REGLA DE NEGOCIO 2: La foto debe ser reciente (menos de 10 minutos)
  bool get isFreshCapture {
    return DateTime.now().difference(capturedAt).inMinutes < 10;
  }

  @override
  List<Object?> get props => [
        localPath,
        fileSizeBytes,
        capturedAt,
        source,
        productId,
      ];

  CapturedPhotoEntity copyWith({
    String? localPath,
    int? fileSizeBytes,
    DateTime? capturedAt,
    PhotoSource? source,
    String? productId,
  }) {
    return CapturedPhotoEntity(
      localPath: localPath ?? this.localPath,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      capturedAt: capturedAt ?? this.capturedAt,
      source: source ?? this.source,
      productId: productId ?? this.productId,
    );
  }
}