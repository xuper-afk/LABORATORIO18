import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../data/datasources/biometric_datasource.dart';

class AuthenticateBiometricParams {
  final String reason;
  
  const AuthenticateBiometricParams({required this.reason});
}

class AuthenticateBiometricUseCase {
  final BiometricDataSource dataSource;
  
  AuthenticateBiometricUseCase(this.dataSource);
  
  Future<Either<Failure, bool>> call(AuthenticateBiometricParams params) async {
    // Verificar disponibilidad antes de intentar autenticar
    final isAvailable = await dataSource.isBiometricAvailable();
    
    if (!isAvailable) {
      return const Left(
        BiometricFailure(message: 'Biometría no disponible en este dispositivo'),
      );
    }
    
    try {
      final result = await dataSource.authenticate(reason: params.reason);
      return Right(result);
    } catch (e) {
      return Left(BiometricFailure(message: e.toString()));
    }
  }
}