/// Staff model and API integration
library;

import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../core/result.dart' as result;
import '../../core/exceptions.dart';
import '../shops/shop_service.dart'; // Import for vendor salon ID

/// Staff member model
class StaffMember {
  final String id;
  final String name;
  final String mobile;
  final String email;
  final String salonId;
  final List<String> expertise;
  final int experience; // years
  final double salary; // monthly salary
  final String? profilePhotoUrl; // profile photo URL
  final int totalServices; // total services completed
  final double commissionPercentage; // commission rate
  final bool isActive;
  final bool isAvailable;
  final DateTime createdAt;
  final DateTime updatedAt;

  const StaffMember({
    required this.id,
    required this.name,
    required this.mobile,
    required this.email,
    required this.salonId,
    required this.expertise,
    required this.experience,
    required this.salary,
    this.profilePhotoUrl,
    this.totalServices = 0,
    this.commissionPercentage = 0.0,
    required this.isActive,
    this.isAvailable = true,
    required this.createdAt,
    required this.updatedAt,
  });

  // Getters for backward compatibility
  String get role => expertise.isNotEmpty ? expertise.first : 'Staff Member';
  String get phone => mobile;

  factory StaffMember.fromJson(Map<String, dynamic> json) {
    // Debug: Print all available fields to see what API returns
    print('🐛 [STAFF_DEBUG] Raw JSON keys: ${json.keys.toList()}');
    print('🐛 [STAFF_DEBUG] Profile photo fields:');
    print('  - profilePhoto: ${json['profilePhoto']}');
    print('  - profilePhotoUrl: ${json['profilePhotoUrl']}');
    print('  - profile_photo: ${json['profile_photo']}');
    print('  - image: ${json['image']}');
    print('  - photo: ${json['photo']}');
    print('  - specialties: ${json['specialties']}');
    print('  - expertise: ${json['expertise']}');

    return StaffMember(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      mobile: (json['mobile'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      salonId: (json['salonId'] ?? '').toString(),
      expertise: List<String>.from(
          (json['expertise'] ?? json['specialties'] ?? []) as List<dynamic>),
      experience: (json['experience'] as num?)?.toInt() ?? 0,
      salary: (json['salary'] as num?)?.toDouble() ?? 0.0,
      totalServices: (json['totalServices'] as num?)?.toInt() ?? 0,
      commissionPercentage:
          (json['commissionPercentage'] as num?)?.toDouble() ?? 0.0,
      profilePhotoUrl: _buildFullImageUrl(json['profilePhoto'] ??
          json['profilePhotoUrl'] ??
          json['profile_photo'] ??
          json['image'] ??
          json['photo']),
      isActive: json['isActive'] as bool? ?? true,
      isAvailable: json['isAvailable'] as bool? ?? true,
      createdAt: DateTime.parse(
          (json['createdAt'] ?? DateTime.now().toIso8601String()).toString()),
      updatedAt: DateTime.parse(
          (json['updatedAt'] ?? DateTime.now().toIso8601String()).toString()),
    );
  }

  /// Helper method to build full image URLs from relative paths
  static String? _buildFullImageUrl(dynamic imageValue) {
    if (imageValue == null || imageValue.toString().isEmpty) {
      print('📸 [STAFF_IMAGE] No image value provided');
      return null;
    }

    final imageStr = imageValue.toString();
    print('📸 [STAFF_IMAGE] Raw image value: $imageStr');

    // If already a full URL, return as is
    if (imageStr.startsWith('http://') || imageStr.startsWith('https://')) {
      print('📸 [STAFF_IMAGE] Already full URL: $imageStr');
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

    print('📸 [STAFF_IMAGE] Built full URL: $fullUrl');
    return fullUrl;
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'mobile': mobile,
      'email': email,
      'salonId': salonId,
      'expertise': expertise,
      'experience': experience,
      'salary': salary,
      'isActive': isActive,
    };
  }
}

/// Staff Service History model
class StaffServiceHistory {
  final String id;
  final String staffId;
  final String serviceName;
  final String customerName;
  final String? customerPhone;
  final double amount;
  final DateTime date;
  final String status;
  final String? notes;

  const StaffServiceHistory({
    required this.id,
    required this.staffId,
    required this.serviceName,
    required this.customerName,
    this.customerPhone,
    required this.amount,
    required this.date,
    required this.status,
    this.notes,
  });

  factory StaffServiceHistory.fromJson(Map<String, dynamic> json) {
    return StaffServiceHistory(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      staffId: (json['staffId'] ?? json['staff'] ?? '').toString(),
      serviceName: (json['serviceName'] ??
              json['service']?['title'] ??
              json['service']?['name'] ??
              'Unknown Service')
          .toString(),
      customerName: (json['customerName'] ??
              json['customer']?['name'] ??
              'Unknown Customer')
          .toString(),
      customerPhone: json['customerPhone']?.toString() ??
          json['customer']?['mobile']?.toString(),
      amount: ((json['amount'] ?? json['price'] ?? 0) as num).toDouble(),
      date: DateTime.parse((json['date'] ??
              json['createdAt'] ??
              DateTime.now().toIso8601String())
          .toString()),
      status: (json['status'] ?? 'completed').toString(),
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'staffId': staffId,
      'serviceName': serviceName,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'amount': amount,
      'date': date.toIso8601String(),
      'status': status,
      'notes': notes,
    };
  }
}

/// Staff request model
class StaffRequest {
  final String name;
  final String mobile;
  final String email;
  final String salonId;
  final List<String> expertise;
  final int experience;
  final double salary;
  final String? profilePhotoPath; // local file path for upload
  final bool isActive;
  final String joinDate; // Format: YYYY-MM-DD
  final int totalServices;
  final double commissionPercentage;
  final Map<String, String> workingHours; // {start: "09:00", end: "18:00"}

  const StaffRequest({
    required this.name,
    required this.mobile,
    required this.email,
    required this.salonId,
    required this.expertise,
    required this.experience,
    required this.salary,
    this.profilePhotoPath,
    this.isActive = true,
    required this.joinDate,
    required this.totalServices,
    required this.commissionPercentage,
    required this.workingHours,
  });

  Map<String, dynamic> toJson() {
    print('🔥 [VIP_DEBUG] ===== STAFF REQUEST DEBUG START =====');
    print('🔥 [VIP_DEBUG] Raw input data:');
    print('🔥 [VIP_DEBUG]   name: "$name" (${name.runtimeType})');
    print('🔥 [VIP_DEBUG]   mobile: "$mobile" (${mobile.runtimeType})');
    print('🔥 [VIP_DEBUG]   email: "$email" (${email.runtimeType})');
    print('🔥 [VIP_DEBUG]   salonId: "$salonId" (${salonId.runtimeType})');
    print('🔥 [VIP_DEBUG]   expertise: $expertise (${expertise.runtimeType})');
    print(
        '🔥 [VIP_DEBUG]   experience: $experience (${experience.runtimeType})');
    print('🔥 [VIP_DEBUG]   salary: $salary (${salary.runtimeType})');
    print('🔥 [VIP_DEBUG]   isActive: $isActive (${isActive.runtimeType})');

    final data = <String, dynamic>{
      'name': name,
      'mobile': mobile,
      'email': email, // Add missing email field
      'salonId': salonId,
      'specialties': expertise, // Updated field name to match API
      'experience': experience, // Add missing experience field
      'salary': salary, // Add missing salary field
      'isActive': isActive, // Add missing isActive field
      'joinDate': joinDate,
      'totalServices': totalServices,
      'commissionPercentage': commissionPercentage,
      'workingHours': workingHours,
    };

    print('🔥 [VIP_DEBUG] Final JSON object: $data');
    print('🔥 [VIP_DEBUG] JSON keys: ${data.keys.toList()}');
    print('🔥 [VIP_DEBUG] JSON size: ${data.length}');
    print('🔥 [VIP_DEBUG] ===== STAFF REQUEST DEBUG END =====');
    return data;
  }
}

/// Staff API service
class StaffApiService {
  final ApiClient _apiClient;

  StaffApiService(this._apiClient);

  /// Get all staff members
  Future<result.Result<List<StaffMember>>> getStaffMembers() async {
    try {
      print('👥 [STAFF_API] Fetching staff members...');

      final response = await _apiClient.get('/staff');

      print('📥 [STAFF_API] Response status: ${response.statusCode}');
      print('📥 [STAFF_API] Response data: ${response.data}');

      if (response.statusCode == 200) {
        List<dynamic> data;

        // Handle different response formats
        if (response.data is List) {
          // Direct array response
          data = response.data as List<dynamic>;
        } else if (response.data is Map) {
          // Wrapped response
          final responseMap = response.data as Map<String, dynamic>;
          final rawData = responseMap['staff'] ?? responseMap['data'] ?? [];
          data = rawData is List ? rawData as List<dynamic> : <dynamic>[];
        } else {
          data = [];
        }

        final staff = data
            .map((json) => StaffMember.fromJson(json as Map<String, dynamic>))
            .toList();

        print('✅ [STAFF_API] Found ${staff.length} staff members');
        return result.Result.success(staff);
      } else {
        return result.Result.failure(
          ServerException('Failed to fetch staff: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      print('❌ [STAFF_API] DioException: ${e.message}');
      print('❌ [STAFF_API] Response data: ${e.response?.data}');

      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else {
        String errorMessage = 'Failed to fetch staff';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      print('💥 [STAFF_API] Unexpected error: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Get staff members by salon
  Future<result.Result<List<StaffMember>>> getStaffBySalon(
      String salonId) async {
    try {
      print('👥 [STAFF_API] Fetching staff for salon: $salonId');

      final response = await _apiClient.get('/staff/salon/$salonId');

      print('📥 [STAFF_API] Response status: ${response.statusCode}');
      print('📥 [STAFF_API] Response data: ${response.data}');

      if (response.statusCode == 200) {
        List<dynamic> data;

        // Handle different response formats
        if (response.data is List) {
          // Direct array response
          data = response.data as List<dynamic>;
        } else if (response.data is Map) {
          // Wrapped response
          final responseMap = response.data as Map<String, dynamic>;
          final rawData = responseMap['staff'] ?? responseMap['data'] ?? [];
          data = rawData is List ? rawData as List<dynamic> : <dynamic>[];
        } else {
          data = [];
        }

        final staff = data
            .map((json) => StaffMember.fromJson(json as Map<String, dynamic>))
            .toList();

        print('✅ [STAFF_API] Found ${staff.length} staff members for salon');
        return result.Result.success(staff);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to fetch salon staff: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      print('❌ [STAFF_API] Salon DioException: ${e.message}');
      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else if (e.response?.statusCode == 404) {
        return result.Result.failure(
            const NotFoundException('Salon not found'));
      } else {
        String errorMessage = 'Failed to fetch salon staff';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      print('💥 [STAFF_API] Salon unexpected error: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Create new staff member
  Future<result.Result<StaffMember>> createStaffMember(
      StaffRequest request) async {
    try {
      print(
          '🔥 [STAFF_API] =================== CREATE STAFF START ===================');
      print('🔥 [STAFF_API] Creating staff member: ${request.name}');
      print('🔥 [STAFF_API] API Endpoint: POST /staff');
      print('🔥 [STAFF_API] Salary: ${request.salary}');
      print('🔥 [STAFF_API] Experience: ${request.experience} years');
      print('🔥 [STAFF_API] Email: ${request.email}');
      print('🔥 [STAFF_API] Profile photo: ${request.profilePhotoPath}');

      // Use FormData for file upload
      final formData = FormData();

      // Add all fields
      formData.fields.add(MapEntry('salonId', request.salonId));
      formData.fields.add(MapEntry('name', request.name));
      formData.fields.add(MapEntry('mobile', request.mobile));
      formData.fields.add(MapEntry('email', request.email));
      formData.fields
          .add(MapEntry('experience', request.experience.toString()));
      formData.fields.add(MapEntry('salary', request.salary.toString()));

      // Add specialties as multiple form fields (not JSON)
      for (final specialty in request.expertise) {
        formData.fields.add(MapEntry('specialties', specialty));
      }

      formData.fields.add(MapEntry('joinDate', request.joinDate));
      formData.fields
          .add(MapEntry('totalServices', request.totalServices.toString()));
      formData.fields.add(MapEntry(
          'commissionPercentage', request.commissionPercentage.toString()));
      formData.fields
          .add(MapEntry('workingHours', jsonEncode(request.workingHours)));

      // Add profile photo if provided
      print('📸 [STAFF_API] ============ PHOTO DEBUG START ============');
      print('📸 [STAFF_API] profilePhotoPath: ${request.profilePhotoPath}');
      print(
          '📸 [STAFF_API] profilePhotoPath is null: ${request.profilePhotoPath == null}');
      print(
          '📸 [STAFF_API] profilePhotoPath isEmpty: ${request.profilePhotoPath?.isEmpty}');

      if (request.profilePhotoPath != null &&
          request.profilePhotoPath!.isNotEmpty) {
        print('📸 [STAFF_API] Photo path exists, checking file...');
        final file = File(request.profilePhotoPath!);
        final exists = await file.exists();
        print('📸 [STAFF_API] File exists: $exists');
        print('📸 [STAFF_API] File path: ${request.profilePhotoPath}');

        if (exists) {
          final fileName = request.profilePhotoPath!.split('/').last;
          formData.files.add(MapEntry(
            'profilePhoto',
            await MultipartFile.fromFile(
              request.profilePhotoPath!,
              filename: fileName,
            ),
          ));
          print('📸 [STAFF_API] ✅ Profile photo added to FormData: $fileName');
        } else {
          print(
              '📸 [STAFF_API] ❌ Profile photo file not found: ${request.profilePhotoPath}');
        }
      } else {
        print(
            '📸 [STAFF_API] ⚠️ No profile photo path provided (null or empty)');
      }
      print('📸 [STAFF_API] ============ PHOTO DEBUG END ============');

      print(
          '🔥 [STAFF_API] FormData fields: ${formData.fields.map((e) => '${e.key}: ${e.value}').join(', ')}');
      print('🔥 [STAFF_API] FormData files: ${formData.files.length} file(s)');

      final response = await _apiClient.post('/staff', data: formData);

      print(
          '🔥 [VIP_API_DEBUG] =================== API RESPONSE START ===================');
      print('🔥 [VIP_API_DEBUG] Response status code: ${response.statusCode}');
      print('🔥 [VIP_API_DEBUG] Response headers: ${response.headers}');
      print(
          '🔥 [VIP_API_DEBUG] Response data type: ${response.data.runtimeType}');
      print('🔥 [VIP_API_DEBUG] Response data: ${response.data}');
      print(
          '🔥 [VIP_API_DEBUG] =================== API RESPONSE END ===================');

      if (response.statusCode == 201 || response.statusCode == 200) {
        dynamic staffData;

        if (response.data is Map) {
          final responseMap = response.data as Map<String, dynamic>;
          staffData =
              responseMap['staff'] ?? responseMap['data'] ?? response.data;
        } else {
          staffData = response.data;
        }

        final staff = StaffMember.fromJson(staffData as Map<String, dynamic>);

        print('✅ [STAFF_API] Staff member created: ${staff.name}');
        return result.Result.success(staff);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to create staff member: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      print(
          '🔥 [VIP_ERROR_DEBUG] =================== ERROR ANALYSIS START ===================');
      print('🔥 [VIP_ERROR_DEBUG] DioException occurred!');
      print('🔥 [VIP_ERROR_DEBUG] Error type: ${e.type}');
      print('🔥 [VIP_ERROR_DEBUG] Error message: ${e.message}');
      print('🔥 [VIP_ERROR_DEBUG] Request path: ${e.requestOptions.path}');
      print('🔥 [VIP_ERROR_DEBUG] Request method: ${e.requestOptions.method}');
      print('🔥 [VIP_ERROR_DEBUG] Request data: ${e.requestOptions.data}');
      print(
          '🔥 [VIP_ERROR_DEBUG] Request headers: ${e.requestOptions.headers}');
      print('🔥 [VIP_ERROR_DEBUG] Response status: ${e.response?.statusCode}');
      print('🔥 [VIP_ERROR_DEBUG] Response headers: ${e.response?.headers}');
      print('🔥 [VIP_ERROR_DEBUG] Response data: ${e.response?.data}');
      print('🔥 [VIP_ERROR_DEBUG] Stack trace: ${e.stackTrace}');
      print(
          '🔥 [VIP_ERROR_DEBUG] =================== ERROR ANALYSIS END ===================');

      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else {
        String errorMessage = 'Failed to create staff member';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e, stackTrace) {
      print(
          '🔥 [VIP_ERROR_DEBUG] =================== UNEXPECTED ERROR ===================');
      print('🔥 [VIP_ERROR_DEBUG] Unexpected error type: ${e.runtimeType}');
      print('🔥 [VIP_ERROR_DEBUG] Unexpected error: $e');
      print('🔥 [VIP_ERROR_DEBUG] Stack trace: $stackTrace');
      print(
          '🔥 [VIP_ERROR_DEBUG] =================== UNEXPECTED ERROR END ===================');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Update staff member
  Future<result.Result<StaffMember>> updateStaffMember(
      String staffId, StaffRequest request) async {
    try {
      print(
          '🔥 [STAFF_API] =================== UPDATE STAFF START ===================');
      print('🔥 [STAFF_API] Updating staff member ID: $staffId');
      print('🔥 [STAFF_API] API Endpoint: PUT /staff/$staffId');
      print('🔥 [STAFF_API] Salary: ${request.salary}');
      print('🔥 [STAFF_API] Profile photo: ${request.profilePhotoPath}');

      // Check if new photo is provided
      bool hasNewPhoto = false;
      if (request.profilePhotoPath != null &&
          request.profilePhotoPath!.isNotEmpty) {
        final file = File(request.profilePhotoPath!);
        hasNewPhoto = await file.exists();
      }

      dynamic requestData;

      if (hasNewPhoto) {
        // Use FormData if there's a new photo
        print('📸 [STAFF_API] New photo detected, using FormData');
        final formData = FormData();

        // Add all fields
        formData.fields.add(MapEntry('name', request.name));
        formData.fields.add(MapEntry('mobile', request.mobile));
        formData.fields.add(MapEntry('email', request.email));
        formData.fields
            .add(MapEntry('experience', request.experience.toString()));
        formData.fields.add(MapEntry('salary', request.salary.toString()));

        // Add specialties as multiple form fields
        for (final specialty in request.expertise) {
          formData.fields.add(MapEntry('specialties', specialty));
        }

        formData.fields
            .add(MapEntry('totalServices', request.totalServices.toString()));
        formData.fields.add(MapEntry(
            'commissionPercentage', request.commissionPercentage.toString()));

        // Add working hours
        if (request.workingHours.containsKey('start')) {
          formData.fields.add(
              MapEntry('workingHours[start]', request.workingHours['start']!));
        }
        if (request.workingHours.containsKey('end')) {
          formData.fields
              .add(MapEntry('workingHours[end]', request.workingHours['end']!));
        }

        // Add profile photo
        final fileName = request.profilePhotoPath!.split('/').last;
        formData.files.add(MapEntry(
          'profilePhoto',
          await MultipartFile.fromFile(
            request.profilePhotoPath!,
            filename: fileName,
          ),
        ));
        print('📸 [STAFF_API] ✅ Profile photo added to FormData: $fileName');

        requestData = formData;
      } else {
        // Use JSON if no new photo
        print('📸 [STAFF_API] No new photo, using JSON');
        requestData = {
          'name': request.name,
          'mobile': request.mobile,
          'email': request.email,
          'experience': request.experience,
          'salary': request.salary,
          'specialties': request.expertise,
          'totalServices': request.totalServices,
          'commissionPercentage': request.commissionPercentage,
          'workingHours': request.workingHours,
        };
        print('🔥 [STAFF_API] JSON data: $requestData');
      }

      final response =
          await _apiClient.put('/staff/$staffId', data: requestData);

      print(
          '🔥 [VIP_UPDATE_DEBUG] =================== UPDATE RESPONSE ===================');
      print('🔥 [VIP_UPDATE_DEBUG] Response status: ${response.statusCode}');
      print('🔥 [VIP_UPDATE_DEBUG] Response data: ${response.data}');
      print('🔥 [VIP_UPDATE_DEBUG] Response headers: ${response.headers}');

      if (response.statusCode == 200) {
        dynamic staffData;

        if (response.data is Map) {
          final responseMap = response.data as Map<String, dynamic>;
          staffData =
              responseMap['staff'] ?? responseMap['data'] ?? response.data;
        } else {
          staffData = response.data;
        }

        final staff = StaffMember.fromJson(staffData as Map<String, dynamic>);

        print('✅ [STAFF_API] Staff member updated: ${staff.name}');
        return result.Result.success(staff);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to update staff member: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      print('❌ [STAFF_API] Update DioException: ${e.message}');
      print('❌ [STAFF_API] Response data: ${e.response?.data}');
      print('❌ [STAFF_API] Response status: ${e.response?.statusCode}');
      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else if (e.response?.statusCode == 404) {
        return result.Result.failure(
            const NotFoundException('Staff member not found'));
      } else {
        String errorMessage = 'Failed to update staff member';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      print('💥 [STAFF_API] Update unexpected error: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Delete staff member - Enhanced with VIP debugging
  Future<result.Result<void>> deleteStaffMember(String staffId) async {
    try {
      print(
          '🔥 [VIP_DELETE_DEBUG] =================== DELETE API START ===================');
      print('🔥 [VIP_DELETE_DEBUG] Deleting staff member ID: $staffId');
      print('🔥 [VIP_DELETE_DEBUG] API Endpoint: DELETE /staff/$staffId');
      print(
          '🔥 [VIP_DELETE_DEBUG] Full URL: https://backend.fixsservices.com/api/staff/$staffId');
      print('🔥 [VIP_DELETE_DEBUG] Making DELETE request...');

      final response = await _apiClient.delete('/staff/$staffId');

      print(
          '🔥 [VIP_DELETE_DEBUG] =================== DELETE RESPONSE ===================');
      print('🔥 [VIP_DELETE_DEBUG] Response status: ${response.statusCode}');
      print('🔥 [VIP_DELETE_DEBUG] Response data: ${response.data}');
      print('🔥 [VIP_DELETE_DEBUG] Response headers: ${response.headers}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ [STAFF_API] Staff member deleted successfully');
        return result.Result.success(null);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to delete staff member: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      print('❌ [STAFF_API] Delete DioException: ${e.message}');
      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else if (e.response?.statusCode == 404) {
        return result.Result.failure(
            const NotFoundException('Staff member not found'));
      } else {
        String errorMessage = 'Failed to delete staff member';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      print('💥 [STAFF_API] Delete unexpected error: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Toggle staff availability (isActive field)
  Future<result.Result<StaffMember>> toggleStaffAvailability(
      String staffId, bool isActive) async {
    try {
      print(
          '🔥 [VIP_TOGGLE_DEBUG] =================== TOGGLE AVAILABILITY ===================');
      print('🔥 [VIP_TOGGLE_DEBUG] Staff ID: $staffId');
      print('🔥 [VIP_TOGGLE_DEBUG] New availability status: $isActive');
      print('🔥 [VIP_TOGGLE_DEBUG] API Endpoint: PUT /staff/$staffId');

      // Simple request with just availability change
      final toggleData = {'isActive': isActive};
      print('🔥 [VIP_TOGGLE_DEBUG] Toggle data: $toggleData');

      final response =
          await _apiClient.put('/staff/$staffId', data: toggleData);

      print(
          '🔥 [VIP_TOGGLE_DEBUG] =================== TOGGLE RESPONSE ===================');
      print('🔥 [VIP_TOGGLE_DEBUG] Response status: ${response.statusCode}');
      print('🔥 [VIP_TOGGLE_DEBUG] Response data: ${response.data}');

      if (response.statusCode == 200) {
        dynamic staffData;

        if (response.data is Map) {
          final responseMap = response.data as Map<String, dynamic>;
          staffData =
              responseMap['staff'] ?? responseMap['data'] ?? response.data;
        } else {
          staffData = response.data;
        }

        final staff = StaffMember.fromJson(staffData as Map<String, dynamic>);
        print(
            '✅ [STAFF_API] Staff availability updated: ${staff.name} -> $isActive');
        return result.Result.success(staff);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to update availability: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      print('❌ [STAFF_API] Toggle DioException: ${e.message}');
      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else {
        String errorMessage = 'Failed to update availability';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      print('💥 [STAFF_API] Toggle unexpected error: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }

  /// Get staff service history
  Future<result.Result<List<StaffServiceHistory>>> getStaffServices(
      String staffId) async {
    try {
      print('📋 [STAFF_API] Fetching services for staff: $staffId');

      final response = await _apiClient.get('/staff/$staffId/services');

      print('📥 [STAFF_API] Response status: ${response.statusCode}');
      print('📥 [STAFF_API] Response data: ${response.data}');

      if (response.statusCode == 200) {
        List<dynamic> data;

        // Handle different response formats
        if (response.data is List) {
          data = response.data as List<dynamic>;
        } else if (response.data is Map) {
          final responseMap = response.data as Map<String, dynamic>;
          final rawData = responseMap['services'] ??
              responseMap['data'] ??
              responseMap['bookings'] ??
              [];
          data = rawData is List ? rawData as List<dynamic> : <dynamic>[];
        } else {
          data = [];
        }

        final services = data
            .map((json) =>
                StaffServiceHistory.fromJson(json as Map<String, dynamic>))
            .toList();

        print('✅ [STAFF_API] Found ${services.length} services for staff');
        return result.Result.success(services);
      } else {
        return result.Result.failure(
          ServerException(
              'Failed to fetch staff services: ${response.statusMessage}'),
        );
      }
    } on DioException catch (e) {
      print('❌ [STAFF_API] Staff services DioException: ${e.message}');
      if (e.response?.statusCode == 401) {
        return result.Result.failure(const UnauthorizedException());
      } else if (e.response?.statusCode == 404) {
        return result.Result.failure(
            const NotFoundException('Staff not found'));
      } else {
        String errorMessage = 'Failed to fetch staff services';
        if (e.response?.data is Map) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              (data['message'] ?? data['error'] ?? errorMessage) as String;
        }
        return result.Result.failure(ServerException(errorMessage));
      }
    } catch (e) {
      print('💥 [STAFF_API] Staff services unexpected error: $e');
      return result.Result.failure(
        ServerException('Unexpected error occurred: $e'),
      );
    }
  }
}

/// Staff provider
final staffApiServiceProvider = Provider<StaffApiService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return StaffApiService(apiClient);
});

/// Staff notifier using AsyncNotifier
class StaffNotifier extends AsyncNotifier<List<StaffMember>> {
  StaffApiService get _staffApiService => ref.read(staffApiServiceProvider);

  @override
  Future<List<StaffMember>> build() async {
    print('👥 Initializing StaffNotifier...');
    return await _fetchStaff();
  }

  /// Internal method to fetch staff
  Future<List<StaffMember>> _fetchStaff({String? salonId}) async {
    // Get vendor's salon ID if not provided
    // Use ref.watch to listen to shops state changes
    final shops = ref.watch(shopsProvider);
    print('👥 StaffNotifier: Shops state - ${shops.shops.length} shops found');

    final effectiveSalonId =
        salonId ?? (shops.shops.isNotEmpty ? shops.shops.first.id : null);

    if (effectiveSalonId == null || effectiveSalonId.isEmpty) {
      print('⚠️ StaffNotifier: No shop found for vendor, returning empty list');
      print(
          'ℹ️ StaffNotifier: Make sure shops are loaded before accessing staff');
      return [];
    }

    print('👥 Fetching staff for vendor salon: $effectiveSalonId');

    final result = await _staffApiService.getStaffBySalon(effectiveSalonId);

    return result.when(
      success: (staff) {
        print(
            '👥 Successfully fetched ${staff.length} staff members for this vendor');
        return staff;
      },
      failure: (exception) {
        print('👥 Error fetching staff: ${exception.message}');
        throw exception;
      },
    );
  }

  /// Refresh staff list
  Future<void> refreshStaff({String? salonId}) async {
    print('👥 Refreshing staff...');
    state = const AsyncValue.loading();

    try {
      final staff = await _fetchStaff(salonId: salonId);
      state = AsyncValue.data(staff);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Create new staff member with VIP debugging
  Future<bool> createStaffMember(StaffRequest request) async {
    try {
      print(
          '🔥 [VIP_PROVIDER_DEBUG] =================== PROVIDER START ===================');
      print(
          '🔥 [VIP_PROVIDER_DEBUG] StaffNotifier: Starting staff creation process...');
      print(
          '🔥 [VIP_PROVIDER_DEBUG] Request object type: ${request.runtimeType}');
      print('🔥 [VIP_PROVIDER_DEBUG] Request details:');
      print(
          '🔥 [VIP_PROVIDER_DEBUG]   📝 Name: "${request.name}" (${request.name.runtimeType})');
      print(
          '🔥 [VIP_PROVIDER_DEBUG]   📧 Email: "${request.email}" (${request.email.runtimeType})');
      print(
          '🔥 [VIP_PROVIDER_DEBUG]   📱 Mobile: "${request.mobile}" (${request.mobile.runtimeType})');
      print(
          '🔥 [VIP_PROVIDER_DEBUG]   🏢 Salon ID: "${request.salonId}" (${request.salonId.runtimeType})');
      print(
          '🔥 [VIP_PROVIDER_DEBUG]   💼 Expertise: ${request.expertise} (${request.expertise.runtimeType})');
      print(
          '🔥 [VIP_PROVIDER_DEBUG]   📅 Experience: ${request.experience} (${request.experience.runtimeType})');
      print(
          '🔥 [VIP_PROVIDER_DEBUG]   ✅ Active: ${request.isActive} (${request.isActive.runtimeType})');
      print('🔥 [VIP_PROVIDER_DEBUG] Calling API service...');

      final result = await _staffApiService.createStaffMember(request);
      print('🔥 [VIP_PROVIDER_DEBUG] API service call completed!');

      return result.when(
        success: (newStaff) {
          print(
              '🔥 [VIP_PROVIDER_DEBUG] =================== SUCCESS ===================');
          print('🔥 [VIP_PROVIDER_DEBUG] ✅ SUCCESS - Staff member created!');
          print(
              '🔥 [VIP_PROVIDER_DEBUG] ✅ New staff object type: ${newStaff.runtimeType}');
          print('🔥 [VIP_PROVIDER_DEBUG] ✅ New staff ID: ${newStaff.id}');
          print('🔥 [VIP_PROVIDER_DEBUG] ✅ New staff name: ${newStaff.name}');
          print('🔥 [VIP_PROVIDER_DEBUG] ✅ New staff email: ${newStaff.email}');
          print(
              '🔥 [VIP_PROVIDER_DEBUG] ✅ New staff mobile: ${newStaff.mobile}');
          print(
              '🔥 [VIP_PROVIDER_DEBUG] ✅ New staff salon ID: ${newStaff.salonId}');

          // Update the state with the new staff member
          state.whenData((currentStaff) {
            final updatedStaff = [...currentStaff, newStaff];
            print(
                '🔥 [VIP_PROVIDER_DEBUG] ✅ Updated staff list - Total count: ${updatedStaff.length}');
            state = AsyncValue.data(updatedStaff);
          });

          // Also refresh the entire list to ensure consistency
          print('🔥 [VIP_PROVIDER_DEBUG] 🔄 Refreshing staff list...');
          ref.invalidateSelf();
          print(
              '🔥 [VIP_PROVIDER_DEBUG] =================== SUCCESS END ===================');

          return true;
        },
        failure: (exception) {
          print(
              '🔥 [VIP_PROVIDER_DEBUG] =================== FAILURE ===================');
          print(
              '🔥 [VIP_PROVIDER_DEBUG] ❌ ERROR - Failed to create staff member');
          print(
              '🔥 [VIP_PROVIDER_DEBUG] ❌ Exception type: ${exception.runtimeType}');
          print(
              '🔥 [VIP_PROVIDER_DEBUG] ❌ Error message: ${exception.message}');
          if (exception is ApiException && exception.statusCode != null) {
            print(
                '🔥 [VIP_PROVIDER_DEBUG] ❌ Status code: ${exception.statusCode}');
          }
          print('🔥 [VIP_PROVIDER_DEBUG] ❌ Full exception: $exception');
          print(
              '🔥 [VIP_PROVIDER_DEBUG] ❌ Exception toString: ${exception.toString()}');

          // Set error state
          state = AsyncError(exception, StackTrace.current);
          print(
              '🔥 [VIP_PROVIDER_DEBUG] =================== FAILURE END ===================');

          return false;
        },
      );
    } catch (unexpectedError, stackTrace) {
      print(
          '🔥 [VIP_PROVIDER_DEBUG] =================== UNEXPECTED ERROR ===================');
      print(
          '🔥 [VIP_PROVIDER_DEBUG] ❌ UNEXPECTED ERROR type: ${unexpectedError.runtimeType}');
      print('🔥 [VIP_PROVIDER_DEBUG] ❌ UNEXPECTED ERROR: $unexpectedError');
      print('🔥 [VIP_PROVIDER_DEBUG] ❌ StackTrace: $stackTrace');
      print(
          '🔥 [VIP_PROVIDER_DEBUG] =================== UNEXPECTED ERROR END ===================');

      state = AsyncError(unexpectedError, stackTrace);
      return false;
    }
  }

  /// Update staff member with VIP debugging
  Future<bool> updateStaffMember(String staffId, StaffRequest request) async {
    try {
      print(
          '🔥 [VIP_PROVIDER_UPDATE] =================== UPDATE START ===================');
      print('🔥 [VIP_PROVIDER_UPDATE] Staff ID: $staffId');
      print('🔥 [VIP_PROVIDER_UPDATE] Update data: ${request.toJson()}');
      print('🔥 [VIP_PROVIDER_UPDATE] Calling API service...');

      final result = await _staffApiService.updateStaffMember(staffId, request);
      print('🔥 [VIP_PROVIDER_UPDATE] API service call completed!');

      return result.when(
        success: (updatedStaff) {
          print('🔥 [VIP_PROVIDER_UPDATE] ✅ SUCCESS - Staff updated!');
          print(
              '🔥 [VIP_PROVIDER_UPDATE] ✅ Updated staff: ${updatedStaff.name}');
          print(
              '🔥 [VIP_PROVIDER_UPDATE] ✅ Updated staff ID: ${updatedStaff.id}');

          // Update the state with the modified staff member
          state.whenData((currentStaff) {
            final updatedStaffList = currentStaff.map((staff) {
              return staff.id == staffId ? updatedStaff : staff;
            }).toList();
            print(
                '🔥 [VIP_PROVIDER_UPDATE] ✅ State updated - Total staff: ${updatedStaffList.length}');
            state = AsyncValue.data(updatedStaffList);
          });

          print(
              '🔥 [VIP_PROVIDER_UPDATE] =================== UPDATE SUCCESS END ===================');
          return true;
        },
        failure: (exception) {
          print(
              '🔥 [VIP_PROVIDER_UPDATE] =================== UPDATE FAILURE ===================');
          print('🔥 [VIP_PROVIDER_UPDATE] ❌ Error updating staff member');
          print(
              '🔥 [VIP_PROVIDER_UPDATE] ❌ Exception type: ${exception.runtimeType}');
          print(
              '🔥 [VIP_PROVIDER_UPDATE] ❌ Error message: ${exception.message}');
          print(
              '🔥 [VIP_PROVIDER_UPDATE] =================== UPDATE FAILURE END ===================');
          return false;
        },
      );
    } catch (unexpectedError, stackTrace) {
      print(
          '🔥 [VIP_PROVIDER_UPDATE] =================== UNEXPECTED ERROR ===================');
      print('🔥 [VIP_PROVIDER_UPDATE] ❌ UNEXPECTED ERROR: $unexpectedError');
      print('🔥 [VIP_PROVIDER_UPDATE] ❌ StackTrace: $stackTrace');
      print(
          '🔥 [VIP_PROVIDER_UPDATE] =================== UNEXPECTED ERROR END ===================');
      return false;
    }
  }

  /// Delete staff member with VIP debugging
  Future<bool> deleteStaffMember(String staffId) async {
    try {
      print(
          '🔥 [VIP_PROVIDER_DELETE] =================== DELETE START ===================');
      print('🔥 [VIP_PROVIDER_DELETE] Staff ID to delete: $staffId');
      print('🔥 [VIP_PROVIDER_DELETE] Calling API service...');

      final result = await _staffApiService.deleteStaffMember(staffId);
      print('🔥 [VIP_PROVIDER_DELETE] API service call completed!');

      return result.when(
        success: (_) {
          print('🔥 [VIP_PROVIDER_DELETE] ✅ SUCCESS - Staff deleted!');
          print('🔥 [VIP_PROVIDER_DELETE] ✅ Deleted staff ID: $staffId');

          // Update the state by removing the deleted staff member
          state.whenData((currentStaff) {
            final updatedStaff =
                currentStaff.where((staff) => staff.id != staffId).toList();
            print(
                '🔥 [VIP_PROVIDER_DELETE] ✅ State updated - Remaining staff: ${updatedStaff.length}');
            state = AsyncValue.data(updatedStaff);
          });

          print(
              '🔥 [VIP_PROVIDER_DELETE] =================== DELETE SUCCESS END ===================');
          return true;
        },
        failure: (exception) {
          print(
              '🔥 [VIP_PROVIDER_DELETE] =================== DELETE FAILURE ===================');
          print('🔥 [VIP_PROVIDER_DELETE] ❌ Error deleting staff member');
          print(
              '🔥 [VIP_PROVIDER_DELETE] ❌ Exception type: ${exception.runtimeType}');
          print(
              '🔥 [VIP_PROVIDER_DELETE] ❌ Error message: ${exception.message}');
          print(
              '🔥 [VIP_PROVIDER_DELETE] =================== DELETE FAILURE END ===================');
          return false;
        },
      );
    } catch (unexpectedError, stackTrace) {
      print(
          '🔥 [VIP_PROVIDER_DELETE] =================== UNEXPECTED ERROR ===================');
      print('🔥 [VIP_PROVIDER_DELETE] ❌ UNEXPECTED ERROR: $unexpectedError');
      print('🔥 [VIP_PROVIDER_DELETE] ❌ StackTrace: $stackTrace');
      print(
          '🔥 [VIP_PROVIDER_DELETE] =================== UNEXPECTED ERROR END ===================');
      return false;
    }
  }

  /// Alias for deleteStaffMember (for compatibility)
  Future<bool> deleteStaff(String staffId) async {
    return await deleteStaffMember(staffId);
  }

  /// Fetch staff by salon
  Future<void> fetchStaffBySalon(String salonId) async {
    state = const AsyncValue.loading();
    try {
      final staff = await _fetchStaff(salonId: salonId);
      state = AsyncValue.data(staff);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Toggle staff availability with VIP debugging
  Future<bool> toggleStaffAvailability(String staffId, bool isActive) async {
    try {
      print(
          '🔥 [VIP_PROVIDER_TOGGLE] =================== TOGGLE START ===================');
      print('🔥 [VIP_PROVIDER_TOGGLE] Staff ID: $staffId');
      print('🔥 [VIP_PROVIDER_TOGGLE] New availability: $isActive');
      print('🔥 [VIP_PROVIDER_TOGGLE] Calling API service...');

      final result =
          await _staffApiService.toggleStaffAvailability(staffId, isActive);
      print('🔥 [VIP_PROVIDER_TOGGLE] API service call completed!');

      return result.when(
        success: (updatedStaff) {
          print('🔥 [VIP_PROVIDER_TOGGLE] ✅ SUCCESS - Availability toggled!');
          print('🔥 [VIP_PROVIDER_TOGGLE] ✅ Staff: ${updatedStaff.name}');
          print(
              '🔥 [VIP_PROVIDER_TOGGLE] ✅ New status: ${updatedStaff.isActive}');

          // Update the state with the modified staff member
          state.whenData((currentStaff) {
            final updatedStaffList = currentStaff.map((staff) {
              return staff.id == staffId ? updatedStaff : staff;
            }).toList();
            print(
                '🔥 [VIP_PROVIDER_TOGGLE] ✅ State updated - Total staff: ${updatedStaffList.length}');
            state = AsyncValue.data(updatedStaffList);
          });

          print(
              '🔥 [VIP_PROVIDER_TOGGLE] =================== TOGGLE SUCCESS END ===================');
          return true;
        },
        failure: (exception) {
          print(
              '🔥 [VIP_PROVIDER_TOGGLE] =================== TOGGLE FAILURE ===================');
          print('🔥 [VIP_PROVIDER_TOGGLE] ❌ Error toggling availability');
          print(
              '🔥 [VIP_PROVIDER_TOGGLE] ❌ Exception type: ${exception.runtimeType}');
          print(
              '🔥 [VIP_PROVIDER_TOGGLE] ❌ Error message: ${exception.message}');
          print(
              '🔥 [VIP_PROVIDER_TOGGLE] =================== TOGGLE FAILURE END ===================');
          return false;
        },
      );
    } catch (unexpectedError, stackTrace) {
      print(
          '🔥 [VIP_PROVIDER_TOGGLE] =================== UNEXPECTED ERROR ===================');
      print('🔥 [VIP_PROVIDER_TOGGLE] ❌ UNEXPECTED ERROR: $unexpectedError');
      print('🔥 [VIP_PROVIDER_TOGGLE] ❌ StackTrace: $stackTrace');
      print(
          '🔥 [VIP_PROVIDER_TOGGLE] =================== UNEXPECTED ERROR END ===================');
      return false;
    }
  }
}

/// Staff provider
final staffProvider =
    AsyncNotifierProvider<StaffNotifier, List<StaffMember>>(() {
  return StaffNotifier();
});
