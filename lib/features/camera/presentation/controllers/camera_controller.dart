import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/captured_photo_entity.dart';
import '../../domain/usecases/take_photo_usecase.dart';
import '../../domain/usecases/pick_from_gallery_usecase.dart';

// Estados posibles de la cámara
enum CameraStatus { idle, capturing, success, error, cancelled }

// Estado del controller
class CameraState {
  final CameraStatus status;
  final CapturedPhotoEntity? photo;
  final String? errorMessage;

  const CameraState({
    this.status = CameraStatus.idle,
    this.photo,
    this.errorMessage,
  });

  CameraState copyWith({
    CameraStatus? status,
    CapturedPhotoEntity? photo,
    String? errorMessage,
  }) {
    return CameraState(
      status: status ?? this.status,
      photo: photo ?? this.photo,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// Notifier que gestiona la cámara
class CameraNotifier extends StateNotifier<CameraState> {
  final TakePhotoUseCase _takePhoto;
  final PickFromGalleryUseCase _pickFromGallery;

  CameraNotifier(this._takePhoto, this._pickFromGallery)
      : super(const CameraState());

  // Tomar foto con la cámara
  Future<void> takePhoto() async {
    state = state.copyWith(status: CameraStatus.capturing);
    final result = await _takePhoto(NoParams());

    result.fold(
      (failure) {
        if (failure.message.contains('cancelled')) {
          state = state.copyWith(status: CameraStatus.cancelled);
        } else {
          state = state.copyWith(
            status: CameraStatus.error,
            errorMessage: failure.message,
          );
        }
      },
      (photo) {
        // REGLA DE NEGOCIO: verificar tamaño máximo (5 MB)
        if (!photo.isWithinSizeLimit) {
          state = state.copyWith(
            status: CameraStatus.error,
            errorMessage: 'La foto supera 5 MB. Intenta con menor resolución.',
          );
          return;
        }
        state = state.copyWith(status: CameraStatus.success, photo: photo);
      },
    );
  }

  // Seleccionar foto de la galería
  Future<void> pickFromGallery() async {
    state = state.copyWith(status: CameraStatus.capturing);
    final result = await _pickFromGallery(NoParams());

    result.fold(
      (failure) {
        if (failure.message.contains('cancelled')) {
          state = state.copyWith(status: CameraStatus.cancelled);
        } else {
          state = state.copyWith(
            status: CameraStatus.error,
            errorMessage: failure.message,
          );
        }
      },
      (photo) {
        if (!photo.isWithinSizeLimit) {
          state = state.copyWith(
            status: CameraStatus.error,
            errorMessage: 'La foto supera 5 MB. Intenta con menor resolución.',
          );
          return;
        }
        state = state.copyWith(status: CameraStatus.success, photo: photo);
      },
    );
  }

  // Reiniciar el estado (limpiar foto y errores)
  void reset() {
    state = const CameraState();
  }
}

// Provider del estado de la cámara
final cameraProvider = StateNotifierProvider<CameraNotifier, CameraState>(
  (ref) => CameraNotifier(
    sl<TakePhotoUseCase>(),
    sl<PickFromGalleryUseCase>(),
  ),
);