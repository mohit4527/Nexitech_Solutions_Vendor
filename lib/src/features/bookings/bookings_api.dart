/// Booking model and API integration
library;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../core/result.dart' as result;
import '../../core/exceptions.dart';
import '../shops/shop_service.dart'; // Import for vendor salon ID

/// Booking model
class Booking {
  final String id;
  final String customerId;
  final String customerName;
  final String customerMobile;
  final String salonId;
  final List<String> serviceIds;
  final List<String> serviceNames;
  final String staffId;
  final String staffName;
  final String? staffMobile;
  final List<String>? staffSpecialties;
  final String? staffProfilePhoto;
  final DateTime bookingDate;
  final String timeSlot;
  final BookingStatus status;
  final double totalAmount;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  // 🏠 HOME SERVICE FIELDS
  final bool isHomeService; // Is this a home service booking?
  final String? homeServiceAddress; // Customer's home address
  final double? latitude; // Location coordinates
  final double? longitude;
  final double? travelDistance; // Distance in km
  final double? additionalCharges; // Extra charges for home service
  final DateTime? scheduledTime; // Specific scheduled time

  const Booking({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerMobile,
    required this.salonId,
    required this.serviceIds,
    required this.serviceNames,
    required this.staffId,
    required this.staffName,
    this.staffMobile,
    this.staffSpecialties,
    this.staffProfilePhoto,
    required this.bookingDate,
    required this.timeSlot,
    required this.status,
    required this.totalAmount,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    // Home service fields with defaults
    this.isHomeService = false,
    this.homeServiceAddress,
    this.latitude,
    this.longitude,
    this.travelDistance,
    this.additionalCharges,
    this.scheduledTime,
  });

  // Getters for backward compatibility
  String get customerPhone => customerMobile;
  String get customerEmail => ''; // Default empty for now
  String get serviceName =>
      serviceNames.isNotEmpty ? serviceNames.first : 'Service';
  String get appointmentDate => bookingDate.toIso8601String();
  String get appointmentTime => timeSlot;

