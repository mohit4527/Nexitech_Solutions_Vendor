/// App routing configuration using GoRouter
///
/// Defines all application routes with authentication guards,
/// nested navigation, and smooth transitions between screens
library;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexitech_solutions_vendorapp/src/features/auth/login_screen.dart';

import '../features/auth/auth_providers.dart';
import 'package:nexitech_solutions_vendorapp/src/features/auth/auth_model.dart';
import '../features/shops/shop_service.dart';
import '../features/auth/signup_screen.dart';
import '../features/auth/phone_check_screen.dart';
import '../features/onboarding/shop_setup_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/dashboard/vendor_dashboard_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/services/services_screen.dart';
import '../features/services/add_service_screen.dart';
import '../features/services/edit_service_screen.dart';
import '../features/services/service_detail_screen.dart';
import '../features/services/service_category_screen.dart';
import '../features/services/home_services_screen.dart';
import '../features/bookings/bookings_screen.dart';
import '../features/bookings/booking_detail_screen.dart';
import '../features/staff/staff_screen.dart';
import '../features/staff/add_staff_screen.dart';
import '../features/staff/edit_staff_screen.dart';
import '../features/staff/staff_earnings_screen.dart';
import '../features/staff/withdrawal_requests_screen.dart';
import '../features/staff/home_service_assignment_screen.dart';
import '../features/staff/staff_history_screen.dart';
import '../features/earnings/earnings_screen.dart';
import '../features/categories/categories_screen.dart';
import '../features/categories/add_category_screen.dart';
import '../features/shops/shop_details_screen.dart';
import '../features/dashboard/recommend_shop_screen.dart';
import '../features/dashboard/advertise_shop_screen.dart';

