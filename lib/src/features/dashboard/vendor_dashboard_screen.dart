import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_providers.dart';
import '../categories/category_api.dart';
import '../services/services_api.dart';
import '../shops/shop_service.dart';
import '../videos/video_service.dart';
import '../notifications/notification_service.dart';
import '../../core/widgets/fixs_logo.dart';
import '../../widgets/bottom_navigation.dart';

/// Main vendor dashboard with statistics, bookings, and quick actions matching FIXS design
class VendorDashboardScreen extends ConsumerStatefulWidget {
  const VendorDashboardScreen({super.key});

  @override
  ConsumerState<VendorDashboardScreen> createState() =>
      _VendorDashboardScreenState();
}

class _VendorDashboardScreenState extends ConsumerState<VendorDashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh profile, shops and videos when dashboard loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('📱 [DASHBOARD_INIT] Initializing dashboard...');
      ref.read(authStateProvider.notifier).refreshProfile();
      ref.read(shopsProvider.notifier).fetchShops();
      // Fetch vendor videos from new endpoint
      ref.read(videosProvider.notifier).fetchVendorVideos();
      print('📱 [DASHBOARD_INIT] Dashboard initialization complete');
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Green Header Section
          Container(
            padding:
                const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE53935), // FIXS Red
                  Color(0xFFFF5252), // Bright Red
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
            child: Column(
              children: [
                // Top Row with Profile and Notification
                Row(
                  children: [
                    // FIXS Logo and User Info
                    Expanded(
                      child: Row(
                        children: [
                          const FixsLogoHeader(size: 40),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.businessName != null &&
                                          user!.businessName!.isNotEmpty
                                      ? 'Hi, ${user.businessName}! 👋'
                                      : user?.name != null &&
                                              user!.name.isNotEmpty
                                          ? 'Hi, ${user.name}! 👋'
                                          : 'Hi, Beautiful! 👋',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on,
                                      size: 14,
                                      color: Colors.white70,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        user?.businessAddress ??
                                            'Sector 63, Noida, 201309',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.white70,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Profile Icon
                    IconButton(
                      onPressed: () => context.go('/profile'),
                      icon: const Icon(
                        Icons.person_outline,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Notification Icon with badge
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        IconButton(
                          onPressed: () => context.push('/notifications'),
                          icon: const Icon(
                            Icons.notifications_outlined,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        if (unreadCount > 0)
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 18,
                                minHeight: 18,
                              ),
                              child: Text(
                                unreadCount > 9 ? '9+' : unreadCount.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Search Bar removed
              ],
            ),
          ),

          // Main Content
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await Future<void>.delayed(const Duration(seconds: 1));
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Conditional Home Services Quick Action Card
                    Consumer(
                      builder: (context, ref, child) {
                        final shopsState = ref.watch(shopsProvider);

                        // Check if any shop has home service available
                        final hasHomeService = shopsState.shops
                            .any((shop) => shop.homeServiceAvailable);

                        if (hasHomeService) {
                          print(
                              '🏠 [DASHBOARD] Home service available - showing section');
                          return Column(
                            children: [
                              _buildHomeServicesCard(),
                              const SizedBox(height: 24),
                            ],
                          );
                        } else {
                          print(
                              '🏠 [DASHBOARD] No home service available - hiding section');
                          // Don't show home services section if not available
                          return const SizedBox.shrink();
                        }
                      },
                    ),

                    // Services Section
                    const Text(
                      'Services',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Dynamic Service Categories Grid - Get from Admin API
                    Consumer(
                      builder: (context, ref, child) {
                        // Use activeCategoriesProvider to show global categories from admin
                        final categoriesAsync =
                            ref.watch(activeCategoriesProvider);

                        print(
                            '📂 [CATEGORIES_DEBUG] Fetching global categories from admin');

                        return categoriesAsync.when(
                          data: (categories) {
                            print(
                                '✅ [CATEGORIES_DEBUG] Loaded ${categories.length} categories');
                            for (var i = 0; i < categories.length; i++) {
                              print(
                                  '   📌 Category $i: ${categories[i].name} (ID: ${categories[i].id})');
                            }

                            if (categories.isEmpty) {
                              return Container(
                                padding: const EdgeInsets.all(32),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey[200]!),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.category_outlined,
                                      size: 48,
                                      color: Colors.grey[400],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No services yet',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Categories will be added by admin',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[500],
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              );
                            }

                            // Show category tiles from admin categories
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.95,
                              ),
                              itemCount: categories.length,
                              itemBuilder: (context, index) {
                                final category = categories[index];

                                // Define colors matching the design image
                                final colorConfigs = [
                                  {
                                    'color': const Color(0xFFFF8A8A),
                                    'bg': const Color(0xFFFFD6D6)
                                  }, // Pink - Haircut
                                  {
                                    'color': const Color(0xFF5DD9D3),
                                    'bg': const Color(0xFFB8F1ED)
                                  }, // Teal - Spa & Massage
                                  {
                                    'color': const Color(0xFF5FC4E7),
                                    'bg': const Color(0xFFAADFF3)
                                  }, // Blue - Makeup
                                  {
                                    'color': const Color(0xFFFADB6C),
                                    'bg': const Color(0xFFFFF4C4)
                                  }, // Yellow - Nails
                                  {
                                    'color': const Color(0xFFD4A7DC),
                                    'bg': const Color(0xFFEDD4F3)
                                  }, // Purple - Skincare
                                  {
                                    'color': const Color(0xFF7FC8E9),
                                    'bg': const Color(0xFFBCE3F5)
                                  }, // Light Blue - Eyebrows
                                  {
                                    'color': const Color(0xFFFADB6C),
                                    'bg': const Color(0xFFFFF4C4)
                                  }, // Yellow - Home Salon
                                  {
                                    'color': const Color(0xFFD4A7DC),
                                    'bg': const Color(0xFFEDD4F3)
                                  }, // Purple - GYM
                                  {
                                    'color': const Color(0xFF7FC8E9),
                                    'bg': const Color(0xFFBCE3F5)
                                  }, // Light Blue - Tattoo Studio
                                ];

                                final colorSet =
                                    colorConfigs[index % colorConfigs.length];

                                // Get appropriate icon based on category name
                                IconData categoryIcon =
                                    _getCategoryIcon(category.name);

                                return AnimatedContainer(
                                  duration: Duration(
                                      milliseconds: 200 + (index * 100)),
                                  child: _ServiceCard(
                                    title: category.name,
                                    color: colorSet['color']!,
                                    backgroundColor: colorSet['bg']!,
                                    icon: categoryIcon,
                                    onTap: () {
                                      // Navigate to service category screen
                                      final route =
                                          '/service-category/${Uri.encodeComponent(category.name)}';
                                      print(
                                          '🚀 [DASHBOARD] Navigating to service category: $route');
                                      context.push(route);
                                    },
                                    isLarge: false,
                                  ),
                                );
                              },
                            );
                          },
                          loading: () => const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFE53935),
                            ),
                          ),
                          error: (error, stack) => Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.red[50],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.error_outline,
                                    color: Colors.red[600]),
                                const SizedBox(height: 8),
                                Text(
                                  'Error loading categories: $error',
                                  style: TextStyle(color: Colors.red[600]),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'StackTrace: ${stack.toString()}',
                                  style: TextStyle(
                                      color: Colors.red[400], fontSize: 10),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Popular Now Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Popular Now',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/services'),
                          child: const Text(
                            'View All',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFFE53935),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Popular Services Horizontal List - Show ALL services
                    Consumer(
                      builder: (context, ref, child) {
                        final servicesAsync = ref.watch(servicesProvider);

                        return servicesAsync.when(
                          data: (services) {
                            if (services.isEmpty) {
                              return Container(
                                height: 200,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.design_services_outlined,
                                          size: 48, color: Colors.grey),
                                      const SizedBox(height: 16),
                                      const Text('No services uploaded yet',
                                          style: TextStyle(color: Colors.grey)),
                                      const SizedBox(height: 8),
                                      TextButton(
                                        onPressed: () =>
                                            context.push('/services/add'),
                                        child: const Text(
                                            'Add Your First Service',
                                            style: TextStyle(
                                                color: Color(0xFFE53935))),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                            return SizedBox(
                              height: 200,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: services.length,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                itemBuilder: (context, index) {
                                  final service = services[index];
                                  return _PopularServiceCard(
                                    title: service.name,
                                    price: '₹${service.price.toInt()}',
                                    rating: 4.8, // Static rating for now
                                    duration: '${service.duration} min',
                                    imageUrl: service.imageUrl ??
                                        'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=300',
                                    onTap: () => context.push('/services'),
                                  );
                                },
                              ),
                            );
                          },
                          loading: () => Container(
                            height: 200,
                            child: const Center(
                              child: CircularProgressIndicator(
                                  color: Color(0xFFE53935)),
                            ),
                          ),
                          error: (error, stack) => Container(
                            height: 200,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.error_outline,
                                      color: Colors.red),
                                  const SizedBox(height: 8),
                                  const Text('Failed to load services',
                                      style: TextStyle(color: Colors.red)),
                                  TextButton(
                                    onPressed: () =>
                                        ref.refresh(servicesProvider),
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 32),

                    // 🎥 Video Tutorial Card
                    _buildVideoTutorialCard(),

                    const SizedBox(height: 32),

                    // 🌟 Promotion Section - Recommend & Advertise
                    _buildPromotionSection(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: AppBottomNavigation.getIndexFromPath('/dashboard'),
      ),
    );
  }

  /// Build Home Services Quick Action Card - Status Only (Non-Clickable)
  Widget _buildHomeServicesCard() {
    return Consumer(
      builder: (context, ref, child) {
        final shopsState = ref.watch(shopsProvider);
        final isHomeServiceEnabled =
            shopsState.shops.any((shop) => shop.homeServiceAvailable);

        // 🏠 Non-clickable status card - just shows if home service is active
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isHomeServiceEnabled
                  ? [const Color(0xFFE53935), const Color(0xFFFF5252)]
                  : [Colors.grey[400]!, Colors.grey[500]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: (isHomeServiceEnabled
                        ? const Color(0xFFE53935)
                        : Colors.grey[400]!)
                    .withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.home_work,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isHomeServiceEnabled
                          ? 'Home Services Active ✓'
                          : 'Home Services Inactive',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isHomeServiceEnabled
                          ? 'Customers can book services at their location'
                          : 'Home service feature is not enabled',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isHomeServiceEnabled
                      ? Icons.check_circle
                      : Icons.info_outline,
                  color: isHomeServiceEnabled
                      ? const Color(0xFFE53935)
                      : Colors.grey[600],
                  size: 20,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build Promotion Section - Recommend Shop & Advertise
  Widget _buildPromotionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4),
          child: Text(
            'Grow Your Business 🚀',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _PromotionCard(
                title: 'Recommend\nMy Shop',
                subtitle: 'Get Featured',
                icon: Icons.recommend_outlined,
                gradient: const [
                  Color(0xFF667EEA),
                  Color(0xFF764BA2),
                ],
                onTap: () => context.push('/dashboard/recommend-shop'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _PromotionCard(
                title: 'Advertise\nMy Shop',
                subtitle: 'Boost Visibility',
                icon: Icons.campaign_outlined,
                gradient: const [
                  Color(0xFFF093FB),
                  Color(0xFFF5576C),
                ],
                onTap: () => context.push('/dashboard/advertise-shop'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Helper method to get icons for different services
  IconData _getIconForService(String serviceName) {
    final service = serviceName.toLowerCase();
    if (service.contains('hair') || service.contains('cut')) {
      return Icons.content_cut;
    } else if (service.contains('spa') || service.contains('massage')) {
      return Icons.spa_outlined;
    } else if (service.contains('makeup') || service.contains('beauty')) {
      return Icons.face_outlined;
    } else if (service.contains('nail')) {
      return Icons.back_hand_outlined;
    } else if (service.contains('skin') || service.contains('facial')) {
      return Icons.face_retouching_natural_outlined;
    } else if (service.contains('eyebrow') || service.contains('eye')) {
      return Icons.visibility_outlined;
    } else if (service.contains('beard') || service.contains('mustache')) {
      return Icons.face_6_outlined;
    } else if (service.contains('color') || service.contains('dye')) {
      return Icons.palette_outlined;
    } else if (service.contains('wax')) {
      return Icons.clear_outlined;
    } else if (service.contains('therapy') || service.contains('treatment')) {
      return Icons.healing_outlined;
    } else {
      return Icons.star_outline;
    }
  }

  // Helper method to get icons for categories matching design image
  IconData _getCategoryIcon(String categoryName) {
    final category = categoryName.toLowerCase();
    if (category.contains('hair') || category.contains('haircut')) {
      return Icons.content_cut_rounded;
    } else if (category.contains('spa') || category.contains('massage')) {
      return Icons.spa_rounded;
    } else if (category.contains('makeup')) {
      return Icons.palette_rounded;
    } else if (category.contains('nail')) {
      return Icons.auto_awesome_rounded;
    } else if (category.contains('skin')) {
      return Icons.face_rounded;
    } else if (category.contains('eyebrow')) {
      return Icons.remove_red_eye_rounded;
    } else if (category.contains('home') || category.contains('salon')) {
      return Icons.home_rounded;
    } else if (category.contains('gym') || category.contains('fitness')) {
      return Icons.fitness_center_rounded;
    } else if (category.contains('tattoo') || category.contains('tatto')) {
      return Icons.brush_rounded;
    } else {
      return Icons.category_rounded;
    }
  }

  /// Build Video Tutorial Card - Real data from admin panel
  Widget _buildVideoTutorialCard() {
    return Consumer(
      builder: (context, ref, child) {
        final videosState = ref.watch(videosProvider);

        print(
            '🎥 [VIDEO_CARD_DEBUG] Videos count: ${videosState.videos.length}, Loading: ${videosState.isLoading}');

        // Show loading state
        if (videosState.isLoading) {
          print('🎥 [VIDEO_CARD_DEBUG] Showing loading state');
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFE53935),
              ),
            ),
          );
        }

        // Show error or empty state
        if (videosState.videos.isEmpty) {
          print('🎥 [VIDEO_CARD_DEBUG] No videos - showing empty state');
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.video_library_outlined,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 12),
                Text(
                  'Learn About The App',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'No tutorial videos available yet',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          );
        }

        // Show first video from API
        final video = videosState.videos.first;
        print('🎥 [VIDEO_CARD_DEBUG] Showing video: ${video.title}');

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Video Header with Icon
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE53935),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.play_circle_outlined,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Learn About The App',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE53935),
                            ),
                          ),
                          Text(
                            video.title,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        video.duration,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Video Thumbnail Section - Cleaner Design
              GestureDetector(
                onTap: () {
                  print('🎥 [VIDEO_CARD_DEBUG] Tapped video: ${video.title}');
                  VideoService.showInlineVideoPlayer(
                      context, video.videoUrl, video.title);
                },
                child: Container(
                  width: double.infinity,
                  height: 180,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.grey[200]!,
                      width: 1,
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Gradient background
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFFE53935).withOpacity(0.1),
                              const Color(0xFFFF5252).withOpacity(0.05),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),

                      // Play Button in Center
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE53935),
                            borderRadius: BorderRadius.circular(50),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFE53935).withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.play_arrow,
                            color: Colors.white,
                            size: 36,
                          ),
                        ),
                      ),

                      // Duration Badge - Top Right
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.circle,
                                size: 5,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                video.duration,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Video Info Section
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Description
                    Text(
                      video.description.isNotEmpty
                          ? video.description
                          : 'Complete step by step tutorial...',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 12),

                    // Watch Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          print('🎥 [VIDEO_CARD] Watch now button tapped');
                          VideoService.showInlineVideoPlayer(
                              context, video.videoUrl, video.title);
                        },
                        icon: const Icon(Icons.play_arrow, size: 18),
                        label: const Text('Tap to watch tutorial!'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFE5E5),
                          foregroundColor: const Color(0xFFE53935),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Helper card widget for displaying service categories
class _ServiceCard extends StatelessWidget {
  final String title;
  final Color color;
  final Color backgroundColor;
  final IconData icon;
  final VoidCallback onTap;
  final bool isLarge;

  const _ServiceCard({
    required this.title,
    required this.color,
    required this.backgroundColor,
    required this.icon,
    required this.onTap,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(isLarge ? 16 : 14),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 5),
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon container with better design
            Container(
              width: isLarge ? 56 : 48,
              height: isLarge ? 56 : 48,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                icon,
                size: isLarge ? 30 : 26,
                color: Colors.white,
              ),
            ),
            SizedBox(height: isLarge ? 10 : 8),
            Flexible(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isLarge ? 13 : 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  height: 1.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Helper card widget for displaying popular services with ratings and pricing
class _PopularServiceCard extends StatelessWidget {
  final String title;
  final String price;
  final double rating;
  final String duration;
  final String imageUrl;
  final VoidCallback onTap;

  const _PopularServiceCard({
    required this.title,
    required this.price,
    required this.rating,
    required this.duration,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 100,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                image: DecorationImage(
                  image: NetworkImage(imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    duration,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        price,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE53935),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 12,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            rating.toString(),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}

/// Promotion Card Widget
class _PromotionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _PromotionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'Apply Now',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.95),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward,
                  color: Colors.white.withOpacity(0.95),
                  size: 14,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
