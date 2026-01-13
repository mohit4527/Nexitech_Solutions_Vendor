import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_model.freezed.dart';  // ← Must be SINGULAR to match filename
part 'auth_model.g.dart';         // ← Must be SINGULAR to match filename

// ... rest of your code stays the same

// ============================================================================
// Enums
// ============================================================================

enum AuthStatus {
  loading,
  authenticated,
  unauthenticated,
  error,
}

enum KycStatus {
  pending,
  approved,
  rejected,
  expired,
}

// ============================================================================
// Auth State Model
// ============================================================================

@freezed
class AuthState with _$AuthState {
  const factory AuthState({
    User? user,
    String? accessToken,
    String? refreshToken,
    @Default(AuthStatus.unauthenticated) AuthStatus status,
    String? errorMessage,
    @Default(false) bool isLoading,
  }) = _AuthState;

  factory AuthState.fromJson(Map<String, dynamic> json) =>
      _$AuthStateFromJson(json);
}

// ============================================================================
// User Model
// ============================================================================

@freezed
class User with _$User {
  const factory User({
    required String id,
    required String phoneNumber,
    required String name,
    required String email,
    String? profileImage,
    String? businessName,
    String? businessType,
    String? businessAddress,
    String? city,
    String? state,
    String? pincode,
    @Default(0) int experience,
    @Default([]) List<String> services,
    @Default(false) bool isVerified,
    @Default(false) bool isActive,
    @Default(false) bool kycCompleted,
    String? deviceToken,
    DateTime? createdAt,
    DateTime? updatedAt,
    VendorProfile? vendorProfile,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

// ============================================================================
// Vendor Profile Model
// ============================================================================

@freezed
class VendorProfile with _$VendorProfile {
  const factory VendorProfile({
    required String vendorId,
    String? businessLicense,
    String? gstNumber,
    String? panNumber,
    String? description,
    @Default([]) List<String> serviceCategories,
    @Default([]) List<String> galleryImages,
    BusinessHours? businessHours,
    Location? location,
    @Default(0.0) double rating,
    @Default(0) int totalReviews,
    @Default(true) bool acceptsHomeService,
    @Default(false) bool acceptsWalkIn,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _VendorProfile;

  factory VendorProfile.fromJson(Map<String, dynamic> json) =>
      _$VendorProfileFromJson(json);
}

// ============================================================================
// Business Hours Model
// ============================================================================

@freezed
class BusinessHours with _$BusinessHours {
  const factory BusinessHours({
    required DaySchedule monday,
    required DaySchedule tuesday,
    required DaySchedule wednesday,
    required DaySchedule thursday,
    required DaySchedule friday,
    required DaySchedule saturday,
    required DaySchedule sunday,
  }) = _BusinessHours;

  factory BusinessHours.fromJson(Map<String, dynamic> json) =>
      _$BusinessHoursFromJson(json);
}

// ============================================================================
// Day Schedule Model
// ============================================================================

@freezed
class DaySchedule with _$DaySchedule {
  const factory DaySchedule({
    @Default(true) bool isOpen,
    @Default('09:00') String openTime,
    @Default('21:00') String closeTime,
  }) = _DaySchedule;

  factory DaySchedule.fromJson(Map<String, dynamic> json) =>
      _$DayScheduleFromJson(json);
}

// ============================================================================
// Location Model
// ============================================================================

@freezed
class Location with _$Location {
  const factory Location({
    required double latitude,
    required double longitude,
    String? address,
    String? city,
    String? state,
    String? country,
    String? pincode,
  }) = _Location;

  factory Location.fromJson(Map<String, dynamic> json) =>
      _$LocationFromJson(json);
}

// ============================================================================
// OTP Models
// ============================================================================

@freezed
class OtpRequest with _$OtpRequest {
  const factory OtpRequest({
    required String phoneNumber,
    @Default('vendor_login') String purpose,
  }) = _OtpRequest;

  factory OtpRequest.fromJson(Map<String, dynamic> json) =>
      _$OtpRequestFromJson(json);
}

@freezed
class OtpResponse with _$OtpResponse {
  const factory OtpResponse({
    required bool success,
    required String message,
    String? otpId,
    int? expiresIn,
    @Default(false) bool canResend,
    int? resendAfter,
  }) = _OtpResponse;

  factory OtpResponse.fromJson(Map<String, dynamic> json) =>
      _$OtpResponseFromJson(json);
}

@freezed
class OtpVerification with _$OtpVerification {
  const factory OtpVerification({
    required String phoneNumber,
    required String otp,
    String? otpId,
    String? deviceToken,
    @Default('vendor_login') String purpose,
  }) = _OtpVerification;

  factory OtpVerification.fromJson(Map<String, dynamic> json) =>
      _$OtpVerificationFromJson(json);
}

// ============================================================================
// Login Response Model
// ============================================================================

@freezed
class LoginResponse with _$LoginResponse {
  const factory LoginResponse({
    required bool success,
    required String message,
    User? user,
    String? accessToken,
    String? refreshToken,
    @Default(false) bool isNewUser,
    @Default(false) bool requiresProfileSetup,
  }) = _LoginResponse;

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);
}

// ============================================================================
// Token Models
// ============================================================================

@freezed
class TokenRefreshRequest with _$TokenRefreshRequest {
  const factory TokenRefreshRequest({
    required String refreshToken,
  }) = _TokenRefreshRequest;

  factory TokenRefreshRequest.fromJson(Map<String, dynamic> json) =>
      _$TokenRefreshRequestFromJson(json);
}

@freezed
class TokenRefreshResponse with _$TokenRefreshResponse {
  const factory TokenRefreshResponse({
    required String accessToken,
    String? refreshToken,
    int? expiresIn,
  }) = _TokenRefreshResponse;

  factory TokenRefreshResponse.fromJson(Map<String, dynamic> json) =>
      _$TokenRefreshResponseFromJson(json);
}

// ============================================================================
// Profile Update Request Model
// ============================================================================

@freezed
class ProfileUpdateRequest with _$ProfileUpdateRequest {
  const factory ProfileUpdateRequest({
    String? name,
    String? email,
    String? businessName,
    String? businessAddress,
    String? city,
    String? state,
    String? pincode,
    String? description,
    List<String>? serviceCategories,
    BusinessHours? businessHours,
    Location? location,
    bool? acceptsHomeService,
    bool? acceptsWalkIn,
  }) = _ProfileUpdateRequest;

  factory ProfileUpdateRequest.fromJson(Map<String, dynamic> json) =>
      _$ProfileUpdateRequestFromJson(json);
}

// ============================================================================
// KYC Document Model
// ============================================================================

@freezed
class KycDocument with _$KycDocument {
  const factory KycDocument({
    required String documentType,
    required String documentNumber,
    required String documentImageUrl,
    @Default(KycStatus.pending) KycStatus status,
    String? remarks,
    DateTime? uploadedAt,
    DateTime? verifiedAt,
  }) = _KycDocument;

  factory KycDocument.fromJson(Map<String, dynamic> json) =>
      _$KycDocumentFromJson(json);
}

// ============================================================================
// Device Info Model
// ============================================================================

@freezed
class DeviceInfo with _$DeviceInfo {
  const factory DeviceInfo({
    required String deviceId,
    required String deviceName,
    required String platform,
    required String appVersion,
    String? fcmToken,
    DateTime? lastActiveAt,
  }) = _DeviceInfo;

  factory DeviceInfo.fromJson(Map<String, dynamic> json) =>
      _$DeviceInfoFromJson(json);
}

// ============================================================================
// Password Change Request Model
// ============================================================================

@freezed
class PasswordChangeRequest with _$PasswordChangeRequest {
  const factory PasswordChangeRequest({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) = _PasswordChangeRequest;

  factory PasswordChangeRequest.fromJson(Map<String, dynamic> json) =>
      _$PasswordChangeRequestFromJson(json);
}

// ============================================================================
// Auth Error Model
// ============================================================================

@freezed
class AuthError with _$AuthError {
  const factory AuthError({
    required String code,
    required String message,
    String? field,
    Map<String, dynamic>? details,
  }) = _AuthError;

  factory AuthError.fromJson(Map<String, dynamic> json) =>
      _$AuthErrorFromJson(json);
}