/// App router provider
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash', // Start with splash to check auth status
    debugLogDiagnostics: true,
    redirect: (context, state) {
      // Get current auth state
      final authState = ref.read(authStateProvider);

      print('🛣️ [ROUTER] Redirect check for location: ${state.uri.path}');
      print('🛣️ [ROUTER] Auth status: ${authState.status}');
      print(
          '🛣️ [ROUTER] Is authenticated: ${authState.status == AuthStatus.authenticated}');

      // Skip redirect during loading state to prevent loops
      if (authState.status == AuthStatus.loading) {
        print('🛣️ [ROUTER] Auth loading, no redirect');
        return null;
      }

      // If user is authenticated
      if (authState.status == AuthStatus.authenticated) {
        // Get shops state to check if user has created any shop
        final shopsState = ref.read(shopsProvider);
        final hasShop = shopsState.shops.isNotEmpty;
        final shopsLoaded =
            !shopsState.isLoading && shopsState.errorMessage == null;

        print(
            '🏪 [ROUTER] User has ${shopsState.shops.length} shops, hasShop: $hasShop, loading: ${shopsState.isLoading}');

        // If shops haven't been fetched yet and not currently loading, trigger fetch
        if (shopsState.shops.isEmpty &&
            !shopsState.isLoading &&
            shopsState.errorMessage == null) {
          print('🏪 [ROUTER] Triggering shops fetch for authenticated user');
          // Trigger fetch but don't block - let the UI handle loading states
          SchedulerBinding.instance.addPostFrameCallback((_) {
            ref.read(shopsProvider.notifier).fetchShops();
          });
          // Don't redirect while loading
          return null;
        }

        // If trying to access auth screens when already authenticated
        if (state.uri.path == '/login' ||
            state.uri.path == '/signup' ||
            state.uri.path == '/splash' ||
            state.uri.path == '/') {
          // If still loading shops, don't redirect yet
          if (shopsState.isLoading) {
            print('🛣️ [ROUTER] Shops still loading, waiting...');
            return null;
          }

          // If user has shop, go to dashboard
          if (hasShop) {
            print(
                '🛣️ [ROUTER] Authenticated user with shop, redirecting to dashboard');
            return '/dashboard';
          }
          // If user has no shop and shops have been loaded, go to dashboard
          else if (shopsLoaded) {
            print(
                '🛣️ [ROUTER] Authenticated user without shop, redirecting to dashboard');
            return '/dashboard';
          }
          // If error state or still loading, don't redirect
          else {
            print('🛣️ [ROUTER] Shops loading or error state, no redirect');
            return null;
          }
        }

        // Allow authenticated users to access all routes even without shop
        // Shop setup can be done from profile page
        // No forced redirect needed
      }

      // If user is not authenticated, redirect to login for protected routes
      if (authState.status == AuthStatus.unauthenticated ||
          authState.status == AuthStatus.error) {
        if (state.uri.path.startsWith('/dashboard') ||
            state.uri.path.startsWith('/shop-setup') ||
            state.uri.path.startsWith('/bookings') ||
            state.uri.path.startsWith('/categories') ||
            state.uri.path.startsWith('/services') ||
            state.uri.path.startsWith('/staff') ||
            state.uri.path.startsWith('/earnings') ||
            state.uri.path.startsWith('/profile')) {
          print('🛣️ [ROUTER] Redirecting unauthenticated user to login');
          return '/login';
        }
      }

      print('🛣️ [ROUTER] No redirect applied');
      return null;
    },
    routes: [
      // Splash/Loading Route
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Auth Routes
      GoRoute(
        path: '/phone-check',
        name: 'phone-check',
        builder: (context, state) => const PhoneCheckScreen(),
      ),

      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) {
          final phone = state.uri.queryParameters['phone'];
          return LoginScreen(phone: phone);
        },
      ),

      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignUpScreen(),
      ),

      // Home Route (redirect based on auth status)
      GoRoute(
        path: '/',
        name: 'home',
        redirect: (context, state) {
          final authState = ref.read(authStateProvider);
          if (authState.status == AuthStatus.authenticated) {
            print(
                '🏠 [ROUTER] Home route accessed (authenticated), redirecting to dashboard');
            return '/dashboard';
          } else {
            print(
                '🏠 [ROUTER] Home route accessed (unauthenticated), redirecting to login');
            return '/login';
          }
        },
      ),

      // Shop Setup Route (outside shell for full screen)
      GoRoute(
        path: '/shop-setup',
        name: 'shop-setup',
        builder: (context, state) {
          print('🏗️ [ROUTER] Shop setup route builder called!');
          print('🏗️ [ROUTER] Route state: ${state.uri.path}');
          return const ShopSetupScreen();
        },
      ),

      // Dashboard Route
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) {
          print('🏠 [ROUTER] Dashboard route accessed!');
          return const VendorDashboardScreen();
        },
        routes: [
          // Recommend Shop Route
          GoRoute(
            path: 'recommend-shop',
            name: 'recommend-shop',
            builder: (context, state) => const RecommendShopScreen(),
          ),
          // Advertise Shop Route
          GoRoute(
            path: 'advertise-shop',
            name: 'advertise-shop',
            builder: (context, state) => const AdvertiseShopScreen(),
          ),
        ],
      ),

      // Bookings Route
      GoRoute(
        path: '/bookings',
        name: 'bookings',
        builder: (context, state) => const BookingsScreen(),
        routes: [
          GoRoute(
            path: 'detail/:id',
            name: 'booking-detail',
            builder: (context, state) {
              final bookingId = state.pathParameters['id']!;
              return BookingDetailScreen(bookingId: bookingId);
            },
          ),
        ],
      ),

      // Categories Route
      GoRoute(
        path: '/categories',
        name: 'categories',
        builder: (context, state) => const CategoriesScreen(),
        routes: [
          GoRoute(
            path: 'add',
            name: 'add-category',
            builder: (context, state) => const AddCategoryScreen(),
          ),
        ],
      ),

      // Service Category Route
      GoRoute(
        path: '/service-category/:categoryName',
        name: 'service-category',
        builder: (context, state) {
          final categoryName = state.pathParameters['categoryName']!;
          return ServiceCategoryScreen(
              categoryName: Uri.decodeComponent(categoryName));
        },
      ),

      // Services Route
      GoRoute(
        path: '/services',
        name: 'services',
        builder: (context, state) {
          // Get category from query parameters
          final categoryParam = state.uri.queryParameters['category'];
          return ServicesScreen(initialCategory: categoryParam);
        },
        routes: [
          GoRoute(
            path: 'add',
            name: 'add-service',
            builder: (context, state) => const AddServiceScreen(),
          ),
          GoRoute(
            path: 'detail/:serviceId',
            name: 'service-detail',
            builder: (context, state) {
              final serviceId = state.pathParameters['serviceId']!;
              return ServiceDetailScreen(serviceId: serviceId);
            },
          ),
          GoRoute(
            path: 'edit/:serviceId',
            name: 'edit-service',
            builder: (context, state) {
              final serviceId = state.pathParameters['serviceId']!;
              return EditServiceScreen(serviceId: serviceId);
            },
          ),
        ],
      ),

      // Home Services Route
      GoRoute(
        path: '/home-services',
        name: 'home-services',
        builder: (context, state) => const HomeServicesScreen(),
      ),

      // Staff Route
      GoRoute(
        path: '/staff',
        name: 'staff',
        builder: (context, state) => const StaffScreen(),
        routes: [
          GoRoute(
            path: 'add',
            name: 'add-staff',
            builder: (context, state) => const AddStaffScreen(),
          ),
          GoRoute(
            path: 'edit/:staffId',
            name: 'edit-staff',
            builder: (context, state) {
              final staffId = state.pathParameters['staffId']!;
              return EditStaffScreen(staffId: staffId);
            },
          ),
          GoRoute(
            path: 'earnings',
            name: 'staff-earnings',
            builder: (context, state) => const StaffEarningsScreen(),
          ),
          GoRoute(
            path: 'withdrawals',
            name: 'staff-withdrawals',
            builder: (context, state) => const WithdrawalRequestsScreen(),
          ),
          GoRoute(
            path: 'home-services',
            name: 'staff-home-services',
            builder: (context, state) => const HomeServiceAssignmentScreen(),
          ),
          GoRoute(
            path: 'history',
            name: 'staff-history',
            builder: (context, state) => const StaffHistoryScreen(),
          ),
        ],
      ),

      // Earnings Route
      GoRoute(
        path: '/earnings',
        name: 'earnings',
        builder: (context, state) => const EarningsScreen(),
      ),

      // Profile Route
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),

      // Notifications Route
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),

      // Shop Details Route
      GoRoute(
        path: '/shop-details/:shopId',
        name: 'shop-details',
        builder: (context, state) {
          try {
            final shopId = state.pathParameters['shopId'];
            print('🏪 [ROUTER] Shop details route - shopId: $shopId');

            if (shopId == null || shopId.isEmpty) {
              print('❌ [ROUTER] Invalid shopId: $shopId');
              return const ErrorScreen(error: null);
            }

            final shop = state.extra as Shop?; // Optional shop data
            print('🏪 [ROUTER] Shop data passed: ${shop?.name ?? 'null'}');

            return ShopDetailsScreen(
              shopId: shopId,
              shop: shop,
            );
          } catch (e) {
            print('❌ [ROUTER] Error in shop details route: $e');
            return ErrorScreen(error: Exception('Navigation error: $e'));
          }
        },
      ),
    ],
    errorBuilder: (context, state) => ErrorScreen(error: state.error),
  );
});

/// Error Screen for navigation errors
class ErrorScreen extends StatelessWidget {
  final Exception? error;

  const ErrorScreen({super.key, this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'Navigation Error',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              error?.toString() ?? 'Unknown error occurred',
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/login'),
              child: const Text('Go to Login'),
            ),
          ],
        ),
      ),
    );
  }
}
