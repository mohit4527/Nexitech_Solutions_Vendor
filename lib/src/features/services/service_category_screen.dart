import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'services_api.dart';
import '../categories/category_api.dart';

/// Service Category Screen showing services for a specific category
class ServiceCategoryScreen extends ConsumerWidget {
  final String categoryName;

  const ServiceCategoryScreen({
    super.key,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(servicesProvider);
    final categoriesAsync = ref.watch(activeCategoriesProvider);

    return servicesAsync.when(
      data: (allServices) {
        // Get the category ID for this category name
        String? targetCategoryId;
        categoriesAsync.whenData((categories) {
          final matchedCategory = categories.firstWhere(
            (cat) =>
                cat.name.toLowerCase().trim() ==
                categoryName.toLowerCase().trim(),
            orElse: () => categories.first,
          );
          targetCategoryId = matchedCategory.id;
        });

        // Filter services by category ID or category name (flexible matching)
        final categoryServices = allServices.where((service) {
          // Match by category name (from getter)
          final categoryMatch = service.category.toLowerCase().trim() ==
              categoryName.toLowerCase().trim();

          // Match by category ID (from field)
          final idMatch = targetCategoryId != null &&
              service.categoryId == targetCategoryId;

          return categoryMatch || idMatch;
        }).toList();

        print('🎯 [CATEGORY_SCREEN] Category: $categoryName');
        print('🎯 [CATEGORY_SCREEN] Target Category ID: $targetCategoryId');
        print('🎯 [CATEGORY_SCREEN] Total services: ${allServices.length}');
        print(
            '🎯 [CATEGORY_SCREEN] Filtered services: ${categoryServices.length}');
        for (var service in categoryServices) {
          print(
              '   - ${service.name} (Category: ${service.category}, ID: ${service.categoryId})');
        }

        return _buildScreen(context, categoryServices);
      },
      loading: () => Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: Text('$categoryName Services'),
          backgroundColor: const Color(0xFFE53935),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFFE53935),
          ),
        ),
      ),
      error: (error, stack) => Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: Text('$categoryName Services'),
          backgroundColor: const Color(0xFFE53935),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading services: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(servicesProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScreen(BuildContext context, List<Service> categoryServices) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('$categoryName Services'),
        backgroundColor: const Color(0xFFE53935),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE53935), Color(0xFFD32F2F)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _getIconForCategory(categoryName),
                        color: Colors.white,
                        size: 32,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              categoryName,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${categoryServices.length} services available',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Services List
            Text(
              'Available Services',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: categoryServices.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.category_outlined,
                            size: 80,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No services available',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'for $categoryName category',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      itemCount: categoryServices.length,
                      itemBuilder: (context, index) {
                        final service = categoryServices[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _ServiceCard(
                            title: service.name,
                            price: '₹${service.price.toInt()}',
                            duration: '${service.duration} min',
                            imageUrl: service.imageUrl,
                            description: service.description,
                            onTap: () {
                              // Navigate to service detail screen
                              context.push('/services/detail/${service.id}');
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForCategory(String category) {
    final cat = category.toLowerCase();
    if (cat.contains('hair') || cat.contains('haircut')) {
      return Icons.content_cut_rounded;
    } else if (cat.contains('spa') || cat.contains('massage')) {
      return Icons.spa_rounded;
    } else if (cat.contains('makeup')) {
      return Icons.palette_rounded;
    } else if (cat.contains('nail')) {
      return Icons.auto_awesome_rounded;
    } else if (cat.contains('skin')) {
      return Icons.face_rounded;
    } else if (cat.contains('eyebrow')) {
      return Icons.remove_red_eye_rounded;
    } else if (cat.contains('gym') || cat.contains('fitness')) {
      return Icons.fitness_center_rounded;
    } else if (cat.contains('tattoo') || cat.contains('tatto')) {
      return Icons.brush_rounded;
    } else {
      return Icons.category_rounded;
    }
  }
}

class _ServiceCard extends StatelessWidget {
  final String title;
  final String price;
  final String duration;
  final String? imageUrl;
  final String? description;
  final VoidCallback onTap;

  const _ServiceCard({
    required this.title,
    required this.price,
    required this.duration,
    this.imageUrl,
    this.description,
    required this.onTap,
  });

  // Get beautiful placeholder images based on service name
  String _getPlaceholderImage(String serviceName) {
    final name = serviceName.toLowerCase();
    if (name.contains('hair') || name.contains('cut')) {
      return 'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=300&h=200&fit=crop';
    } else if (name.contains('spa') || name.contains('massage')) {
      return 'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=300&h=200&fit=crop';
    } else if (name.contains('makeup') || name.contains('face')) {
      return 'https://images.unsplash.com/photo-1487412947147-5cebf100ffc2?w=300&h=200&fit=crop';
    } else if (name.contains('nail')) {
      return 'https://images.unsplash.com/photo-1604654894610-df63bc536371?w=300&h=200&fit=crop';
    } else if (name.contains('skin') || name.contains('facial')) {
      return 'https://images.unsplash.com/photo-1516975080664-ed2fc6a32937?w=300&h=200&fit=crop';
    } else {
      return 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=300&h=200&fit=crop';
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayImage =
        imageUrl?.isNotEmpty == true ? imageUrl! : _getPlaceholderImage(title);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service Image Section - Top full width
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Container(
                height: 200,
                width: double.infinity,
                child: Image.network(
                  displayImage,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFE53935),
                            Color(0xFF26D0CE),
                          ],
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.design_services,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: Colors.grey[200],
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFE53935),
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Service Details Section - Bottom
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 6),

                  // Description (if available)
                  if (description != null && description!.isNotEmpty)
                    Text(
                      description!,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                  const SizedBox(height: 10),

                  // Price and Duration Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Price
                      Text(
                        price,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4CAF50),
                        ),
                      ),

                      // Duration
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 14,
                              color: Color(0xFFE53935),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              duration,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFE53935),
                              ),
                            ),
                          ],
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
    );
  }
}
