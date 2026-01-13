/// Shop/Salon API service for fetching and managing vendor shops
library;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../core/result.dart' as result;
import '../../core/exceptions.dart';
import '../auth/auth_providers.dart';

/// Shop model representing a salon/shop
class Shop {
  final String id;
  final String name;
  final String address;
  final String phone;
  final String email;
  final String description;
  final List<String> amenities;
  final List<String> images;
  final List<double>? coordinates;
  final String startTime;
  final String endTime;
  final bool homeServiceAvailable;
  final String? gender; // New: Gender field
  final String? ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Shop({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.email,
    required this.description,
    required this.amenities,
    required this.images,
    this.coordinates,
    required this.startTime,
    required this.endTime,
    required this.homeServiceAvailable,
    this.gender,
    this.ownerId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      phone: json['owner'] is Map
          ? (json['owner']?['mobile'] ?? '').toString()
          : (json['phone'] ?? '').toString(),
      email: json['owner'] is Map
          ? (json['owner']?['email'] ?? '').toString()
          : (json['email'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      amenities: List<String>.from(
          (json['amenities'] as List?)?.map((x) => x.toString()) ?? []),
      images: List<String>.from(
          (json['photos'] as List?)?.map((x) => x.toString()) ??
              (json['images'] as List?)?.map((x) => x.toString()) ??
              []),
      coordinates: _parseCoordinates(json),
      startTime: (json['workingHours']?['start'] ?? '09:00').toString(),
      endTime: (json['workingHours']?['end'] ?? '21:00').toString(),
      homeServiceAvailable: (json['homeServiceAvailable'] ?? false) == true,
      gender: (json['gender'] ?? '').toString(),
      ownerId: json['owner'] is Map
          ? (json['owner']?['_id'] ?? json['owner']?['id'] ?? '').toString()
          : null,
      createdAt: DateTime.parse(
          (json['createdAt'] ?? DateTime.now().toIso8601String()).toString()),
      updatedAt: DateTime.parse((json['updatedAt'] ??
              json['createdAt'] ??
              DateTime.now().toIso8601String())
          .toString()),
    );
  }

  static List<double>? _parseCoordinates(Map<String, dynamic> json) {
    try {
      if (json['location']?['coordinates'] != null) {
        final coords = json['location']['coordinates'] as List;
        return coords.map((x) => (x as num).toDouble()).toList();
      }
      if (json['coordinates'] != null) {
        final coords = json['coordinates'] as List;
        return coords.map((x) => (x as num).toDouble()).toList();
      }
      return null;
    } catch (e) {
      print('❌ [SHOP] Error parsing coordinates: $e');
      return null;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'email': email,
      'description': description,
      'amenities': amenities,
      'images': images,
      'coordinates': coordinates,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

/// Shop service for API calls
class ShopService {
  final ApiClient _apiClient;

  ShopService(this._apiClient);

  /// Get all shops/salons for the authenticated vendor
  Future<result.Result<List<Shop>>> getShops() async {
    try {
      print('🏪 [SHOP_SERVICE] Fetching vendor shops...');

      final response = await _apiClient.get('/salons');

      print('📥 [SHOP_SERVICE] Response status: ${response.statusCode}');
      print('📥 [SHOP_SERVICE] Response data: ${response.data}');

      if (response.statusCode == 200) {
        // API returns {"salons": [...]} format
        final responseData = response.data as Map<String, dynamic>;
        final rawData =
            responseData['salons'] ?? responseData['data'] ?? responseData;
        final List<dynamic> data =
            rawData is List ? rawData as List<dynamic> : <dynamic>[];
        final shops = data
            .map((json) => Shop.fromJson(json as Map<String, dynamic>))
            .toList();

        print('✅ [SHOP_SERVICE] Found ${shops.length} shops');
        return result.Result.success(shops);
      } else {
        return result.Result.failure(
          ServerException('Failed to fetch shops: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      print('❌ [SHOP_SERVICE] DioException: ${e.message}');
      print('❌ [SHOP_SERVICE] Response data: ${e.response?.data}');

      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else if (e.response?.statusCode == 404) {
        // No shops found - return empty list
        print('ℹ️ [SHOP_SERVICE] No shops found');
        return result.Result.success([]);
      } else {
        String errorMessage = 'Failed to fetch shops';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      print('💥 [SHOP_SERVICE] Unexpected error: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Get single shop details by ID
  Future<result.Result<Shop>> getShopById(String shopId) async {
    try {
      print('🏪 [SHOP_SERVICE] Fetching shop details for: $shopId');

      final response = await _apiClient.get('/salons/$shopId');

      print(
          '📥 [SHOP_SERVICE] Shop detail response status: ${response.statusCode}');
      print('📥 [SHOP_SERVICE] Shop detail response data: ${response.data}');

      if (response.statusCode == 200) {
        // API returns {"message": "...", "salon": {...}} format
        final responseData = response.data as Map<String, dynamic>;
        final shopData =
            responseData['salon'] ?? responseData['data'] ?? responseData;
        final shop = Shop.fromJson(shopData as Map<String, dynamic>);

        print('✅ [SHOP_SERVICE] Shop details fetched: ${shop.name}');
        return result.Result.success(shop);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to fetch shop details: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      print('❌ [SHOP_SERVICE] DioException: ${e.message}');

      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else if (e.response?.statusCode == 404) {
        return result.Result.failure(const NotFoundException('Shop not found'));
      } else {
        String errorMessage = 'Failed to fetch shop details';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      print('💥 [SHOP_SERVICE] Unexpected error: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Update shop details
  Future<result.Result<Shop>> updateShop(
      String shopId, Map<String, dynamic> updateData) async {
    try {
      print('🔄 [SHOP_SERVICE] Updating shop: $shopId');
      print('🔄 [SHOP_SERVICE] Update data: $updateData');
      print(
          '🏠 [SHOP_SERVICE] Home service value: ${updateData['homeServiceAvailable']} (${updateData['homeServiceAvailable'].runtimeType})');

      // Create FormData for multipart request
      final formData = FormData();

      // Add text fields with proper JSON encoding for complex types
      updateData.forEach((key, value) {
        if (value != null && key != 'photos' && key != 'kycDocs') {
          if (key == 'workingHours') {
            // Convert workingHours object to JSON string
            formData.fields.add(MapEntry(
                key, '{"start":"${value['start']}","end":"${value['end']}"}'));
          } else if (key == 'amenities' && value is List) {
            // Convert amenities list to JSON string
            final amenitiesJson = value.map((e) => '"$e"').join(',');
            formData.fields.add(MapEntry(key, '[$amenitiesJson]'));
          } else if (key == 'coordinates' && value is List) {
            // Convert coordinates list to JSON string
            formData.fields.add(MapEntry(key, '[${value.join(',')}]'));
          } else if (key == 'homeServiceAvailable') {
            // Explicitly handle boolean to ensure correct API format
            formData.fields.add(MapEntry(key, value.toString().toLowerCase()));
          } else {
            formData.fields.add(MapEntry(key, value.toString()));
          }
        }
      });

      print('📤 [SHOP_SERVICE] FormData fields being sent:');
      for (var field in formData.fields) {
        print('   ${field.key}: ${field.value}');
      }

      final response = await _apiClient.put('/salons/$shopId', data: formData);

      print('📥 [SHOP_SERVICE] Update response status: ${response.statusCode}');
      print('📥 [SHOP_SERVICE] Update response data: ${response.data}');

      if (response.statusCode == 200) {
        final responseData = response.data as Map<String, dynamic>;
        final shopData =
            responseData['salon'] ?? responseData['data'] ?? responseData;
        final shop = Shop.fromJson(shopData as Map<String, dynamic>);

        print('✅ [SHOP_SERVICE] Shop updated successfully: ${shop.name}');
        return result.Result.success(shop);
      } else {
        return result.Result.failure(
          ServerException('Failed to update shop: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      print('❌ [SHOP_SERVICE] Update DioException: ${e.message}');

      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else if (e.response?.statusCode == 404) {
        return result.Result.failure(const NotFoundException('Shop not found'));
      } else {
        String errorMessage = 'Failed to update shop';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      print('💥 [SHOP_SERVICE] Update unexpected error: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Delete shop
  Future<result.Result<bool>> deleteShop(String shopId) async {
    try {
      print('🗑️ [SHOP_SERVICE] Deleting shop: $shopId');

      final response = await _apiClient.delete('/salons/$shopId');

      print('📥 [SHOP_SERVICE] Delete response status: ${response.statusCode}');
      print('📥 [SHOP_SERVICE] Delete response data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ [SHOP_SERVICE] Shop deleted successfully');
        return result.Result.success(true);
      } else {
        return result.Result.failure(
          ServerException('Failed to delete shop: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      print('❌ [SHOP_SERVICE] Delete DioException: ${e.message}');

      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else if (e.response?.statusCode == 404) {
        return result.Result.failure(const NotFoundException('Shop not found'));
      } else {
        String errorMessage = 'Failed to delete shop';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      print('💥 [SHOP_SERVICE] Delete unexpected error: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }
}

/// Shop service provider
final shopServiceProvider = Provider<ShopService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ShopService(apiClient);
});

/// State for shops list
class ShopsState {
  final List<Shop> shops;
  final bool isLoading;
  final String? errorMessage;

  const ShopsState({
    this.shops = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  ShopsState copyWith({
    List<Shop>? shops,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ShopsState(
      shops: shops ?? this.shops,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

/// Shops notifier for state management
class ShopsNotifier extends StateNotifier<ShopsState> {
  final ShopService _shopService;
  final Ref _ref;

  ShopsNotifier(this._shopService, this._ref) : super(const ShopsState());

  /// Fetch all shops for the vendor
  Future<void> fetchShops() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final shopResult = await _shopService.getShops();

    shopResult.when(
      success: (shops) {
        // CRITICAL FIX: Filter shops by logged-in vendor's ID
        // Backend is returning all salons, we need to filter client-side
        final authState = _ref.read(authStateProvider);
        final currentVendorId = authState.user?.id;

        print('🔍 [SHOP_FILTER] Total shops from API: ${shops.length}');
        print('🔍 [SHOP_FILTER] Current vendor ID: $currentVendorId');

        List<Shop> filteredShops = shops;
        if (currentVendorId != null && currentVendorId.isNotEmpty) {
          filteredShops = shops.where((shop) {
            final isOwner = shop.ownerId == currentVendorId;
            print(
                '   🏪 Shop: ${shop.name}, Owner ID: ${shop.ownerId}, Is Owner: $isOwner');
            return isOwner;
          }).toList();

          print(
              '✅ [SHOP_FILTER] Filtered to ${filteredShops.length} shops owned by this vendor');
        } else {
          print('⚠️ [SHOP_FILTER] No vendor ID found, returning all shops');
        }

        state = state.copyWith(
          shops: filteredShops,
          isLoading: false,
        );
      },
      failure: (exception) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: exception.message,
        );
      },
    );
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  /// Refresh shops list
  Future<void> refreshShops() async {
    await fetchShops();
  }
}

/// Shops provider
final shopsProvider = StateNotifierProvider<ShopsNotifier, ShopsState>((ref) {
  final shopService = ref.watch(shopServiceProvider);
  return ShopsNotifier(shopService, ref);
});
