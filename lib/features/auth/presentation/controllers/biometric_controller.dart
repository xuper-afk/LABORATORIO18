import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection_container.dart';
import '../../data/datasources/biometric_datasource.dart';
import '../../domain/usecases/authenticate_biometric_usecase.dart';
import 'package:local_auth/local_auth.dart';

// Estados posibles de la biometría
enum BiometricStatus {
  checking,      // verificando disponibilidad
  unavailable,   // no hay biometría en el dispositivo
  available,     // lista para usar
  authenticating,// autenticando
  success,       // éxito
  failed,        // falló
  locked,        // bloqueado (demasiados intentos)
}

// Estado del controller
class BiometricState {
  final BiometricStatus status;
  final List<BiometricType> availableTypes;
  final String? errorMessage;

  const BiometricState({
    this.status = BiometricStatus.checking,
    this.availableTypes = const [],
    this.errorMessage,
  });

  BiometricState copyWith({
    BiometricStatus? status,
    List<BiometricType>? availableTypes,
    String? errorMessage,
  }) {
    return BiometricState(
      status: status ?? this.status,
      availableTypes: availableTypes ?? this.availableTypes,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// Notifier que gestiona la biometría
class BiometricNotifier extends StateNotifier<BiometricState> {
  final BiometricDataSource dataSource;
  final AuthenticateBiometricUseCase authenticateUseCase;

  BiometricNotifier(this.dataSource, this.authenticateUseCase)
      : super(const BiometricState()) {
    checkAvailability(); // Verificar al inicializar
  }

  // Verificar disponibilidad de biometría
  Future<void> checkAvailability() async {
    state = state.copyWith(status: BiometricStatus.checking);
    
    final isAvailable = await dataSource.isBiometricAvailable();
    
    if (!isAvailable) {
      state = state.copyWith(status: BiometricStatus.unavailable);
      return;
    }
    
    final types = await dataSource.getAvailableBiometrics();
    state = state.copyWith(
      status: BiometricStatus.available,
      availableTypes: types,
    );
  }

  // Ejecutar autenticación biométrica
  Future<void> authenticate() async {
    if (state.status != BiometricStatus.available) {
      return;
    }
    
    state = state.copyWith(status: BiometricStatus.authenticating);
    
    const params = AuthenticateBiometricParams(
      reason: 'Verifica tu identidad para acceder a Artesanías Andinas',
    );
    
    final result = await authenticateUseCase(params);
    
    result.fold(
      (failure) {
        if (failure.message.contains('bloqueada')) {
          state = state.copyWith(
            status: BiometricStatus.locked,
            errorMessage: failure.message,
          );
        } else {
          state = state.copyWith(
            status: BiometricStatus.failed,
            errorMessage: failure.message,
          );
        }
      },
      (success) {
        state = state.copyWith(
          status: success ? BiometricStatus.success : BiometricStatus.failed,
        );
      },
    );
  }

  // Reiniciar estado (para reintentar)
  void reset() {
    state = const BiometricState();
    checkAvailability();
  }
}

// Provider del estado de biometría
final biometricProvider = StateNotifierProvider<BiometricNotifier, BiometricState>(
  (ref) => BiometricNotifier(
    sl<BiometricDataSource>(),
    sl<AuthenticateBiometricUseCase>(),
  ),
);