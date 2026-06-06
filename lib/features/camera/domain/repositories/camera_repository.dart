import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/captured_photo_entity.dart';

abstract class CameraRepository {
  // Abrir la cámara y capturar una foto
  Future<Either<Failure, CapturedPhotoEntity>> takePhoto();
  
  // Seleccionar una foto existente de la galería
  Future<Either<Failure, CapturedPhotoEntity>> pickFromGallery();
  
  // Verificar si el permiso de cámara está concedido
  Future<Either<Failure, bool>> checkCameraPermission();
  
  // Solicitar el permiso de cámara al usuario
  Future<Either<Failure, bool>> requestCameraPermission();
}