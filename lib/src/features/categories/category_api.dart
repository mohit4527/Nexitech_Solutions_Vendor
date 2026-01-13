import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../core/api_client.dart';
import '../../core/exceptions.dart';
import '../../core/result.dart' as result;

/// Category model
class Category {
  final String id;
  final String name;
  final String description;
  final List<String> subcategories;
  final String? iconUrl;
  final bool isActive;
  final String vendorId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Category({
    required this.id,
    required this.name,
    required this.description,
    required this.subcategories,
    this.iconUrl,
    required this.isActive,
    required this.vendorId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      subcategories: json['subcategories'] != null
          ? List<String>.from(json['subcategories'] as List)
          : [],
      iconUrl: json['iconUrl']?.toString() ?? json['icon']?.toString(),
      isActive: json['isActive'] == true || json['active'] == true,
      vendorId:
          json['vendorId']?.toString() ?? json['vendor']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }
}

/// Category request model for creating/updating
class CategoryRequest {
  final String name;
  final String description;
  final List<String> subcategories;
  final String? iconPath; // For file upload

  const CategoryRequest({
    required this.name,
    required this.description,
    required this.subcategories,
    this.iconPath,
  });

  Future<FormData> toFormData() async {
//     print('🔧 [CATEGORY_REQUEST] Building FormData...');
//     print('🔧 [CATEGORY_REQUEST] Name: $name');
//     print('🔧 [CATEGORY_REQUEST] Description: $description');
//     print('🔧 [CATEGORY_REQUEST] Subcategories: $subcategories');

    final formData = FormData.fromMap({
      'name': name,
      'description': description,
    });

    // Add subcategories as individual form fields (if any)
    if (subcategories.isNotEmpty) {
//       print('🔧 [CATEGORY_REQUEST] Adding subcategories to FormData...');
      for (int i = 0; i < subcategories.length; i++) {
        formData.fields.add(MapEntry('subcategories[$i]', subcategories[i]));
//         print('🔧 [CATEGORY_REQUEST] Added subcategory[$i]: ${subcategories[i]}');
      }
    }

    // Add icon file if provided
    if (iconPath != null && iconPath!.isNotEmpty) {
//       print('🔧 [CATEGORY_REQUEST] Adding icon file: $iconPath');
      formData.files.add(MapEntry(
        'icon',
        await MultipartFile.fromFile(iconPath!),
      ));
    } else {
//       print('🔧 [CATEGORY_REQUEST] No icon file provided');
    }

//     print('🔧 [CATEGORY_REQUEST] FormData built successfully');
    return formData;
  }
}

/// Category API service
class CategoryApiService {
  final ApiClient _apiClient;

  CategoryApiService(this._apiClient);

