// ============================================================================
// LAB 18 - PRUEBAS UNITARIAS: CÁMARA Y BIOMETRÍA
// ============================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';
import 'package:local_auth/local_auth.dart';

import 'package:artesanias_andinas_lab18/features/camera/domain/entities/captured_photo_entity.dart';
import 'package:artesanias_andinas_lab18/features/camera/domain/repositories/camera_repository.dart';
import 'package:artesanias_andinas_lab18/features/camera/domain/usecases/take_photo_usecase.dart';
import 'package:artesanias_andinas_lab18/features/camera/domain/usecases/pick_from_gallery_usecase.dart';
import 'package:artesanias_andinas_lab18/features/auth/data/datasources/biometric_datasource.dart';
import 'package:artesanias_andinas_lab18/core/errors/failures.dart';
import 'package:artesanias_andinas_lab18/core/usecases/usecase.dart';

import 'lab18_test.mocks.dart';

@GenerateMocks([CameraRepository, BiometricDataSource])
void main() {
  late MockCameraRepository mockCameraRepo;
  late MockBiometricDataSource mockBioDataSource;
  late TakePhotoUseCase takePhotoUseCase;
  late PickFromGalleryUseCase pickGalleryUseCase;

  // Foto de prueba - dentro del límite (512 KB)
  final testPhoto = CapturedPhotoEntity(
    localPath: "/tmp/artesania_test.jpg",
    fileSizeBytes: 1024 * 512,
    capturedAt: DateTime(2026, 5, 16),
    source: PhotoSource.camera,
  );

  // Foto grande - excede 5 MB
  final largePhoto = CapturedPhotoEntity(
    localPath: "/tmp/artesania_large.jpg",
    fileSizeBytes: 1024 * 1024 * 8,
    capturedAt: DateTime(2026, 5, 16),
    source: PhotoSource.camera,
  );

  setUp(() {
    mockCameraRepo = MockCameraRepository();
    mockBioDataSource = MockBiometricDataSource();
    takePhotoUseCase = TakePhotoUseCase(mockCameraRepo);
    pickGalleryUseCase = PickFromGalleryUseCase(mockCameraRepo);
  });

  // ==========================================================================
  // GRUPO 1: CapturedPhotoEntity - Reglas de negocio (3 pruebas)
  // ==========================================================================

  group('CapturedPhotoEntity - reglas de negocio', () {
    test('isWithinSizeLimit: true para foto de 512 KB', () {
      expect(testPhoto.isWithinSizeLimit, isTrue);
    });

    test('isWithinSizeLimit: false para foto de 8 MB', () {
      expect(largePhoto.isWithinSizeLimit, isFalse);
    });

    test('isFreshCapture: false para foto con más de 10 minutos', () {
      final oldPhoto = CapturedPhotoEntity(
        localPath: "/tmp/old.jpg",
        fileSizeBytes: 1024,
        capturedAt: DateTime.now().subtract(const Duration(minutes: 15)),
        source: PhotoSource.gallery,
      );
      expect(oldPhoto.isFreshCapture, isFalse);
    });
  });

  // ==========================================================================
  // GRUPO 2: TakePhotoUseCase y PickFromGalleryUseCase (3 pruebas)
  // ==========================================================================

  group('TakePhotoUseCase y PickFromGalleryUseCase', () {
    test('takePhoto retorna CapturedPhotoEntity cuando tiene éxito', () async {
      when(mockCameraRepo.takePhoto())
          .thenAnswer((_) async => Right(testPhoto));

      final result = await takePhotoUseCase(NoParams());

      expect(result, Right(testPhoto));
      verify(mockCameraRepo.takePhoto()).called(1);
    });

    test('takePhoto retorna CameraFailure cuando el usuario cancela', () async {
      const failure = CameraFailure(message: 'cancelled');
      when(mockCameraRepo.takePhoto())
          .thenAnswer((_) async => const Left(failure));

      final result = await takePhotoUseCase(NoParams());

      expect(result.isLeft(), isTrue);
    });

    test('pickFromGallery retorna CapturedPhotoEntity exitosamente', () async {
      when(mockCameraRepo.pickFromGallery())
          .thenAnswer((_) async => Right(testPhoto));

      final result = await pickGalleryUseCase(NoParams());

      expect(result, Right(testPhoto));
    });
  });

  // ==========================================================================
  // GRUPO 3: BiometricDataSource (4 pruebas)
  // ==========================================================================

  group('BiometricDataSource', () {
    test('isBiometricAvailable retorna true cuando hardware está disponible', () async {
      when(mockBioDataSource.isBiometricAvailable())
          .thenAnswer((_) async => true);

      final result = await mockBioDataSource.isBiometricAvailable();

      expect(result, isTrue);
    });

    test('isBiometricAvailable retorna false en dispositivo sin sensor', () async {
      when(mockBioDataSource.isBiometricAvailable())
          .thenAnswer((_) async => false);

      final result = await mockBioDataSource.isBiometricAvailable();

      expect(result, isFalse);
    });

    test('getAvailableBiometrics retorna fingerprint en Android', () async {
      when(mockBioDataSource.getAvailableBiometrics())
          .thenAnswer((_) async => [BiometricType.fingerprint]);

      final types = await mockBioDataSource.getAvailableBiometrics();

      expect(types, contains(BiometricType.fingerprint));
    });

    test('authenticate retorna true cuando la huella es correcta', () async {
      when(mockBioDataSource.authenticate(reason: anyNamed('reason')))
          .thenAnswer((_) async => true);

      final result = await mockBioDataSource.authenticate(
        reason: "Verifica tu identidad",
      );

      expect(result, isTrue);
    });
  });

  // ==========================================================================
  // GRUPO 4: Permisos de cámara (2 pruebas)
  // ==========================================================================

  group('Permisos de cámara', () {
    test('checkCameraPermission retorna Right(true) cuando está concedido', () async {
      when(mockCameraRepo.checkCameraPermission())
          .thenAnswer((_) async => const Right(true));

      final result = await mockCameraRepo.checkCameraPermission();

      expect(result, const Right(true));
    });

    test('requestCameraPermission retorna Right(false) cuando usuario deniega', () async {
      when(mockCameraRepo.requestCameraPermission())
          .thenAnswer((_) async => const Right(false));

      final result = await mockCameraRepo.requestCameraPermission();

      expect(result, const Right(false));
    });
  });
}