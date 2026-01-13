/// Service model and API integration
library;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import '../../core/api_client.dart';
import '../../core/result.dart' as result;
import '../../core/exceptions.dart';
import '../categories/category_api.dart';
import '../shops/shop_service.dart'; // Import shop service for vendor salon ID

/// Service model
class Service {
  final String id;
  final String name;
  final String description;
  final double price;
  final int duration; // in minutes
  final String salonId;
  final String categoryId;
  final String? imageUrl; // Primary image for backward compatibility
  final List<String> images; // Multiple images (2-3 images)
  final bool isActive;
  final bool isHomeService; // New field for home service availability
  final DateTime createdAt;
  final DateTime updatedAt;

  const Service({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.duration,
    required this.salonId,
    required this.categoryId,
    this.imageUrl,
    this.images = const [], // Default to empty array
    this.isActive = true,
    this.isHomeService = false, // Default to false for existing services
    required this.createdAt,
    required this.updatedAt,
  });

  // Map category ID to name using real API categories
  String get category {
    print('🏷️ [CATEGORY_DEBUG] Raw categoryId: "$categoryId"');

    // Handle stringified object (fallback for old cached data)
    if (categoryId.contains('{') && categoryId.contains('_id:')) {
      // Extract ID from stringified object like "{_id: abc123, name: GYM, ...}"
      final idMatch = RegExp(r'_id:\s*([a-zA-Z0-9]+)').firstMatch(categoryId);
      if (idMatch != null) {
        final extractedId = idMatch.group(1)!;
        print(
            '🏷️ [CATEGORY_DEBUG] Extracted ID from string object: $extractedId');
        // Now map this ID to name
        return _mapCategoryIdToName(extractedId);
      }
      // Also try to extract name directly
      final nameMatch = RegExp(r'name:\s*([^,}]+)').firstMatch(categoryId);
      if (nameMatch != null) {
        final extractedName = nameMatch.group(1)!.trim();
        print(
            '🏷️ [CATEGORY_DEBUG] Extracted name from string object: $extractedName');
        return extractedName;
      }
    }

    // If categoryId is already a name, return it directly
    if (categoryId.contains(' ') ||
        [
          'Haircut',
          'Makeup',
          'Nails',
          'Skincare',
          'Eyebrows',
          'GYM',
          'Spa & Massage',
          'Tatto Studio'
        ].contains(categoryId)) {
      print('🏷️ [CATEGORY_DEBUG] CategoryId is already a name: "$categoryId"');
      return categoryId;
    }

    return _mapCategoryIdToName(categoryId);
  }

  // Helper method to map category ID to name
  String _mapCategoryIdToName(String id) {
    // Map real API category IDs to display names (from your API logs)
    const categoryMap = {
      // Real category IDs from API
      '69337cfa370b45bf411cb60c': 'GYM',
      '69307adbf5e8e7df73c4b756': 'Tatto Studio',
      '69307182f5e8e7df73c4b6a7': 'Eyebrows',
      '69300fb1489a1bc9a32d5bcb': 'Skincare',
      '692e826f17fa8bda8f49ea99': 'Makeup',
      '692e74d717fa8bda8f49ea89': 'Spa & Massage',
      '692fcfdd52b8e844b14f0c49': 'Nails',
      '692aba2f1b925f69fcf3a46d': 'Haircut',
      // Old mappings (backup)
      '692e85ab17fa8bda8f49ea9d': 'Cutting Services',
      '675005ddfc5811c4d719959d': 'Cutting Services',
      // Legacy fallbacks
      'CAT_001': 'Haircut',
      'CAT_002': 'Spa & Massage',
      'CAT_003': 'Makeup',
      'CAT_004': 'Nails',
      'CAT_005': 'Skincare',
      'CAT_006': 'Eyebrows',
    };
    final mappedName = categoryMap[id];
    if (mappedName != null) {
      print('🏷️ [CATEGORY_DEBUG] Mapped "$id" to "$mappedName"');
      return mappedName;
    }

    // If no mapping found, check if it's a valid MongoDB ObjectId pattern
    if (id.length == 24 && RegExp(r'^[0-9a-fA-F]+$').hasMatch(id)) {
      print(
          '🏷️ [CATEGORY_DEBUG] Unknown category ID: "$id", using fallback name');
      // Return a generic name for unknown category IDs
      return 'Unknown Category';
    }

    print('🏷️ [CATEGORY_DEBUG] Using original categoryId as name: "$id"');
    return id;
  }

