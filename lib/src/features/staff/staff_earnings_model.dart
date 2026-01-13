/// Staff Earnings & Commission Management Models
library;

/// Staff earnings model with commission tracking
class StaffEarnings {
  final String staffId;
  final String staffName;
  final double totalEarnings;
  final double commissionEarned;
  final double commissionDeducted;
  final double netEarnings;
  final int totalServicesCompleted;
  final DateTime periodStart;
  final DateTime periodEnd;
  final List<ServiceTransaction> transactions;

  const StaffEarnings({
    required this.staffId,
    required this.staffName,
    required this.totalEarnings,
    required this.commissionEarned,
    required this.commissionDeducted,
    required this.netEarnings,
    required this.totalServicesCompleted,
    required this.periodStart,
    required this.periodEnd,
    required this.transactions,
  });

  factory StaffEarnings.fromJson(Map<String, dynamic> json) {
    return StaffEarnings(
      staffId: json['staffId']?.toString() ?? '',
      staffName: json['staffName']?.toString() ?? '',
      totalEarnings: (json['totalEarnings'] as num?)?.toDouble() ?? 0.0,
      commissionEarned: (json['commissionEarned'] as num?)?.toDouble() ?? 0.0,
      commissionDeducted:
          (json['commissionDeducted'] as num?)?.toDouble() ?? 0.0,
      netEarnings: (json['netEarnings'] as num?)?.toDouble() ?? 0.0,
      totalServicesCompleted: json['totalServicesCompleted'] as int? ?? 0,
      periodStart: json['periodStart'] != null
          ? DateTime.parse(json['periodStart'].toString())
          : DateTime.now(),
      periodEnd: json['periodEnd'] != null
          ? DateTime.parse(json['periodEnd'].toString())
          : DateTime.now(),
      transactions: (json['transactions'] as List<dynamic>?)
              ?.map(
                  (t) => ServiceTransaction.fromJson(t as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'staffId': staffId,
      'staffName': staffName,
      'totalEarnings': totalEarnings,
      'commissionEarned': commissionEarned,
      'commissionDeducted': commissionDeducted,
      'netEarnings': netEarnings,
      'totalServicesCompleted': totalServicesCompleted,
      'periodStart': periodStart.toIso8601String(),
      'periodEnd': periodEnd.toIso8601String(),
      'transactions': transactions.map((t) => t.toJson()).toList(),
    };
  }
}

/// Individual service transaction
class ServiceTransaction {
  final String id;
  final String bookingId;
  final String serviceName;
  final double servicePrice;
  final double commissionRate;
  final double commissionAmount;
  final double netAmount;
  final DateTime completedAt;
  final String? customerName;

  const ServiceTransaction({
    required this.id,
    required this.bookingId,
    required this.serviceName,
    required this.servicePrice,
    required this.commissionRate,
    required this.commissionAmount,
    required this.netAmount,
    required this.completedAt,
    this.customerName,
  });

  factory ServiceTransaction.fromJson(Map<String, dynamic> json) {
    return ServiceTransaction(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      bookingId: json['bookingId']?.toString() ?? '',
      serviceName: json['serviceName']?.toString() ?? '',
      servicePrice: (json['servicePrice'] as num?)?.toDouble() ?? 0.0,
      commissionRate: (json['commissionRate'] as num?)?.toDouble() ?? 0.0,
      commissionAmount: (json['commissionAmount'] as num?)?.toDouble() ?? 0.0,
      netAmount: (json['netAmount'] as num?)?.toDouble() ?? 0.0,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'].toString())
          : DateTime.now(),
      customerName: json['customerName']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookingId': bookingId,
      'serviceName': serviceName,
      'servicePrice': servicePrice,
      'commissionRate': commissionRate,
      'commissionAmount': commissionAmount,
      'netAmount': netAmount,
      'completedAt': completedAt.toIso8601String(),
      'customerName': customerName,
    };
  }
}

/// Withdrawal request model
class WithdrawalRequest {
  final String id;
  final String staffId;
  final String staffName;
  final double amount;
  final String status; // pending, approved, rejected, paid
  final String? bankAccountNumber;
  final String? ifscCode;
  final String? upiId;
  final String? remarks;
  final DateTime requestedAt;
  final DateTime? processedAt;
  final String? processedBy;

  const WithdrawalRequest({
    required this.id,
    required this.staffId,
    required this.staffName,
    required this.amount,
    required this.status,
    this.bankAccountNumber,
    this.ifscCode,
    this.upiId,
    this.remarks,
    required this.requestedAt,
    this.processedAt,
    this.processedBy,
  });

  factory WithdrawalRequest.fromJson(Map<String, dynamic> json) {
    return WithdrawalRequest(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      staffId: json['staffId']?.toString() ?? '',
      staffName: json['staffName']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status']?.toString() ?? 'pending',
      bankAccountNumber: json['bankAccountNumber']?.toString(),
      ifscCode: json['ifscCode']?.toString(),
      upiId: json['upiId']?.toString(),
      remarks: json['remarks']?.toString(),
      requestedAt: json['requestedAt'] != null
          ? DateTime.parse(json['requestedAt'].toString())
          : DateTime.now(),
      processedAt: json['processedAt'] != null
          ? DateTime.parse(json['processedAt'].toString())
          : null,
      processedBy: json['processedBy']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'staffId': staffId,
      'amount': amount,
      'status': status,
      'bankAccountNumber': bankAccountNumber,
      'ifscCode': ifscCode,
      'upiId': upiId,
      'remarks': remarks,
      'requestedAt': requestedAt.toIso8601String(),
      'processedAt': processedAt?.toIso8601String(),
      'processedBy': processedBy,
    };
  }
}

/// Home service assignment model
class HomeServiceAssignment {
  final String id;
  final String bookingId;
  final String staffId;
  final String staffName;
  final String customerId;
  final String customerName;
  final String customerAddress;
  final String? customerPhone;
  final List<String> services;
  final DateTime scheduledTime;
  final String status; // assigned, en_route, in_progress, completed, cancelled
  final String? notes;
  final DateTime createdAt;

  const HomeServiceAssignment({
    required this.id,
    required this.bookingId,
    required this.staffId,
    required this.staffName,
    required this.customerId,
    required this.customerName,
    required this.customerAddress,
    this.customerPhone,
    required this.services,
    required this.scheduledTime,
    required this.status,
    this.notes,
    required this.createdAt,
  });

  factory HomeServiceAssignment.fromJson(Map<String, dynamic> json) {
    return HomeServiceAssignment(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      bookingId: json['bookingId']?.toString() ?? '',
      staffId: json['staffId']?.toString() ?? '',
      staffName: json['staffName']?.toString() ?? '',
      customerId: json['customerId']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
      customerAddress: json['customerAddress']?.toString() ?? '',
      customerPhone: json['customerPhone']?.toString(),
      services: List<String>.from(json['services'] as List<dynamic>? ?? []),
      scheduledTime: json['scheduledTime'] != null
          ? DateTime.parse(json['scheduledTime'].toString())
          : DateTime.now(),
      status: json['status']?.toString() ?? 'assigned',
      notes: json['notes']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookingId': bookingId,
      'staffId': staffId,
      'customerId': customerId,
      'customerAddress': customerAddress,
      'customerPhone': customerPhone,
      'services': services,
      'scheduledTime': scheduledTime.toIso8601String(),
      'status': status,
      'notes': notes,
    };
  }
}

/// Staff performance metrics
class StaffPerformance {
  final String staffId;
  final String staffName;
  final int totalServicesCompleted;
  final double averageRating;
  final int totalReviews;
  final double totalEarnings;
  final int totalHomeServices;
  final double customerSatisfactionRate;

  const StaffPerformance({
    required this.staffId,
    required this.staffName,
    required this.totalServicesCompleted,
    required this.averageRating,
    required this.totalReviews,
    required this.totalEarnings,
    required this.totalHomeServices,
    required this.customerSatisfactionRate,
  });

  factory StaffPerformance.fromJson(Map<String, dynamic> json) {
    return StaffPerformance(
      staffId: json['staffId']?.toString() ?? '',
      staffName: json['staffName']?.toString() ?? '',
      totalServicesCompleted: json['totalServicesCompleted'] as int? ?? 0,
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: json['totalReviews'] as int? ?? 0,
      totalEarnings: (json['totalEarnings'] as num?)?.toDouble() ?? 0.0,
      totalHomeServices: json['totalHomeServices'] as int? ?? 0,
      customerSatisfactionRate:
          (json['customerSatisfactionRate'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'staffId': staffId,
      'staffName': staffName,
      'totalServicesCompleted': totalServicesCompleted,
      'averageRating': averageRating,
      'totalReviews': totalReviews,
      'totalEarnings': totalEarnings,
      'totalHomeServices': totalHomeServices,
      'customerSatisfactionRate': customerSatisfactionRate,
    };
  }
}
