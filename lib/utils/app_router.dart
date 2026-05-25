
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/admin_register_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/create_seller_screen.dart';
import '../screens/admin/seller_list_screen.dart';
import '../screens/admin/active_products_screen.dart';
import '../screens/seller/seller_dashboard_screen.dart';
import '../screens/seller/seller_profile_setup_screen.dart';
import '../screens/seller/product_list_screen.dart';
import '../screens/seller/product_form_screen.dart';

class AppRouter {
  static GoRouter createRouter(AuthService authService) {
    return GoRouter(
      refreshListenable: authService,
      initialLocation: '/login',
      redirect: (context, state) {
        final isLoggedIn = authService.isLoggedIn;
        final user = authService.currentUser;
        final location = state.matchedLocation;

        final isPublicRoute =
            location == '/login' || location == '/admin/register';

        if (!isLoggedIn && !isPublicRoute) return '/login';
        if (isLoggedIn && isPublicRoute) {
          if (user!.role == 'admin') return '/admin';
          if (user.isFirstLogin) return '/seller/profile-setup';
          return '/seller';
        }

        if (isLoggedIn && user!.role == 'seller' && location.startsWith('/admin')) {
          return '/seller';
        }

        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
        GoRoute(
          path: '/admin/register',
          builder: (c, s) => const AdminRegisterScreen(),
        ),

        GoRoute(
          path: '/admin',
          builder: (c, s) => const AdminDashboardScreen(),
          routes: [
            GoRoute(
              path: 'create-seller',
              builder: (c, s) => const CreateSellerScreen(),
            ),
            GoRoute(
              path: 'sellers',
              builder: (c, s) => const SellerListScreen(),
            ),
            GoRoute(
              path: 'active-products',
              builder: (c, s) => const ActiveProductsScreen(),
            ),
          ],
        ),

        GoRoute(
          path: '/seller',
          builder: (c, s) => const SellerDashboardScreen(),
          routes: [
            GoRoute(
              path: 'profile-setup',
              builder: (c, s) => const SellerProfileSetupScreen(),
            ),
            GoRoute(
              path: 'products',
              builder: (c, s) => const ProductListScreen(),
            ),
            GoRoute(
              path: 'products/new',
              builder: (c, s) => const ProductFormScreen(),
            ),
            GoRoute(
              path: 'products/edit/:id',
              builder: (c, s) => ProductFormScreen(productId: s.pathParameters['id']),
            ),
          ],
        ),

        GoRoute(
          path: '/seller/profile-setup',
          builder: (c, s) => const SellerProfileSetupScreen(),
        ),
      ],
    );
  }
}