  factory Booking.fromJson(Map<String, dynamic> json) {
    print('🐛 [BOOKING_DEBUG] Raw JSON: $json');
    print('🐛 [BOOKING_DEBUG] amount field: ${json['amount']}');
    print('🐛 [BOOKING_DEBUG] service field: ${json['service']}');

    // Extract service name from service object
    String extractedServiceName = '';
    List<String> extractedServiceNames = [];

    if (json['service'] != null && json['service'] is Map) {
      final serviceObj = json['service'] as Map<String, dynamic>;
      extractedServiceName = (serviceObj['title'] ?? '') as String;
      if (extractedServiceName.isNotEmpty) {
        extractedServiceNames = [extractedServiceName];
      }
      print('📋 [BOOKING_DEBUG] Extracted service name: $extractedServiceName');
      print('📋 [BOOKING_DEBUG] Service price: ${serviceObj['price']}');
    }

    return Booking(
      id: (json['_id'] ?? json['id'] ?? '') as String,
      customerId: (json['customerId'] ?? '') as String,
      customerName: (json['customerName'] ??
          json['customer']?['name'] ??
          'Unknown') as String,
      customerMobile: (json['customerMobile'] ??
          json['customer']?['mobile'] ??
          '') as String,
      salonId: (json['salonId'] ?? '') as String,
      serviceIds: List<String>.from(
          (json['serviceIds'] ?? <dynamic>[]) as List<dynamic>),
      serviceNames: extractedServiceNames.isNotEmpty
          ? extractedServiceNames
          : List<String>.from(
              (json['serviceNames'] ?? <dynamic>[]) as List<dynamic>),
      staffId: (json['staffId'] ?? json['staff']?['_id'] ?? '') as String,
      staffName: (json['staffName'] ?? json['staff']?['name'] ?? 'Unassigned')
          as String,
      staffMobile: json['staff']?['mobile']?.toString(),
      staffSpecialties: json['staff']?['specialties'] != null
          ? List<String>.from(json['staff']['specialties'] as List)
          : null,
      staffProfilePhoto: json['staff']?['profilePhoto']?.toString(),
      bookingDate: DateTime.parse((json['date'] ??
          json['bookingDate'] ??
          DateTime.now().toIso8601String()) as String),
      timeSlot: (json['timeSlot'] ?? '') as String,
      status: BookingStatus.fromString((json['status'] ?? 'pending') as String),
      totalAmount:
          ((json['amount'] ?? json['totalAmount'] ?? 0) as num).toDouble(),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(
          (json['createdAt'] ?? DateTime.now().toIso8601String()) as String),
      updatedAt: DateTime.parse(
          (json['updatedAt'] ?? DateTime.now().toIso8601String()) as String),
      // 🏠 Parse home service fields
      isHomeService: json['isHomeService'] == true,
      homeServiceAddress: json['homeServiceAddress']?.toString() ??
          json['customerAddress']?['address']?.toString() ??
          json['customerLocation']?['address']?.toString(),
      latitude: json['customerAddress']?['coordinates'] != null &&
              (json['customerAddress']['coordinates'] as List).length >= 2
          ? (json['customerAddress']['coordinates'][1] as num).toDouble()
          : (json['customerLocation']?['lat'] as num?)?.toDouble(),
      longitude: json['customerAddress']?['coordinates'] != null &&
              (json['customerAddress']['coordinates'] as List).length >= 2
          ? (json['customerAddress']['coordinates'][0] as num).toDouble()
          : (json['customerLocation']?['lng'] as num?)?.toDouble(),
      travelDistance: json['travelDistance'] != null
          ? (json['travelDistance'] as num).toDouble()
          : null,
      additionalCharges: json['additionalCharges'] != null
          ? (json['additionalCharges'] is Map
              ? ((json['additionalCharges']['travelCharge'] ?? 0) as num)
                      .toDouble() +
                  ((json['additionalCharges']['equipmentCharge'] ?? 0) as num)
                      .toDouble()
              : (json['additionalCharges'] as num).toDouble())
          : null,
      scheduledTime: json['scheduledTime'] != null
          ? DateTime.tryParse(json['scheduledTime'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'customerName': customerName,
      'customerMobile': customerMobile,
      'salonId': salonId,
      'serviceIds': serviceIds,
      'serviceNames': serviceNames,
      'staffId': staffId,
      'staffName': staffName,
      'bookingDate': bookingDate.toIso8601String(),
      'timeSlot': timeSlot,
      'status': status.value,
      'totalAmount': totalAmount,
      'notes': notes,
      // 🏠 Home service fields
      'isHomeService': isHomeService,
      if (homeServiceAddress != null) 'homeServiceAddress': homeServiceAddress,
      if (latitude != null && longitude != null)
        'customerLocation': {
          'lat': latitude,
          'lng': longitude,
          'address': homeServiceAddress,
        },
      if (travelDistance != null) 'travelDistance': travelDistance,
      if (additionalCharges != null) 'additionalCharges': additionalCharges,
      if (scheduledTime != null)
        'scheduledTime': scheduledTime!.toIso8601String(),
    };
  }
}

/// Booking status enum
enum BookingStatus {
  pending('pending'),
  confirmed('confirmed'),
  completed('completed'),
  cancelled('cancelled');

  const BookingStatus(this.value);
  final String value;

  static BookingStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return BookingStatus.pending;
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'completed':
        return BookingStatus.completed;
      case 'cancelled':
        return BookingStatus.cancelled;
      default:
        return BookingStatus.pending;
    }
  }

  String get displayName {
    switch (this) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }
}

/// Booking status update request
class BookingStatusUpdate {
  final BookingStatus status;

  const BookingStatusUpdate({required this.status});

  Map<String, dynamic> toJson() {
    return {
      'status': status.value,
    };
  }
}

/// Bookings API service
class BookingsApiService {
  final ApiClient _apiClient;

  BookingsApiService(this._apiClient);

