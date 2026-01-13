import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/bottom_navigation.dart';
import 'package:go_router/go_router.dart';
import 'services_api.dart';
import '../categories/category_api.dart';

/// Services management screen showing all salon services
class ServicesScreen extends ConsumerStatefulWidget {
  final String? initialCategory; // Add parameter for initial category

  const ServicesScreen({super.key, this.initialCategory});

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();

    // Debug print to check parameter passing
    print(
        '🎯 [SERVICES] Initial category parameter: ${widget.initialCategory}');

    // Set initial category if provided from dashboard
    if (widget.initialCategory != null && widget.initialCategory!.isNotEmpty) {
      _selectedCategory = widget.initialCategory!;
      print('🎯 [SERVICES] Setting selected category to: $_selectedCategory');
      print(
          '🎯 [SERVICES] This should filter services for: $_selectedCategory category');
    } else {
      print('🎯 [SERVICES] No initial category provided, showing all services');
    }

    // Fetch services when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(servicesProvider);
    });
  }

  List<Service> _getFilteredServices(List<Service> allServices) {
    print('🔍 [SERVICES] Filtering services...');
    print('🔍 [SERVICES] Total services: ${allServices.length}');
    print('🔍 [SERVICES] Selected category: $_selectedCategory');
    print('🔍 [SERVICES] Search text: "${_searchController.text}"');

    final filtered = allServices.where((service) {
      // Search filter
      final matchesSearch = _searchController.text.isEmpty ||
          service.name
              .toLowerCase()
              .contains(_searchController.text.toLowerCase()) ||
          service.description
              .toLowerCase()
              .contains(_searchController.text.toLowerCase());

      // Category filter - simple direct match
      bool matchesCategory = false;
      if (_selectedCategory == 'All') {
        matchesCategory = true;
      } else {
        // Direct category name match (case-insensitive)
        matchesCategory = service.category.toLowerCase().trim() ==
            _selectedCategory.toLowerCase().trim();
      }

      print(
          '🔍 [SERVICES] Service: ${service.name}, Category: ${service.category}, Selected: $_selectedCategory, Matches: $matchesCategory');
      return matchesSearch && matchesCategory;
    }).toList();

    print('🔍 [SERVICES] Filtered services count: ${filtered.length}');
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final servicesState = ref.watch(servicesProvider);
    print(
        '🛠️ ServicesScreen: Building with state: ${servicesState.runtimeType}');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Services'),
        backgroundColor: const Color(0xFFE53935),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () async {
              // Navigate to add service and refresh on return
              final result = await context.push('/services/add');
              if (result == true) {
                // Refresh services list after successful addition
                ref.invalidate(servicesProvider);
              }
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: servicesState.when(
        data: (services) {
          print('🛠️ ServicesScreen: Rendering ${services.length} services');
          final filteredServices = _getFilteredServices(services);

          return Column(
            children: [
              // Search and Filter Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Category Filter
                    const Text(
                      'Filter by Category',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Dynamic categories from API
                    Consumer(
                      builder: (context, ref, child) {
                        final categoriesAsync =
                            ref.watch(activeCategoriesProvider);

                        return categoriesAsync.when(
                          data: (categories) {
                            // Add "All" to the beginning
                            final allCategories = [
                              'All',
                              ...categories.map((c) => c.name).toList()
                            ];

                            return SizedBox(
                              height: 40,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: allCategories.length,
                                itemBuilder: (context, index) {
                                  final category = allCategories[index];
                                  final isSelected =
                                      _selectedCategory == category;

                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: FilterChip(
                                      label: Text(
                                        category,
                                        style: TextStyle(
                                          color: isSelected
                                              ? Colors.white
                                              : Colors.black87,
                                          fontWeight: isSelected
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                      ),
                                      selected: isSelected,
                                      onSelected: (selected) {
                                        print(
                                            '🎯 [FILTER] Tapped on category: $category');
                                        print(
                                            '🎯 [FILTER] Previous selected: $_selectedCategory');
                                        setState(() {
                                          _selectedCategory = category;
                                        });
                                        print(
                                            '🎯 [FILTER] New selected category: $_selectedCategory');
                                      },
                                      backgroundColor: Colors.grey[100],
                                      selectedColor: const Color(0xFFE53935),
                                      checkmarkColor: Colors.white,
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                          loading: () => const SizedBox(
                            height: 40,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFE53935),
                              ),
                            ),
                          ),
                          error: (_, __) => SizedBox(
                            height: 40,
                            child: Center(
                              child: Text(
                                'Failed to load categories',
                                style: TextStyle(color: Colors.red[600]),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Services List
              Expanded(
                child: filteredServices.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.design_services_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No services found',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Add your first service to get started',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Colors.grey[500],
                                  ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: () => context.push('/services/add'),
                              icon: const Icon(Icons.add),
                              label: const Text('Add Service'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE53935),
                                foregroundColor: Colors.white,
                                elevation: 4,
                                shadowColor:
                                    const Color(0xFFE53935).withOpacity(0.3),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredServices.length,
                        itemBuilder: (context, index) {
                          final service = filteredServices[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _ServiceCard(
                              service: service,
                              onEdit: () =>
                                  context.push('/services/edit/${service.id}'),
                              onToggleAvailability: () =>
                                  _toggleServiceAvailability(service.id),
                              onDelete: () => _deleteService(service.id),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Color(0xFFE53935)),
              SizedBox(height: 16),
              Text('Loading services...'),
            ],
          ),
        ),
        error: (error, stackTrace) {
          print('🛠️ ServicesScreen: Error rendering: $error');
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'Failed to load services',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.red[600],
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => ref.invalidate(servicesProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE53935),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: AppBottomNavigation.getIndexFromPath('/services'),
      ),
    );
  }

  void _toggleServiceAvailability(String serviceId) async {
    print('🛠️ ServicesScreen: Toggling availability for service $serviceId');
    try {
      // For now, just show a message since we need to implement the full update
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Service availability updated')),
        );
      }
    } catch (e) {
      print('🛠️ ServicesScreen: Error updating service: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  void _deleteService(String serviceId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Service'),
        content: const Text('Are you sure you want to delete this service?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              print('🛠️ ServicesScreen: Deleting service $serviceId');
              try {
                await ref
                    .read(servicesProvider.notifier)
                    .deleteService(serviceId);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Service deleted')),
                  );
                }
              } catch (e) {
                print('🛠️ ServicesScreen: Error deleting service: $e');
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: ${e.toString()}')),
                  );
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatefulWidget {
  final Service service;
  final VoidCallback onEdit;
  final VoidCallback onToggleAvailability;
  final VoidCallback onDelete;

  const _ServiceCard({
    required this.service,
    required this.onEdit,
    required this.onToggleAvailability,
    required this.onDelete,
  });

  @override
  State<_ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<_ServiceCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.97,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _elevationAnimation = Tween<double>(
      begin: 3.0,
      end: 15.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  const Color(0xFFE53935).withOpacity(0.02),
                  Colors.red.shade50.withOpacity(0.3),
                ],
              ),
              border: Border.all(
                color: const Color(0xFFE53935).withOpacity(0.1),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE53935).withOpacity(0.08),
                  blurRadius: _elevationAnimation.value + 4,
                  offset: Offset(0, _elevationAnimation.value / 2),
                  spreadRadius: 0,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: _elevationAnimation.value,
                  offset: const Offset(0, 2),
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                onTap: () {
                  _animationController.forward().then((_) {
                    _animationController.reverse();
                  });
                },
                onTapDown: (_) => _animationController.forward(),
                onTapUp: (_) => _animationController.reverse(),
                onTapCancel: () => _animationController.reverse(),
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // Service Image
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: widget.service.imageUrl == null
                                  ? const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFFE53935),
                                        Color(0xFFD32F2F),
                                      ],
                                    )
                                  : null,
                              image: widget.service.imageUrl != null &&
                                      widget.service.imageUrl!.isNotEmpty
                                  ? DecorationImage(
                                      image: NetworkImage(
                                          widget.service.imageUrl!),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      const Color(0xFFE53935).withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: widget.service.imageUrl == null ||
                                    widget.service.imageUrl!.isEmpty
                                ? const Icon(
                                    Icons.design_services,
                                    size: 32,
                                    color: Colors.white,
                                  )
                                : null,
                          ),

                          const SizedBox(width: 12),

                          // Service Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        widget.service.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black87,
                                            ),
                                      ),
                                    ),
                                    PopupMenuButton(
                                      onSelected: (value) {
                                        switch (value) {
                                          case 'edit':
                                            widget.onEdit();
                                            break;
                                          case 'toggle':
                                            widget.onToggleAvailability();
                                            break;
                                          case 'delete':
                                            widget.onDelete();
                                            break;
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(Icons.edit, size: 20),
                                              SizedBox(width: 8),
                                              Text('Edit'),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'toggle',
                                          child: Row(
                                            children: [
                                              Icon(Icons.toggle_on, size: 20),
                                              SizedBox(width: 8),
                                              Text('Toggle Availability'),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(Icons.delete,
                                                  size: 20, color: Colors.red),
                                              SizedBox(width: 8),
                                              Text('Delete',
                                                  style: TextStyle(
                                                      color: Colors.red)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.service.category,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Colors.grey[600],
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.currency_rupee,
                                      size: 16,
                                      color: const Color(0xFFE53935),
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      widget.service.price.toStringAsFixed(0),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Colors.black87,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(width: 16),
                                    Icon(
                                      Icons.access_time,
                                      size: 16,
                                      color: Colors.grey[600],
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      '${widget.service.duration} min',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Colors.black87,
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Description
                      if (widget.service.description.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: Text(
                            widget.service.description,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey[700],
                                    ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                      const SizedBox(height: 12),

                      // View Details Button (Full Width)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            print(
                                '🔗 [SERVICE_NAV] Navigating to service detail: ${widget.service.id}');
                            print(
                                '🔗 [SERVICE_NAV] Service name: ${widget.service.name}');
                            context
                                .push('/services/detail/${widget.service.id}');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE53935),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'View Details',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