  factory Service.fromJson(Map<String, dynamic> json) {
    // Extract category ID - handle both string and object
    String extractedCategoryId = '';
    final categoryField = json['categoryId'] ?? json['category'];

    if (categoryField != null) {
      if (categoryField is String) {
        extractedCategoryId = categoryField;
      } else if (categoryField is Map) {
        // Category is an object, extract _id
        extractedCategoryId =
            (categoryField['_id'] ?? categoryField['id'] ?? '').toString();
      } else {
        extractedCategoryId = categoryField.toString();
      }
    }

    print('🏷️ [SERVICE_PARSE] Category field: $categoryField');
    print('🏷️ [SERVICE_PARSE] Extracted category ID: $extractedCategoryId');

    // Parse images array
    List<String> imagesList = [];
    if (json['images'] != null && json['images'] is List) {
      imagesList = (json['images'] as List)
          .map((img) => _buildFullImageUrl(img) ?? '')
          .where((url) => url.isNotEmpty)
          .toList();
    }

    // For backward compatibility: if no images array but imageUrl exists, use it
    final primaryImage = _buildFullImageUrl(json['imageUrl'] ?? json['image']);
    if (imagesList.isEmpty && primaryImage != null) {
      imagesList.add(primaryImage);
    }

    return Service(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['title'] ?? json['name'] ?? '')
          .toString(), // API uses 'title' not 'name'
      description: (json['description'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      duration: (json['durationMins'] ?? json['duration'] ?? 0)
          as int, // API uses 'durationMins'
      salonId: (json['salonId'] ?? '').toString(),
      categoryId: extractedCategoryId,
      imageUrl:
          primaryImage ?? (imagesList.isNotEmpty ? imagesList.first : null),
      images: imagesList, // Multiple images array
      isActive: json['isActive'] as bool? ?? true,
      isHomeService: json['isHomeService'] as bool? ?? false, // New field
      createdAt: DateTime.parse(
          (json['createdAt'] ?? DateTime.now().toIso8601String()).toString()),
      updatedAt: DateTime.parse(
          (json['updatedAt'] ?? DateTime.now().toIso8601String()).toString()),
    );
  }

  /// Helper method to build full image URLs from relative paths
  static String? _buildFullImageUrl(dynamic imageValue) {
    if (imageValue == null || imageValue.toString().isEmpty) {
      print('🖼️ [IMAGE_URL] No image value provided');
      return null;
    }

    final imageStr = imageValue.toString();
    print('🖼️ [IMAGE_URL] Raw image value: $imageStr');

    // If already a full URL, return as is
    if (imageStr.startsWith('http://') || imageStr.startsWith('https://')) {
      print('🖼️ [IMAGE_URL] Already full URL: $imageStr');
      return imageStr;
    }

    // Build full URL from relative path
    const baseUrl = 'https://backend.fixsservices.com';
    String fullUrl;
    if (imageStr.startsWith('/')) {
      fullUrl = '$baseUrl$imageStr';
    } else {
      fullUrl = '$baseUrl/$imageStr';
    }

    print('🖼️ [IMAGE_URL] Built full URL: $fullUrl');
    return fullUrl;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'duration': duration,
      'salonId': salonId,
      'categoryId': categoryId,
      'imageUrl': imageUrl,
      'images': images, // Multiple images
      'isActive': isActive,
      'isHomeService': isHomeService, // New field
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

/// Service request model for API operations
class ServiceRequest {
  final String title; // Changed from name to title
  final String description;
  final double price;
  final int durationMins; // Changed from duration to durationMins
  final String category; // Changed from categoryId to category
  final String salonId; // Made required

  const ServiceRequest({
    required this.title,
    required this.description,
    required this.price,
    required this.durationMins,
    required this.category,
    required this.salonId,
  });

  Map<String, dynamic> toJson() {
    // Correct API fields as per updated curl example
    final json = {
      'salonId': salonId,
      'title': title,
      'description': description,
      'price': price,
      'durationMins': durationMins,
      'category': category,
    };

    print('🛠️ [SERVICE_REQUEST] CORRECT API fields: $json');

    return json;
  }
}

/// Services API service
class ServicesApiService {
  final ApiClient _apiClient;

  ServicesApiService(this._apiClient);

  /// Get all services
  Future<result.Result<List<Service>>> getServices(
      {String? salonId, String? categoryId}) async {
    try {
      print('🛠️ [SERVICES_API] Fetching services...');

      String endpoint = '/services';
      Map<String, dynamic> queryParams = {};

      if (salonId != null) queryParams['salonId'] = salonId;
      if (categoryId != null) queryParams['categoryId'] = categoryId;

      final response =
          await _apiClient.get(endpoint, queryParameters: queryParams);

      if (response.statusCode == 200) {
        List<dynamic> data;

        // Handle different response formats
        if (response.data is List) {
          // Direct array response
          data = response.data as List<dynamic>;
        } else if (response.data is Map) {
          // Wrapped response
          final responseMap = response.data as Map<String, dynamic>;
          final rawData = responseMap['services'] ?? responseMap['data'] ?? [];
          data = rawData is List ? rawData as List<dynamic> : <dynamic>[];
        } else {
          data = <dynamic>[];
        }

        final services = data
            .map((json) => Service.fromJson(json as Map<String, dynamic>))
            .toList();
        return result.Result.success(services);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to fetch services: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else {
        String errorMessage = 'Failed to fetch services';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Create new service
  Future<result.Result<Service>> createService(ServiceRequest request) async {
    try {
      print(
          '🛠️ [SERVICES_API] Creating service with data: ${request.toJson()}');

      // Use correct API field names from curl example
      final correctData = request.toJson();

      print('🛠️ [SERVICES_API] Using CORRECT API fields: $correctData');

      final response =
          await _apiClient.post<dynamic>('/services', data: correctData);

      print(
          '🛠️ [SERVICES_API] Create response status: ${response.statusCode}');
      print('🛠️ [SERVICES_API] Create response data: ${response.data}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        dynamic serviceData;

        if (response.data is Map) {
          final responseMap = response.data as Map<String, dynamic>;
          serviceData =
              responseMap['service'] ?? responseMap['data'] ?? response.data;
        } else {
          serviceData = response.data;
        }

        final service = Service.fromJson(serviceData as Map<String, dynamic>);
        return result.Result.success(service);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to create service: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else {
        String errorMessage = 'Failed to create service';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Update service
  Future<result.Result<Service>> updateService(
      String serviceId, ServiceRequest request) async {
    try {
      final response =
          await _apiClient.put('/services/$serviceId', data: request.toJson());

      if (response.statusCode == 200) {
        dynamic serviceData;

        if (response.data is Map) {
          final responseMap = response.data as Map<String, dynamic>;
          serviceData =
              responseMap['service'] ?? responseMap['data'] ?? response.data;
        } else {
          serviceData = response.data;
        }

        final service = Service.fromJson(serviceData as Map<String, dynamic>);
        return result.Result.success(service);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to update service: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else if (e.response?.statusCode == 404) {
        return result.Result.failure(
            const NotFoundException('Service not found'));
      } else {
        String errorMessage = 'Failed to update service';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Delete service
  Future<result.Result<void>> deleteService(String serviceId) async {
    try {
      final response = await _apiClient.delete('/services/$serviceId');

      if (response.statusCode == 200 || response.statusCode == 204) {
        return result.Result.success(null);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to delete service: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else if (e.response?.statusCode == 404) {
        return result.Result.failure(
            const NotFoundException('Service not found'));
      } else {
        String errorMessage = 'Failed to delete service';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Create new service with multipart form data (with image)
  Future<result.Result<Service>> createServiceWithImage(
      ServiceRequest request, File? imageFile) async {
    try {
      print(
          '🛠️ [SERVICES_API] Creating service with image: ${imageFile?.path}');

      // Create FormData for multipart request
      final formData = FormData.fromMap({
        'salonId': request.salonId,
        'title': request.title,
        'description': request.description,
        'price': request.price.toString(),
        'durationMins': request.durationMins.toString(),
        'category': request.category,
      });

      // Add image file if provided
      if (imageFile != null) {
        formData.files.add(MapEntry(
          'image',
          await MultipartFile.fromFile(
            imageFile.path,
            filename: 'service_image.jpg',
          ),
        ));
        print('🛠️ [SERVICES_API] Added image file: ${imageFile.path}');
      }

      print('🛠️ [SERVICES_API] FormData fields: ${formData.fields}');

      final response = await _apiClient.post('/services', data: formData);

      print(
          '🛠️ [SERVICES_API] Create response status: ${response.statusCode}');
      print('🛠️ [SERVICES_API] Create response data: ${response.data}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        dynamic serviceData;

        if (response.data is Map) {
          final responseMap = response.data as Map<String, dynamic>;
          serviceData =
              responseMap['service'] ?? responseMap['data'] ?? response.data;
        } else {
          serviceData = response.data;
        }

        final service = Service.fromJson(serviceData as Map<String, dynamic>);
        return result.Result.success(service);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to create service: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else {
        String errorMessage = 'Failed to create service';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Create new service with multiple images (2-3 images)
  Future<result.Result<Service>> createServiceWithMultipleImages(
      ServiceRequest request, List<File> imageFiles) async {
    try {
      print(
          '🛠️ [SERVICES_API] Creating service with ${imageFiles.length} images');

      // Create FormData for multipart request
      final formData = FormData.fromMap({
        'salonId': request.salonId,
        'title': request.title,
        'description': request.description,
        'price': request.price.toString(),
        'durationMins': request.durationMins.toString(),
        'category': request.category,
      });

      // Add multiple image files (2-3 images)
      // Note: Backend uses 'image' field for all images (not 'images')
      for (int i = 0; i < imageFiles.length && i < 3; i++) {
        final imageFile = imageFiles[i];
        formData.files.add(MapEntry(
          'image', // Backend expects 'image' field (singular) even for multiple
          await MultipartFile.fromFile(
            imageFile.path,
            filename: 'service_image_${i + 1}.jpg',
          ),
        ));
        print('📸 [SERVICES_API] Added image ${i + 1}: ${imageFile.path}');
      }

      print('🛠️ [SERVICES_API] FormData fields: ${formData.fields}');
      print('📸 [SERVICES_API] Total images: ${formData.files.length}');

      final response = await _apiClient.post('/services', data: formData);

      print(
          '🛠️ [SERVICES_API] Create response status: ${response.statusCode}');
      print('🛠️ [SERVICES_API] Create response data: ${response.data}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        dynamic serviceData;

        if (response.data is Map) {
          final responseMap = response.data as Map<String, dynamic>;
          serviceData =
              responseMap['service'] ?? responseMap['data'] ?? response.data;
        } else {
          serviceData = response.data;
        }

        final service = Service.fromJson(serviceData as Map<String, dynamic>);
        print(
            '✅ [SERVICES_API] Service created with ${service.images.length} images');
        return result.Result.success(service);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to create service: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      print('❌ [SERVICES_API] DioException: ${e.message}');
      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else {
        String errorMessage = 'Failed to create service';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      print('❌ [SERVICES_API] Unexpected error: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Update service with multipart form data (with image)
  Future<result.Result<Service>> updateServiceWithImage(
      String serviceId, ServiceRequest request, File? imageFile) async {
    try {
      print(
          '🛠️ [SERVICES_API] Updating service with image: ${imageFile?.path}');

      // Create FormData for multipart request
      final formData = FormData.fromMap({
        'title': request.title,
        'description': request.description,
        'price': request.price.toString(),
        'durationMins': request.durationMins.toString(),
        'category': request.category,
      });

      // Add image file if provided
      if (imageFile != null) {
        formData.files.add(
          MapEntry(
            'image',
            await MultipartFile.fromFile(
              imageFile.path,
              filename: 'service_image.jpg',
            ),
          ),
        );
        print('🛠️ [SERVICES_API] Added image file: ${imageFile.path}');
      }

      print('🛠️ [SERVICES_API] FormData fields: ${formData.fields}');

      final response =
          await _apiClient.put('/services/$serviceId', data: formData);

      print(
          '🛠️ [SERVICES_API] Update response status: ${response.statusCode}');
      print('🛠️ [SERVICES_API] Update response data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        dynamic serviceData;

        if (response.data is Map) {
          final responseMap = response.data as Map<String, dynamic>;
          serviceData =
              responseMap['service'] ?? responseMap['data'] ?? response.data;
        } else {
          serviceData = response.data;
        }

        final service = Service.fromJson(serviceData as Map<String, dynamic>);
        return result.Result.success(service);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to update service: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else if (e.response?.statusCode == 404) {
        return result.Result.failure(
          const NotFoundException('Service not found'),
        );
      }

      String errorMessage = 'Failed to update service';
      if (e.response?.data != null) {
        try {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        } catch (_) {}
      }
      return result.Result.failure(ServerException(errorMessage));
    } catch (e) {
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Get services grouped by category for a specific salon
  Future<result.Result<List<CategoryWithServices>>>
      getServicesGroupedByCategory(String salonId) async {
    try {
      final endpoint = '/services/salon/$salonId/by-category';
      final response = await _apiClient.get(endpoint);

      if (response.statusCode == 200) {
        final data = response.data is List ? response.data as List : [];
        final List<CategoryWithServices> groups = [];

        for (var item in data) {
          if (item is Map<String, dynamic>) {
            final catJson = item['category'] as Map<String, dynamic>?;
            final servicesJson = item['services'] as List<dynamic>?;

            if (catJson != null) {
              final category = Category(
                id: catJson['_id']?.toString() ?? '',
                name: catJson['name']?.toString() ?? '',
                description: catJson['description']?.toString() ?? '',
                subcategories: [],
                iconUrl: catJson['icon']?.toString(),
                isActive: true,
                vendorId: salonId,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              );

              final services = <Service>[];
              if (servicesJson != null) {
                for (var s in servicesJson) {
                  if (s is Map<String, dynamic>) {
                    try {
                      services.add(Service.fromJson(s));
                    } catch (_) {}
                  }
                }
              }

              groups.add(
                  CategoryWithServices(category: category, services: services));
            }
          }
        }

        return result.Result.success(groups);
      } else {
        return result.Result.failure(
          ServerException('Failed to fetch grouped services'),
        );
      }
    } catch (e) {
      return result.Result.failure(ServerException('Error: $e'));
    }
  }
}

/// Simple model for category + its services returned by admin endpoint
class CategoryWithServices {
  final Category category;
  final List<Service> services;

  CategoryWithServices({required this.category, required this.services});
}

/// Services API service provider
final servicesApiServiceProvider = Provider<ServicesApiService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ServicesApiService(apiClient);
});

/// Provider for services grouped by category for a salon
final servicesByCategoryProvider =
    FutureProvider.family<List<CategoryWithServices>, String>(
        (ref, salonId) async {
  final api = ref.watch(servicesApiServiceProvider);
  final result = await api.getServicesGroupedByCategory(salonId);
  return result.when(success: (data) => data, failure: (_) => []);
});

/// Services notifier for state management
class ServicesNotifier extends AsyncNotifier<List<Service>> {
  ServicesApiService get _servicesApiService =>
      ref.read(servicesApiServiceProvider);

  @override
  Future<List<Service>> build() async {
    print('🛠️ Initializing ServicesNotifier...');
    return await _fetchServices();
  }

  Future<List<Service>> _fetchServices(
      {String? salonId, String? categoryId}) async {
    print('🛠️ ServicesNotifier: Starting _fetchServices');

    try {
      // Get logged-in vendor's shop ID to filter services
      // Use ref.watch to listen to shops state changes
      final shops = ref.watch(shopsProvider);
      print(
          '🏪 ServicesNotifier: Shops state - ${shops.shops.length} shops found');

      final vendorSalonId =
          shops.shops.isNotEmpty ? shops.shops.first.id : null;

      if (vendorSalonId == null || vendorSalonId.isEmpty) {
        print(
            '⚠️ ServicesNotifier: No shop found for vendor, returning empty list');
        print(
            'ℹ️ ServicesNotifier: Make sure shops are loaded before accessing services');
        return [];
      }

      print(
          '🏪 ServicesNotifier: Fetching services for salonId: $vendorSalonId');

      // Pass vendor's salon ID to API
      final result =
          await _servicesApiService.getServices(salonId: vendorSalonId);

      return result.when(
        success: (services) {
          print(
              '🛠️ ServicesNotifier: Successfully loaded ${services.length} services for this vendor');
          return services;
        },
        failure: (exception) {
          print(
              '🛠️ ServicesNotifier: Error loading services: ${exception.message}');
          throw Exception(exception.message);
        },
      );
    } catch (e) {
      print('🛠️ ServicesNotifier: Exception in _fetchServices: $e');
      rethrow;
    }
  }

  /// Create new service
  Future<void> createService(ServiceRequest request) async {
    print('🛠️ ServicesNotifier: Creating service: ${request.title}');
    try {
      // Ensure salonId is set from logged-in vendor's shop
      final shops = ref.read(shopsProvider);
      if (shops.shops.isEmpty) {
        throw Exception('No shop found. Please create a shop first.');
      }

      final vendorSalonId = shops.shops.first.id;
      print(
          '🏪 ServicesNotifier: Attaching salonId: $vendorSalonId to service');

      // Create updated request with vendor's salon ID
      final updatedRequest = ServiceRequest(
        title: request.title,
        description: request.description,
        price: request.price,
        durationMins: request.durationMins,
        category: request.category,
        salonId: vendorSalonId, // Set vendor's salon ID
      );

      final result = await _servicesApiService.createService(updatedRequest);

      result.when(
        success: (_) {
          print(
              '🛠️ ServicesNotifier: Successfully created service for vendor salon');
          ref.invalidateSelf(); // Refresh the data
        },
        failure: (exception) {
          print(
              '🛠️ ServicesNotifier: Error creating service: ${exception.message}');
          throw Exception(exception.message);
        },
      );
    } catch (e) {
      print('🛠️ ServicesNotifier: Exception creating service: $e');
      rethrow;
    }
  }

  /// Create service with multiple images upload (2-3 images)
  Future<void> createServiceWithMultipleImages(
      ServiceRequest request, List<File> imageFiles) async {
    print(
        '🛠️ ServicesNotifier: Creating service with ${imageFiles.length} images: ${request.title}');
    try {
      final result = await _servicesApiService.createServiceWithMultipleImages(
          request, imageFiles);

      result.when(
        success: (_) {
          print(
              '🛠️ ServicesNotifier: Successfully created service with multiple images');
          ref.invalidateSelf(); // Refresh the data
        },
        failure: (exception) {
          print(
              '🛠️ ServicesNotifier: Error creating service: ${exception.message}');
          throw Exception(exception.message);
        },
      );
    } catch (e) {
      print('🛠️ ServicesNotifier: Exception creating service: $e');
      rethrow;
    }
  }

  /// Create service with image upload (multipart)
  Future<void> createServiceWithImage(
      ServiceRequest request, File? imageFile) async {
    print(
        '🛠️ ServicesNotifier: Creating service with image: ${request.title}');
    try {
      final result =
          await _servicesApiService.createServiceWithImage(request, imageFile);

      result.when(
        success: (service) {
          print(
              '🛠️ ServicesNotifier: Successfully created service with image');
          ref.invalidateSelf(); // Refresh the data
        },
        failure: (exception) {
          print(
              '🛠️ ServicesNotifier: Error creating service: ${exception.message}');
          throw Exception(exception.message);
        },
      );
    } catch (e) {
      print('🛠️ ServicesNotifier: Exception creating service with image: $e');
      rethrow;
    }
  }

  /// Update service
  Future<void> updateService(String serviceId, ServiceRequest request) async {
    print('🛠️ ServicesNotifier: Updating service: $serviceId');
    try {
      final result =
          await _servicesApiService.updateService(serviceId, request);

      result.when(
        success: (_) {
          print('🛠️ ServicesNotifier: Successfully updated service');
          ref.invalidateSelf(); // Refresh the data
        },
        failure: (exception) {
          print(
              '🛠️ ServicesNotifier: Error updating service: ${exception.message}');
          throw Exception(exception.message);
        },
      );
    } catch (e) {
      print('🛠️ ServicesNotifier: Exception updating service: $e');
      rethrow;
    }
  }

  /// Update service with image upload (multipart)
  Future<void> updateServiceWithImage(
      String serviceId, ServiceRequest request, File? imageFile) async {
    print('🛠️ ServicesNotifier: Updating service with image: $serviceId');
    try {
      final result = await _servicesApiService.updateServiceWithImage(
          serviceId, request, imageFile);

      result.when(
        success: (service) {
          print(
              '🛠️ ServicesNotifier: Successfully updated service with image');
          ref.invalidateSelf(); // Refresh the data
        },
        failure: (exception) {
          print(
              '🛠️ ServicesNotifier: Error updating service: ${exception.message}');
          throw Exception(exception.message);
        },
      );
    } catch (e) {
      print('🛠️ ServicesNotifier: Exception updating service with image: $e');
      rethrow;
    }
  }

  /// Delete service
  Future<void> deleteService(String serviceId) async {
    print('🛠️ ServicesNotifier: Deleting service: $serviceId');
    try {
      final result = await _servicesApiService.deleteService(serviceId);

      result.when(
        success: (_) {
          print('🛠️ ServicesNotifier: Successfully deleted service');
          ref.invalidateSelf(); // Refresh the data
        },
        failure: (exception) {
          print(
              '🛠️ ServicesNotifier: Error deleting service: ${exception.message}');
          throw Exception(exception.message);
        },
      );
    } catch (e) {
      print('🛠️ ServicesNotifier: Exception deleting service: $e');
      rethrow;
    }
  }
}

/// Services provider
final servicesProvider =
    AsyncNotifierProvider<ServicesNotifier, List<Service>>(() {
  return ServicesNotifier();
});