  /// Get bookings with optional filters
  Future<result.Result<List<Booking>>> getBookings({
    BookingStatus? status,
    String? salonId, // Add salon ID filter
    int page = 1,
    int limit = 10,
  }) async {
    try {
      print('📅 [BOOKINGS_API] Fetching bookings for salonId: $salonId...');

      Map<String, dynamic> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (status != null) {
        queryParams['status'] = status.value;
      }

      // Add salon ID filter if provided
      if (salonId != null && salonId.isNotEmpty) {
        queryParams['salonId'] = salonId;
        print('🏪 [BOOKINGS_API] Filtering by salonId: $salonId');
      }

      final response = await _apiClient.get<dynamic>('/bookings',
          queryParameters: queryParams);

      print('📥 [BOOKINGS_API] Response status: ${response.statusCode}');
      print('📥 [BOOKINGS_API] Response data: ${response.data}');

      if (response.statusCode == 200) {
        List<dynamic> data;

        // Handle different response formats
        if (response.data is List) {
          // Direct array response
          data = response.data as List<dynamic>;
        } else if (response.data is Map) {
          // Wrapped response
          final responseMap = response.data as Map<String, dynamic>;
          final rawData =
              responseMap['bookings'] ?? responseMap['data'] ?? <dynamic>[];
          data = rawData is List ? rawData as List<dynamic> : <dynamic>[];
        } else {
          data = [];
        }

        final bookings = data
            .map((json) => Booking.fromJson(json as Map<String, dynamic>))
            .toList();

        print(
            '✅ [BOOKINGS_API] Found ${bookings.length} bookings for this vendor');
        return result.Result.success(bookings);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to fetch bookings: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      print('❌ [BOOKINGS_API] DioException: ${e.message}');
      print('❌ [BOOKINGS_API] Response data: ${e.response?.data}');

      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else {
        String errorMessage = 'Failed to fetch bookings';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      print('💥 [BOOKINGS_API] Unexpected error: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Fetch bookings (alias for getBookings for compatibility)
  Future<result.Result<List<Booking>>> fetchBookings({
    BookingStatus? status,
    String? salonId, // Add salon ID parameter
    int page = 1,
    int limit = 10,
  }) async {
    return await getBookings(
        status: status, salonId: salonId, page: page, limit: limit);
  }

  /// Update booking status
  Future<result.Result<Booking>> updateBookingStatus(
      String bookingId, BookingStatus status) async {
    try {
      print(
          '📅 [BOOKINGS_API] Updating booking status: $bookingId to ${status.value}');

      final request = BookingStatusUpdate(status: status);
      print('📅 [BOOKINGS_API] Request data: ${request.toJson()}');

      final response = await _apiClient
          .put<dynamic>('/bookings/$bookingId/status', data: request.toJson());

      print('📥 [BOOKINGS_API] Update response status: ${response.statusCode}');
      print('📥 [BOOKINGS_API] Update response data: ${response.data}');

      if (response.statusCode == 200) {
        final bookingData =
            response.data['booking'] ?? response.data['data'] ?? response.data;
        final booking = Booking.fromJson(bookingData as Map<String, dynamic>);

        print(
            '✅ [BOOKINGS_API] Booking status updated: ${booking.status.value}');
        return result.Result.success(booking);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to update booking status: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      print('❌ [BOOKINGS_API] Update DioException: ${e.message}');
      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else if (e.response?.statusCode == 404) {
        return result.Result.failure(
            const NotFoundException('Booking not found'));
      } else {
        String errorMessage = 'Failed to update booking status';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      print('💥 [BOOKINGS_API] Update unexpected error: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Assign staff to booking
  Future<result.Result<Booking>> assignStaff(
      String bookingId, String staffId) async {
    try {
      print(
          '👤 [BOOKINGS_API] Assigning staff $staffId to booking: $bookingId');

      final response = await _apiClient.put<dynamic>(
        '/bookings/$bookingId/assign-staff',
        data: {'staffId': staffId},
      );

      print(
          '📥 [BOOKINGS_API] Assign staff response status: ${response.statusCode}');
      print('📥 [BOOKINGS_API] Assign staff response data: ${response.data}');

      if (response.statusCode == 200) {
        final bookingData =
            response.data['booking'] ?? response.data['data'] ?? response.data;
        final booking = Booking.fromJson(bookingData as Map<String, dynamic>);

        print(
            '✅ [BOOKINGS_API] Staff assigned successfully: ${booking.staffName}');
        return result.Result.success(booking);
      } else {
        return result.Result.failure(
          ServerException('Failed to assign staff: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      print('❌ [BOOKINGS_API] Assign staff DioException: ${e.message}');
      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else if (e.response?.statusCode == 404) {
        return result.Result.failure(
            const NotFoundException('Booking or staff not found'));
      } else {
        String errorMessage = 'Failed to assign staff';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      print('💥 [BOOKINGS_API] Assign staff unexpected error: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }
}

/// Bookings provider
final bookingsApiServiceProvider = Provider<BookingsApiService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return BookingsApiService(apiClient);
});

/// Bookings notifier using AsyncNotifier
class BookingsNotifier extends AsyncNotifier<List<Booking>> {
  BookingsApiService get _bookingsApiService =>
      ref.read(bookingsApiServiceProvider);

  @override
  Future<List<Booking>> build() async {
    print('📅 Initializing BookingsNotifier...');
    return await _fetchBookings();
  }

  /// Internal method to fetch bookings
  Future<List<Booking>> _fetchBookings({BookingStatus? status}) async {
    print('📅 Fetching bookings with status: $status');

    // Get vendor's salon ID for filtering
    final shops = ref.read(shopsProvider);
    print(
        '🏪 BookingsNotifier: Shops state - ${shops.shops.length} shops found');

    // If no shops loaded, try to fetch them first
    if (shops.shops.isEmpty) {
      print('⚠️ BookingsNotifier: No shops in state, fetching shops first...');
      await ref.read(shopsProvider.notifier).fetchShops();
      final updatedShops = ref.read(shopsProvider);
      print(
          '🏪 BookingsNotifier: After fetch - ${updatedShops.shops.length} shops found');
    }

    final updatedShops = ref.read(shopsProvider);
    final vendorSalonId =
        updatedShops.shops.isNotEmpty ? updatedShops.shops.first.id : null;

    if (vendorSalonId == null || vendorSalonId.isEmpty) {
      print(
          '⚠️ BookingsNotifier: Still no shop found for vendor after fetching, returning empty list');
      return [];
    }

    print('🏪 BookingsNotifier: Fetching bookings for salonId: $vendorSalonId');

    final result = await _bookingsApiService.fetchBookings(
      status: status,
      salonId: vendorSalonId, // Filter by vendor's salon
    );

    return result.when(
      success: (bookings) {
        print(
            '📅 Successfully fetched ${bookings.length} bookings for this vendor');
        return bookings;
      },
      failure: (exception) {
        print('📅 Error fetching bookings: ${exception.message}');
        throw exception;
      },
    );
  }

  /// Refresh bookings list
  Future<void> refreshBookings({BookingStatus? status}) async {
    print('📅 Refreshing bookings...');
    state = const AsyncValue.loading();

    try {
      final bookings = await _fetchBookings(status: status);
      state = AsyncValue.data(bookings);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Assign staff to booking
  Future<bool> assignStaff(String bookingId, String staffId) async {
    print('👤 Assigning staff $staffId to booking: $bookingId');

    final result = await _bookingsApiService.assignStaff(bookingId, staffId);

    return result.when(
      success: (updatedBooking) {
        print('👤 Successfully assigned staff to booking');

        // Update the state with the modified booking
        state.whenData((currentBookings) {
          final updatedBookings = currentBookings.map((booking) {
            return booking.id == bookingId ? updatedBooking : booking;
          }).toList();
          state = AsyncValue.data(updatedBookings);
        });

        return true;
      },
      failure: (exception) {
        print('❌ Failed to assign staff: ${exception.message}');
        return false;
      },
    );
  }

  /// Update booking status
  Future<bool> updateBookingStatus(
      String bookingId, BookingStatus status) async {
    print('📅 Updating booking $bookingId to status: $status');

    final result =
        await _bookingsApiService.updateBookingStatus(bookingId, status);

    return result.when(
      success: (updatedBooking) {
        print('📅 Successfully updated booking status');

        // Update the state with the modified booking
        state.whenData((currentBookings) {
          final updatedBookings = currentBookings.map((booking) {
            return booking.id == bookingId ? updatedBooking : booking;
          }).toList();
          state = AsyncValue.data(updatedBookings);
        });

        return true;
      },
      failure: (exception) {
        print('📅 Error updating booking status: ${exception.message}');
        return false;
      },
    );
  }

  /// Filter bookings by status
  Future<void> filterByStatus(BookingStatus? status) async {
    await refreshBookings(status: status);
  }
}

/// Bookings provider
final bookingsProvider =
    AsyncNotifierProvider<BookingsNotifier, List<Booking>>(() {
  return BookingsNotifier();
});
