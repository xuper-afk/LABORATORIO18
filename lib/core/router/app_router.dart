import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/firebase_providers.dart';
import '../../features/products/presentation/pages/product_list_page.dart';
import '../../features/products/presentation/pages/product_detail_page.dart';
import '../../features/favorites/presentation/pages/favorites_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/location/presentation/pages/location_page.dart';
import '../../features/camera/presentation/pages/camera_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = _AuthChangeNotifier(ref);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: notifier,
    redirect: (context, state) {
      final isAuth = ref.read(isAuthenticatedProvider);
      final isLoading = ref.read(authStateProvider).isLoading;
      final location = state.matchedLocation;
      final isLogin = location == '/login';
      final isPublic = location.startsWith('/products');

      if (isLoading) return null;
      if (!isAuth && !isLogin && !isPublic) return '/login';
      if (isAuth && isLogin) return '/products';
      return null;
    },
    routes: [
      GoRoute(path: '/login', name: 'login', builder: (_, __) => const LoginPage()),
      GoRoute(
        path: '/products',
        name: 'products',
        builder: (_, __) => const ProductListPage(),
        routes: [
          GoRoute(
            path: ':id',
            name: 'product-detail',
            builder: (_, state) {
              final id = int.parse(state.pathParameters['id'] ?? '0');
              return ProductDetailPage(productId: id);
            },
          ),
        ],
      ),
      GoRoute(path: '/favorites', name: 'favorites', builder: (_, __) => const FavoritesPage()),
      GoRoute(path: '/orders', name: 'orders', builder: (_, __) => const OrdersPage()),
      GoRoute(path: '/location', name: 'location', builder: (_, __) => const LocationPage()),
      GoRoute(path: '/camera', name: 'camera', builder: (_, __) => const CameraPage()),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Página no encontrada')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Ruta no encontrada: ${state.uri}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/products'),
              child: const Text('Ir al inicio'),
            ),
          ],
        ),
      ),
    ),
  );
});

class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier(Ref ref) {
    ref.listen(authStateProvider, (_, __) => notifyListeners());
  }
}