  /// Get all categories
  Future<result.Result<List<Category>>> getCategories() async {
    try {
      final response = await _apiClient.get<dynamic>('/categories');

      if (response.statusCode == 200) {
        List<dynamic> data;

//         print('✅ [CATEGORY_API] Status 200 - Processing response...');
//         print('✅ [CATEGORY_API] Data is List: ${response.data is List}');
//         print('✅ [CATEGORY_API] Data is Map: ${response.data is Map}');

        if (response.data is List) {
          data = response.data as List<dynamic>;
//           print('✅ [CATEGORY_API] Response is already a list');
        } else if (response.data is Map) {
          final responseMap = response.data as Map<String, dynamic>;
//           print('✅ [CATEGORY_API] Response is a Map with keys: ${responseMap.keys}');

          final rawData = responseMap['categories'] ??
              responseMap['data'] ??
              [response.data];
          data = rawData is List ? rawData as List<dynamic> : <dynamic>[];

//           print('✅ [CATEGORY_API] Extracted data from map, length: ${data.length}');
        } else {
          data = <dynamic>[];
//           print('⚠️ [CATEGORY_API] Unknown response type, using empty list');
        }

//         print('📊 [CATEGORY_API] Total items to parse: ${data.length}');

        final categories = <Category>[];
        for (int i = 0; i < data.length; i++) {
          try {
            final json = data[i] as Map<String, dynamic>;
//             print('📂 [CATEGORY_API] Parsing category $i: ${json['name'] ?? json['_id'] ?? 'Unknown'}');
            final category = Category.fromJson(json);
            categories.add(category);
//             print('✅ [CATEGORY_API] Category $i parsed successfully - ${category.name}');
          } catch (e) {
//             print('❌ [CATEGORY_API] Error parsing category $i: $e');
//             print('❌ [CATEGORY_API] Category data: ${data[i]}');
          }
        }

//         print('✅ [CATEGORY_API] Successfully parsed ${categories.length} categories');
//         print('📂 [CATEGORY_API] Categories: ${categories.map((c) => c.name).toList()}');
//         print('📂 [CATEGORY_API] ========== FETCH COMPLETE ==========');

        return result.Result.success(categories);
      } else {
//         print('❌ [CATEGORY_API] Non-200 status code: ${response.statusCode}');
//         print('❌ [CATEGORY_API] Response message: ${response.statusMessage}');
        return result.Result.failure(
          ServerException(
              'Failed to fetch categories: ${response.statusMessage}'),
        );
      }
    } catch (e) {
//       print('💥 [CATEGORY_API] ========== ERROR OCCURRED ==========');
//       print('💥 [CATEGORY_API] Error type: ${e.runtimeType}');
//       print('💥 [CATEGORY_API] Error: $e');
//       print('💥 [CATEGORY_API] ========== END ERROR ==========');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Get active categories only
  Future<result.Result<List<Category>>> getActiveCategories() async {
    try {
//       print('📂 [CATEGORY_API] Fetching active categories...');

      final response = await _apiClient.get<dynamic>('/categories/active');

      if (response.statusCode == 200) {
        List<dynamic> data;

        if (response.data is List) {
          data = response.data as List<dynamic>;
        } else if (response.data is Map) {
          final responseMap = response.data as Map<String, dynamic>;
          final rawData = responseMap['categories'] ??
              responseMap['data'] ??
              [response.data];
          data = rawData is List ? rawData as List<dynamic> : <dynamic>[];
        } else {
          data = <dynamic>[];
        }

        final categories = data
            .map((json) => Category.fromJson(json as Map<String, dynamic>))
            .toList();

//         print('✅ [CATEGORY_API] Found ${categories.length} active categories');
        return result.Result.success(categories);
      } else {
        return result.Result.failure(
          ServerException('Failed to fetch active categories'),
        );
      }
    } catch (e) {
//       print('💥 [CATEGORY_API] Error: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Get categories by salon ID from admin (for vendor dashboard)
  Future<result.Result<List<Category>>> getCategoriesBySalon(
      String salonId) async {
    try {
//       print('📂 [SALON_CATEGORIES] ========== FETCHING SALON CATEGORIES ==========');
//       print('📂 [SALON_CATEGORIES] Salon ID: $salonId');

      final endpoint = '/services/salon/$salonId/by-category';
//       print('📂 [SALON_CATEGORIES] Endpoint: $endpoint');

      final response = await _apiClient.get<dynamic>(endpoint);

//       print('📥 [SALON_CATEGORIES] Response received!');
//       print('📥 [SALON_CATEGORIES] Status Code: ${response.statusCode}');
//       print('📥 [SALON_CATEGORIES] Response Type: ${response.data.runtimeType}');
//       print('📥 [SALON_CATEGORIES] Response Data: ${response.data}');

      if (response.statusCode == 200) {
        List<dynamic> data;

//         print('✅ [SALON_CATEGORIES] Status 200 - Processing response...');
//         print('✅ [SALON_CATEGORIES] Data is List: ${response.data is List}');
//         print('✅ [SALON_CATEGORIES] Data is Map: ${response.data is Map}');

        if (response.data is List) {
          data = response.data as List<dynamic>;
//           print('✅ [SALON_CATEGORIES] Response is already a list, length: ${data.length}');
        } else if (response.data is Map) {
          final responseMap = response.data as Map<String, dynamic>;
//           print('✅ [SALON_CATEGORIES] Response is a Map with keys: ${responseMap.keys}');

          final rawData = responseMap['categories'] ??
              responseMap['data'] ??
              [response.data];
          data = rawData is List ? rawData as List<dynamic> : <dynamic>[];

//           print('✅ [SALON_CATEGORIES] Extracted data, length: ${data.length}');
        } else {
          data = <dynamic>[];
//           print('⚠️ [SALON_CATEGORIES] Unknown response type, using empty list');
        }

//         print('📊 [SALON_CATEGORIES] Total items to parse: ${data.length}');

        final categories = <Category>[];
        for (int i = 0; i < data.length; i++) {
          try {
            final json = data[i] as Map<String, dynamic>;
//             print('📂 [SALON_CATEGORIES] Parsing category $i: ${json['name'] ?? json['_id'] ?? 'Unknown'}');
            final category = Category.fromJson(json);
            categories.add(category);
//             print('✅ [SALON_CATEGORIES] Category $i parsed - ${category.name}');
          } catch (e) {
//             print('❌ [SALON_CATEGORIES] Error parsing category $i: $e');
//             print('❌ [SALON_CATEGORIES] Category data: ${data[i]}');
          }
        }

//         print('✅ [SALON_CATEGORIES] Successfully parsed ${categories.length} categories');
//         print('📂 [SALON_CATEGORIES] Categories: ${categories.map((c) => c.name).toList()}');
//         print('📂 [SALON_CATEGORIES] ========== FETCH COMPLETE ==========');

        return result.Result.success(categories);
      } else {
//         print('❌ [SALON_CATEGORIES] Non-200 status: ${response.statusCode}');
//         print('❌ [SALON_CATEGORIES] Message: ${response.statusMessage}');
        return result.Result.failure(
          ServerException('Failed to fetch salon categories'),
        );
      }
    } catch (e) {
//       print('💥 [SALON_CATEGORIES] ========== ERROR OCCURRED ==========');
//       print('💥 [SALON_CATEGORIES] Error type: ${e.runtimeType}');
//       print('💥 [SALON_CATEGORIES] Error: $e');
//       print('💥 [SALON_CATEGORIES] ========== END ERROR ==========');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Create new category
  Future<result.Result<Category>> createCategory(
      CategoryRequest request) async {
    try {
//       print('📂 [CATEGORY_API] 🚀 Starting category creation process...');
//       print('📂 [CATEGORY_API] 📝 Category Name: "${request.name}"');
//       print('📂 [CATEGORY_API] 📄 Description: "${request.description}"');
//       print('📂 [CATEGORY_API] 🏷️ Subcategories: ${request.subcategories}');

      // Create FormData for multipart upload
//       print('📂 [CATEGORY_API] 🔧 Building FormData...');
      final formData = await request.toFormData();

//       print('📂 [CATEGORY_API] ✅ FormData ready - making API call to POST /categories');
//       print('📂 [CATEGORY_API] 🌐 Base URL: https://backend.fixsservices.com/api');

      final response = await _apiClient.post('/categories', data: formData);

//       print('📂 [CATEGORY_API] 📡 API Response received!');
//       print('📂 [CATEGORY_API] ✅ Response Status: ${response.statusCode}');
//       print('📂 [CATEGORY_API] 📊 Response Headers: ${response.headers}');
//       print('📂 [CATEGORY_API] 📦 Raw Response Data: ${response.data}');
//       print('📂 [CATEGORY_API] 📦 Response Data Type: ${response.data.runtimeType}');

      if (response.statusCode == 201 || response.statusCode == 200) {
//         print('📂 [CATEGORY_API] 🎉 SUCCESS! Category creation successful');

        dynamic categoryData;
//         print('📂 [CATEGORY_API] 🔍 Parsing response data...');

        if (response.data is Map) {
//           print('📂 [CATEGORY_API] 📋 Response is Map type');
          final responseMap = response.data as Map<String, dynamic>;
//           print('📂 [CATEGORY_API] 🗂️ Response keys: ${responseMap.keys.toList()}');

          categoryData =
              responseMap['category'] ?? responseMap['data'] ?? response.data;
//           print('📂 [CATEGORY_API] 📦 Extracted categoryData: $categoryData');
        } else {
//           print('📂 [CATEGORY_API] 📋 Response is direct data');
          categoryData = response.data;
        }

//         print('📂 [CATEGORY_API] 🏗️ Creating Category object from data...');
        final category =
            Category.fromJson(categoryData as Map<String, dynamic>);
//         print('📂 [CATEGORY_API] ✅ Category object created successfully!');
//         print('📂 [CATEGORY_API] 🆔 Category ID: ${category.id}');
//         print('📂 [CATEGORY_API] 📝 Category Name: ${category.name}');

        return result.Result.success(category);
      } else {
//         print('📂 [CATEGORY_API] ❌ FAILURE! Unexpected status code: ${response.statusCode}');
//         print('📂 [CATEGORY_API] ❌ Status Message: ${response.statusMessage}');
//         print('📂 [CATEGORY_API] ❌ Response Data: ${response.data}');

        return result.Result.failure(
          ServerException(
              'Failed to create category: ${response.statusMessage}'),
        );
      }
    } on DioException catch (dioError) {
//       print('📂 [CATEGORY_API] 🚨 DIO EXCEPTION CAUGHT!');
//       print('📂 [CATEGORY_API] ❌ Error Type: ${dioError.type}');
//       print('📂 [CATEGORY_API] ❌ Error Message: ${dioError.message}');
//       print('📂 [CATEGORY_API] ❌ Request Path: ${dioError.requestOptions.path}');
//       print('📂 [CATEGORY_API] ❌ Request Method: ${dioError.requestOptions.method}');

      if (dioError.response != null) {
//         print('📂 [CATEGORY_API] 📡 Error Response Status: ${dioError.response!.statusCode}');
//         print('📂 [CATEGORY_API] 📡 Error Response Data: ${dioError.response!.data}');
//         print('📂 [CATEGORY_API] 📡 Error Response Headers: ${dioError.response!.headers}');

        String errorMessage = 'API Error';
        if (dioError.response!.data is Map) {
          final errorData = dioError.response!.data as Map<String, dynamic>;
          errorMessage = (errorData['message'] ??
              errorData['error'] ??
              'API Error') as String;
        }

        return result.Result.failure(
          ApiException(errorMessage, dioError.response!.statusCode),
        );
      } else {
//         print('📂 [CATEGORY_API] 🌐 No response received - network error');
        return result.Result.failure(
          NetworkException('Network error: ${dioError.message}'),
        );
      }
    } on Exception catch (e) {
//       print('📂 [CATEGORY_API] 🚨 GENERAL EXCEPTION CAUGHT!');
//       print('📂 [CATEGORY_API] ❌ Exception Type: ${e.runtimeType}');
//       print('📂 [CATEGORY_API] ❌ Exception Message: $e');
      return result.Result.failure(
        ServerException('API Error: $e'),
      );
    } catch (e) {
//       print('📂 [CATEGORY_API] 🚨 UNKNOWN ERROR CAUGHT!');
//       print('📂 [CATEGORY_API] ❌ Error Type: ${e.runtimeType}');
//       print('📂 [CATEGORY_API] ❌ Error Message: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Update category
  Future<result.Result<Category>> updateCategory(
      String categoryId, CategoryRequest request) async {
    try {
//       print('📂 [CATEGORY_API] Updating category: $categoryId');

      final response = await _apiClient.put(
        '/categories/$categoryId',
        data: {
          'name': request.name,
          'description': request.description,
          'subcategories': request.subcategories,
        },
      );

      if (response.statusCode == 200) {
        dynamic categoryData;

        if (response.data is Map) {
          final responseMap = response.data as Map<String, dynamic>;
          categoryData =
              responseMap['category'] ?? responseMap['data'] ?? response.data;
        } else {
          categoryData = response.data;
        }

        final category =
            Category.fromJson(categoryData as Map<String, dynamic>);
        return result.Result.success(category);
      } else {
        return result.Result.failure(
          ServerException('Failed to update category'),
        );
      }
    } catch (e) {
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Delete category
  Future<result.Result<bool>> deleteCategory(String categoryId) async {
    try {
//       print('📂 [CATEGORY_API] 🚀 Starting category deletion process...');
//       print('📂 [CATEGORY_API] 🆔 Category ID: $categoryId');
//       print('📂 [CATEGORY_API] 🌐 Making DELETE request to /categories/$categoryId');
//       print('📂 [CATEGORY_API] 🌐 Base URL: https://backend.fixsservices.com/api');

      final response = await _apiClient.delete('/categories/$categoryId');

//       print('📂 [CATEGORY_API] 📡 Delete response received!');
//       print('📂 [CATEGORY_API] ✅ Response Status: ${response.statusCode}');
//       print('📂 [CATEGORY_API] 📊 Response Headers: ${response.headers}');
//       print('📂 [CATEGORY_API] 📦 Response Data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 204) {
//         print('📂 [CATEGORY_API] 🎉 SUCCESS! Category deleted successfully');
        return result.Result.success(true);
      } else {
//         print('📂 [CATEGORY_API] ❌ FAILURE! Unexpected status code during delete: ${response.statusCode}');
//         print('📂 [CATEGORY_API] ❌ Status Message: ${response.statusMessage}');

        return result.Result.failure(
          ServerException(
              'Failed to delete category: ${response.statusMessage}'),
        );
      }
    } on DioException catch (dioError) {
//       print('📂 [CATEGORY_API] 🚨 DIO EXCEPTION during delete!');
//       print('📂 [CATEGORY_API] ❌ Error Type: ${dioError.type}');
//       print('📂 [CATEGORY_API] ❌ Error Message: ${dioError.message}');
//       print('📂 [CATEGORY_API] ❌ Request Path: ${dioError.requestOptions.path}');

      if (dioError.response != null) {
//         print('📂 [CATEGORY_API] 📡 Error Response Status: ${dioError.response!.statusCode}');
//         print('📂 [CATEGORY_API] 📡 Error Response Data: ${dioError.response!.data}');

        // Handle specific HTTP status codes
        String errorMessage = 'Failed to delete category';

        if (dioError.response!.statusCode == 403) {
          errorMessage =
              'You don\'t have permission to delete this category. Please check with administrator.';
        } else if (dioError.response!.statusCode == 404) {
          errorMessage = 'Category not found or already deleted.';
        } else if (dioError.response!.statusCode == 401) {
          errorMessage = 'Authentication required. Please login again.';
        } else if (dioError.response!.data is Map) {
          final errorData = dioError.response!.data as Map<String, dynamic>;
          errorMessage = (errorData['message'] ??
              errorData['error'] ??
              'Failed to delete category') as String;
        }

        return result.Result.failure(
          ApiException(errorMessage, dioError.response!.statusCode),
        );
      } else {
//         print('📂 [CATEGORY_API] 🌐 Network error during delete');
        return result.Result.failure(
          NetworkException('Network error during delete: ${dioError.message}'),
        );
      }
    } catch (e) {
//       print('📂 [CATEGORY_API] 🚨 UNEXPECTED ERROR during delete!');
//       print('📂 [CATEGORY_API] ❌ Error Type: ${e.runtimeType}');
//       print('📂 [CATEGORY_API] ❌ Error Message: $e');

      return result.Result.failure(
        ServerException('Unexpected error during delete: $e'),
      );
    }
  }
}

/// Provider for category API service
final categoryApiProvider = Provider<CategoryApiService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return CategoryApiService(apiClient);
});

/// Provider for active categories only (for dashboard and services)
final activeCategoriesProvider = FutureProvider<List<Category>>((ref) async {
//   print('📂 [ACTIVE_CATEGORIES] Fetching categories from API...');

  final service = ref.watch(categoryApiProvider);
  final result = await service.getCategories();

  return result.when(
    success: (categories) {
//       print('📂 [ACTIVE_CATEGORIES] API Success: ${categories.length} categories found');
//       for (var cat in categories) {
//         print('📂 [ACTIVE_CATEGORIES] Category: ID=${cat.id}, Name=${cat.name}, Active=${cat.isActive}');
//       }

      final activeCategories = categories.where((cat) => cat.isActive).toList();
      if (activeCategories.isNotEmpty) {
//         print('📂 [ACTIVE_CATEGORIES] Using ${activeCategories.length} active API categories');
        return activeCategories;
      } else {
//         print('📂 [ACTIVE_CATEGORIES] No active categories found, using static fallback');
        return _getStaticCategories();
      }
    },
    failure: (exception) {
//       print('📂 [ACTIVE_CATEGORIES] API Failed: $exception');
//       print('📂 [ACTIVE_CATEGORIES] Using static fallback categories');
      return _getStaticCategories();
    },
  );
});

/// Provider for admin categories by salon (for vendor dashboard)
final adminCategoriesProvider = FutureProvider.family<List<Category>, String>(
  (ref, salonId) async {
//     print('📂 [ADMIN_CATEGORIES] Fetching admin categories for salon: $salonId');

    final service = ref.watch(categoryApiProvider);
    final result = await service.getCategoriesBySalon(salonId);

    return result.when(
      success: (categories) {
//         print('📂 [ADMIN_CATEGORIES] API Success: ${categories.length} categories found');
        return categories;
      },
      failure: (exception) {
//         print('📂 [ADMIN_CATEGORIES] API Failed: $exception');
        // Return empty list on failure
        return [];
      },
    );
  },
);

/// Static fallback categories
List<Category> _getStaticCategories() {
  return [
    Category(
      id: 'Haircut', // Use name as ID to match what server expects
      name: 'Haircut',
      description: 'Professional hair cutting and styling services',
      subcategories: ['Men\'s Cut', 'Women\'s Cut', 'Kids Cut'],
      isActive: true,
      vendorId: 'VENDOR_001',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    Category(
      id: 'Spa & Massage',
      name: 'Spa & Massage',
      description: 'Relaxing spa and massage treatments',
      subcategories: ['Swedish Massage', 'Deep Tissue', 'Hot Stone'],
      isActive: true,
      vendorId: 'VENDOR_001',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    Category(
      id: 'Makeup',
      name: 'Makeup',
      description: 'Professional makeup and beauty services',
      subcategories: ['Bridal Makeup', 'Party Makeup', 'Natural Look'],
      isActive: true,
      vendorId: 'VENDOR_001',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    Category(
      id: 'Nails',
      name: 'Nails',
      description: 'Nail care and nail art services',
      subcategories: ['Manicure', 'Pedicure', 'Nail Art'],
      isActive: true,
      vendorId: 'VENDOR_001',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    Category(
      id: 'Skincare',
      name: 'Skincare',
      description: 'Professional skincare and facial treatments',
      subcategories: ['Facial', 'Anti-aging', 'Acne Treatment'],
      isActive: true,
      vendorId: 'VENDOR_001',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    Category(
      id: 'Eyebrows',
      name: 'Eyebrows',
      description: 'Eyebrow shaping and enhancement services',
      subcategories: ['Threading', 'Waxing', 'Tinting'],
      isActive: true,
      vendorId: 'VENDOR_001',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];
}

/// Provider for all subcategories from active categories
final allSubcategoriesProvider = FutureProvider<List<String>>((ref) async {
  final categories = await ref.watch(activeCategoriesProvider.future);

  List<String> allSubcategories = [];
  for (var category in categories) {
    allSubcategories.addAll(category.subcategories);
  }

  return allSubcategories.toSet().toList(); // Remove duplicates
});

/// Categories notifier
class CategoriesNotifier extends AsyncNotifier<List<Category>> {
  @override
  Future<List<Category>> build() async {
//     print('📂 [CATEGORIES_NOTIFIER] ========== NOTIFIER INIT ==========');
//     print('📂 [CATEGORIES_NOTIFIER] Initializing CategoriesNotifier...');
    return _fetchCategories();
  }

  Future<List<Category>> _fetchCategories() async {
//     print('📂 [CATEGORIES_NOTIFIER] Starting _fetchCategories');
//     print('📂 [CATEGORIES_NOTIFIER] Getting category API service...');

    final service = ref.read(categoryApiProvider);
//     print('📂 [CATEGORIES_NOTIFIER] Calling service.getCategories()...');

    final result = await service.getCategories();

//     print('📂 [CATEGORIES_NOTIFIER] Got result, processing...');

    return result.when(
      success: (categories) {
//         print('✅ [CATEGORIES_NOTIFIER] Successfully loaded ${categories.length} categories');
//         print('📂 [CATEGORIES_NOTIFIER] Category names: ${categories.map((c) => c.name).toList()}');
        return categories;
      },
      failure: (exception) {
//         print('❌ [CATEGORIES_NOTIFIER] Error loading categories: $exception');
//         print('❌ [CATEGORIES_NOTIFIER] Exception type: ${exception.runtimeType}');
//         print('❌ [CATEGORIES_NOTIFIER] Exception message: ${exception.message}');
        throw Exception(exception.message);
      },
    );
  }

  /// Refresh categories
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchCategories());
  }

  /// Create a new category
  Future<result.Result<Category>> createCategory(
      CategoryRequest request) async {
    final service = ref.read(categoryApiProvider);
    final createResult = await service.createCategory(request);

    // Refresh the categories list after successful creation
    if (createResult is result.Success) {
      await refresh();
    }

    return createResult;
  }

  /// Delete a category
  Future<result.Result<bool>> deleteCategory(String categoryId) async {
    final service = ref.read(categoryApiProvider);
    final deleteResult = await service.deleteCategory(categoryId);

    // Refresh the categories list after successful deletion
    if (deleteResult is result.Success) {
      await refresh();
    }

    return deleteResult;
  }
}

/// Provider for categories list
final categoriesProvider =
    AsyncNotifierProvider<CategoriesNotifier, List<Category>>(
  () => CategoriesNotifier(),
);
