/// Shop Model - Data structure for vendor shop information
///
/// Contains all the necessary information for a vendor's shop including
/// basic details, location, services, and operational settings
library;

class Shop {
  final String? id;
  final String shopName;
  final String category;
  final String ownerName;
  final String description;
  final String? licenseNumber;
  final String address;
  final String city;
  final String pincode;
  final List<String> services;
  final List<String> workingDays;
  final String openingTime;
  final String closingTime;
  final bool isVerified;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Shop({
    this.id,
    required this.shopName,
    required this.category,
    required this.ownerName,
    required this.description,
    this.licenseNumber,
    required this.address,
    required this.city,
    required this.pincode,
    required this.services,
    required this.workingDays,
    required this.openingTime,
    required this.closingTime,
    this.isVerified = false,
    this.createdAt,
    this.updatedAt,
  });

  /// Create Shop from JSON data
  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      id: json['id']?.toString(),
      shopName: json['shopName']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      ownerName: json['ownerName']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      licenseNumber: json['licenseNumber']?.toString(),
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      pincode: json['pincode']?.toString() ?? '',
      services: (json['services'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      workingDays: (json['workingDays'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      openingTime: json['openingTime']?.toString() ?? '09:00',
      closingTime: json['closingTime']?.toString() ?? '18:00',
      isVerified: json['isVerified'] == true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }

  /// Convert Shop to JSON data
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shopName': shopName,
      'category': category,
      'ownerName': ownerName,
      'description': description,
      'licenseNumber': licenseNumber,
      'address': address,
      'city': city,
      'pincode': pincode,
      'services': services,
      'workingDays': workingDays,
      'openingTime': openingTime,
      'closingTime': closingTime,
      'isVerified': isVerified,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Create a copy of Shop with updated fields
  Shop copyWith({
    String? id,
    String? shopName,
    String? category,
    String? ownerName,
    String? description,
    String? licenseNumber,
    String? address,
    String? city,
    String? pincode,
    List<String>? services,
    List<String>? workingDays,
    String? openingTime,
    String? closingTime,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Shop(
      id: id ?? this.id,
      shopName: shopName ?? this.shopName,
      category: category ?? this.category,
      ownerName: ownerName ?? this.ownerName,
      description: description ?? this.description,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      address: address ?? this.address,
      city: city ?? this.city,
      pincode: pincode ?? this.pincode,
      services: services ?? this.services,
      workingDays: workingDays ?? this.workingDays,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Shop &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          shopName == other.shopName &&
          category == other.category &&
          ownerName == other.ownerName &&
          description == other.description &&
          licenseNumber == other.licenseNumber &&
          address == other.address &&
          city == other.city &&
          pincode == other.pincode;

  @override
  int get hashCode => Object.hash(
        id,
        shopName,
        category,
        ownerName,
        description,
        licenseNumber,
        address,
        city,
        pincode,
      );

  @override
  String toString() =>
      'Shop{id: $id, shopName: $shopName, category: $category}';
}

/// Shop verification status
enum ShopStatus {
  pending('Pending Verification'),
  verified('Verified'),
  rejected('Rejected'),
  suspended('Suspended');

  const ShopStatus(this.displayName);
  final String displayName;
}
