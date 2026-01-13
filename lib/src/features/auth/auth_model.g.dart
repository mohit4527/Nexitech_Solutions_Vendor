// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AuthStateImpl _$$AuthStateImplFromJson(Map<String, dynamic> json) =>
    _$AuthStateImpl(
      user: json['user'] == null
          ? null
          : User.fromJson(json['user'] as Map<String, dynamic>),
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
      status: $enumDecodeNullable(_$AuthStatusEnumMap, json['status']) ??
          AuthStatus.unauthenticated,
      errorMessage: json['errorMessage'] as String?,
      isLoading: json['isLoading'] as bool? ?? false,
    );

Map<String, dynamic> _$$AuthStateImplToJson(_$AuthStateImpl instance) =>
    <String, dynamic>{
      'user': instance.user,
      'accessToken': instance.accessToken,
      'refreshToken': instance.refreshToken,
      'status': _$AuthStatusEnumMap[instance.status]!,
      'errorMessage': instance.errorMessage,
      'isLoading': instance.isLoading,
    };

const _$AuthStatusEnumMap = {
  AuthStatus.loading: 'loading',
  AuthStatus.authenticated: 'authenticated',
  AuthStatus.unauthenticated: 'unauthenticated',
  AuthStatus.error: 'error',
};

_$UserImpl _$$UserImplFromJson(Map<String, dynamic> json) => _$UserImpl(
      id: json['id'] as String,
      phoneNumber: json['phoneNumber'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      profileImage: json['profileImage'] as String?,
      businessName: json['businessName'] as String?,
      businessType: json['businessType'] as String?,
      businessAddress: json['businessAddress'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      pincode: json['pincode'] as String?,
      experience: (json['experience'] as num?)?.toInt() ?? 0,
      services: (json['services'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      isVerified: json['isVerified'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? false,
      kycCompleted: json['kycCompleted'] as bool? ?? false,
      deviceToken: json['deviceToken'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      vendorProfile: json['vendorProfile'] == null
          ? null
          : VendorProfile.fromJson(
              json['vendorProfile'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$UserImplToJson(_$UserImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'phoneNumber': instance.phoneNumber,
      'name': instance.name,
      'email': instance.email,
      'profileImage': instance.profileImage,
      'businessName': instance.businessName,
      'businessType': instance.businessType,
      'businessAddress': instance.businessAddress,
      'city': instance.city,
      'state': instance.state,
      'pincode': instance.pincode,
      'experience': instance.experience,
      'services': instance.services,
      'isVerified': instance.isVerified,
      'isActive': instance.isActive,
      'kycCompleted': instance.kycCompleted,
      'deviceToken': instance.deviceToken,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'vendorProfile': instance.vendorProfile,
    };

_$VendorProfileImpl _$$VendorProfileImplFromJson(Map<String, dynamic> json) =>
    _$VendorProfileImpl(
      vendorId: json['vendorId'] as String,
      businessLicense: json['businessLicense'] as String?,
      gstNumber: json['gstNumber'] as String?,
      panNumber: json['panNumber'] as String?,
      description: json['description'] as String?,
      serviceCategories: (json['serviceCategories'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      galleryImages: (json['galleryImages'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      businessHours: json['businessHours'] == null
          ? null
          : BusinessHours.fromJson(
              json['businessHours'] as Map<String, dynamic>),
      location: json['location'] == null
          ? null
          : Location.fromJson(json['location'] as Map<String, dynamic>),
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: (json['totalReviews'] as num?)?.toInt() ?? 0,
      acceptsHomeService: json['acceptsHomeService'] as bool? ?? true,
      acceptsWalkIn: json['acceptsWalkIn'] as bool? ?? false,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$VendorProfileImplToJson(_$VendorProfileImpl instance) =>
    <String, dynamic>{
      'vendorId': instance.vendorId,
      'businessLicense': instance.businessLicense,
      'gstNumber': instance.gstNumber,
      'panNumber': instance.panNumber,
      'description': instance.description,
      'serviceCategories': instance.serviceCategories,
      'galleryImages': instance.galleryImages,
      'businessHours': instance.businessHours,
      'location': instance.location,
      'rating': instance.rating,
      'totalReviews': instance.totalReviews,
      'acceptsHomeService': instance.acceptsHomeService,
      'acceptsWalkIn': instance.acceptsWalkIn,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

_$BusinessHoursImpl _$$BusinessHoursImplFromJson(Map<String, dynamic> json) =>
    _$BusinessHoursImpl(
      monday: DaySchedule.fromJson(json['monday'] as Map<String, dynamic>),
      tuesday: DaySchedule.fromJson(json['tuesday'] as Map<String, dynamic>),
      wednesday:
          DaySchedule.fromJson(json['wednesday'] as Map<String, dynamic>),
      thursday: DaySchedule.fromJson(json['thursday'] as Map<String, dynamic>),
      friday: DaySchedule.fromJson(json['friday'] as Map<String, dynamic>),
      saturday: DaySchedule.fromJson(json['saturday'] as Map<String, dynamic>),
      sunday: DaySchedule.fromJson(json['sunday'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$BusinessHoursImplToJson(_$BusinessHoursImpl instance) =>
    <String, dynamic>{
      'monday': instance.monday,
      'tuesday': instance.tuesday,
      'wednesday': instance.wednesday,
      'thursday': instance.thursday,
      'friday': instance.friday,
      'saturday': instance.saturday,
      'sunday': instance.sunday,
    };

_$DayScheduleImpl _$$DayScheduleImplFromJson(Map<String, dynamic> json) =>
    _$DayScheduleImpl(
      isOpen: json['isOpen'] as bool? ?? true,
      openTime: json['openTime'] as String? ?? '09:00',
      closeTime: json['closeTime'] as String? ?? '21:00',
    );

Map<String, dynamic> _$$DayScheduleImplToJson(_$DayScheduleImpl instance) =>
    <String, dynamic>{
      'isOpen': instance.isOpen,
      'openTime': instance.openTime,
      'closeTime': instance.closeTime,
    };

_$LocationImpl _$$LocationImplFromJson(Map<String, dynamic> json) =>
    _$LocationImpl(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      country: json['country'] as String?,
      pincode: json['pincode'] as String?,
    );

Map<String, dynamic> _$$LocationImplToJson(_$LocationImpl instance) =>
    <String, dynamic>{
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'address': instance.address,
      'city': instance.city,
      'state': instance.state,
      'country': instance.country,
      'pincode': instance.pincode,
    };

_$OtpRequestImpl _$$OtpRequestImplFromJson(Map<String, dynamic> json) =>
    _$OtpRequestImpl(
      phoneNumber: json['phoneNumber'] as String,
      purpose: json['purpose'] as String? ?? 'vendor_login',
    );

Map<String, dynamic> _$$OtpRequestImplToJson(_$OtpRequestImpl instance) =>
    <String, dynamic>{
      'phoneNumber': instance.phoneNumber,
      'purpose': instance.purpose,
    };

_$OtpResponseImpl _$$OtpResponseImplFromJson(Map<String, dynamic> json) =>
    _$OtpResponseImpl(
      success: json['success'] as bool,
      message: json['message'] as String,
      otpId: json['otpId'] as String?,
      expiresIn: (json['expiresIn'] as num?)?.toInt(),
      canResend: json['canResend'] as bool? ?? false,
      resendAfter: (json['resendAfter'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$OtpResponseImplToJson(_$OtpResponseImpl instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'otpId': instance.otpId,
      'expiresIn': instance.expiresIn,
      'canResend': instance.canResend,
      'resendAfter': instance.resendAfter,
    };

_$OtpVerificationImpl _$$OtpVerificationImplFromJson(
        Map<String, dynamic> json) =>
    _$OtpVerificationImpl(
      phoneNumber: json['phoneNumber'] as String,
      otp: json['otp'] as String,
      otpId: json['otpId'] as String?,
      deviceToken: json['deviceToken'] as String?,
      purpose: json['purpose'] as String? ?? 'vendor_login',
    );

Map<String, dynamic> _$$OtpVerificationImplToJson(
        _$OtpVerificationImpl instance) =>
    <String, dynamic>{
      'phoneNumber': instance.phoneNumber,
      'otp': instance.otp,
      'otpId': instance.otpId,
      'deviceToken': instance.deviceToken,
      'purpose': instance.purpose,
    };

_$LoginResponseImpl _$$LoginResponseImplFromJson(Map<String, dynamic> json) =>
    _$LoginResponseImpl(
      success: json['success'] as bool,
      message: json['message'] as String,
      user: json['user'] == null
          ? null
          : User.fromJson(json['user'] as Map<String, dynamic>),
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
      isNewUser: json['isNewUser'] as bool? ?? false,
      requiresProfileSetup: json['requiresProfileSetup'] as bool? ?? false,
    );

Map<String, dynamic> _$$LoginResponseImplToJson(_$LoginResponseImpl instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'user': instance.user,
      'accessToken': instance.accessToken,
      'refreshToken': instance.refreshToken,
      'isNewUser': instance.isNewUser,
      'requiresProfileSetup': instance.requiresProfileSetup,
    };

_$TokenRefreshRequestImpl _$$TokenRefreshRequestImplFromJson(
        Map<String, dynamic> json) =>
    _$TokenRefreshRequestImpl(
      refreshToken: json['refreshToken'] as String,
    );

Map<String, dynamic> _$$TokenRefreshRequestImplToJson(
        _$TokenRefreshRequestImpl instance) =>
    <String, dynamic>{
      'refreshToken': instance.refreshToken,
    };

_$TokenRefreshResponseImpl _$$TokenRefreshResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$TokenRefreshResponseImpl(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String?,
      expiresIn: (json['expiresIn'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$TokenRefreshResponseImplToJson(
        _$TokenRefreshResponseImpl instance) =>
    <String, dynamic>{
      'accessToken': instance.accessToken,
      'refreshToken': instance.refreshToken,
      'expiresIn': instance.expiresIn,
    };

_$ProfileUpdateRequestImpl _$$ProfileUpdateRequestImplFromJson(
        Map<String, dynamic> json) =>
    _$ProfileUpdateRequestImpl(
      name: json['name'] as String?,
      email: json['email'] as String?,
      businessName: json['businessName'] as String?,
      businessAddress: json['businessAddress'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      pincode: json['pincode'] as String?,
      description: json['description'] as String?,
      serviceCategories: (json['serviceCategories'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      businessHours: json['businessHours'] == null
          ? null
          : BusinessHours.fromJson(
              json['businessHours'] as Map<String, dynamic>),
      location: json['location'] == null
          ? null
          : Location.fromJson(json['location'] as Map<String, dynamic>),
      acceptsHomeService: json['acceptsHomeService'] as bool?,
      acceptsWalkIn: json['acceptsWalkIn'] as bool?,
    );

Map<String, dynamic> _$$ProfileUpdateRequestImplToJson(
        _$ProfileUpdateRequestImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'email': instance.email,
      'businessName': instance.businessName,
      'businessAddress': instance.businessAddress,
      'city': instance.city,
      'state': instance.state,
      'pincode': instance.pincode,
      'description': instance.description,
      'serviceCategories': instance.serviceCategories,
      'businessHours': instance.businessHours,
      'location': instance.location,
      'acceptsHomeService': instance.acceptsHomeService,
      'acceptsWalkIn': instance.acceptsWalkIn,
    };

_$KycDocumentImpl _$$KycDocumentImplFromJson(Map<String, dynamic> json) =>
    _$KycDocumentImpl(
      documentType: json['documentType'] as String,
      documentNumber: json['documentNumber'] as String,
      documentImageUrl: json['documentImageUrl'] as String,
      status: $enumDecodeNullable(_$KycStatusEnumMap, json['status']) ??
          KycStatus.pending,
      remarks: json['remarks'] as String?,
      uploadedAt: json['uploadedAt'] == null
          ? null
          : DateTime.parse(json['uploadedAt'] as String),
      verifiedAt: json['verifiedAt'] == null
          ? null
          : DateTime.parse(json['verifiedAt'] as String),
    );

Map<String, dynamic> _$$KycDocumentImplToJson(_$KycDocumentImpl instance) =>
    <String, dynamic>{
      'documentType': instance.documentType,
      'documentNumber': instance.documentNumber,
      'documentImageUrl': instance.documentImageUrl,
      'status': _$KycStatusEnumMap[instance.status]!,
      'remarks': instance.remarks,
      'uploadedAt': instance.uploadedAt?.toIso8601String(),
      'verifiedAt': instance.verifiedAt?.toIso8601String(),
    };

const _$KycStatusEnumMap = {
  KycStatus.pending: 'pending',
  KycStatus.approved: 'approved',
  KycStatus.rejected: 'rejected',
  KycStatus.expired: 'expired',
};

_$DeviceInfoImpl _$$DeviceInfoImplFromJson(Map<String, dynamic> json) =>
    _$DeviceInfoImpl(
      deviceId: json['deviceId'] as String,
      deviceName: json['deviceName'] as String,
      platform: json['platform'] as String,
      appVersion: json['appVersion'] as String,
      fcmToken: json['fcmToken'] as String?,
      lastActiveAt: json['lastActiveAt'] == null
          ? null
          : DateTime.parse(json['lastActiveAt'] as String),
    );

Map<String, dynamic> _$$DeviceInfoImplToJson(_$DeviceInfoImpl instance) =>
    <String, dynamic>{
      'deviceId': instance.deviceId,
      'deviceName': instance.deviceName,
      'platform': instance.platform,
      'appVersion': instance.appVersion,
      'fcmToken': instance.fcmToken,
      'lastActiveAt': instance.lastActiveAt?.toIso8601String(),
    };

_$PasswordChangeRequestImpl _$$PasswordChangeRequestImplFromJson(
        Map<String, dynamic> json) =>
    _$PasswordChangeRequestImpl(
      currentPassword: json['currentPassword'] as String,
      newPassword: json['newPassword'] as String,
      confirmPassword: json['confirmPassword'] as String,
    );

Map<String, dynamic> _$$PasswordChangeRequestImplToJson(
        _$PasswordChangeRequestImpl instance) =>
    <String, dynamic>{
      'currentPassword': instance.currentPassword,
      'newPassword': instance.newPassword,
      'confirmPassword': instance.confirmPassword,
    };

_$AuthErrorImpl _$$AuthErrorImplFromJson(Map<String, dynamic> json) =>
    _$AuthErrorImpl(
      code: json['code'] as String,
      message: json['message'] as String,
      field: json['field'] as String?,
      details: json['details'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$$AuthErrorImplToJson(_$AuthErrorImpl instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'field': instance.field,
      'details': instance.details,
    };
