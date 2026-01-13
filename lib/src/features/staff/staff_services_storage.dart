import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'staff_api.dart';

/// Local storage service for staff service history
class StaffServicesStorage {
  static const String _key = 'staff_services_history';

  /// Save a new service record
  static Future<bool> saveService({
    required String staffId,
    required String serviceName,
    required String customerName,
    required String? customerPhone,
    required double amount,
    required DateTime date,
    required String status,
    String? notes,
  }) async {
    try {
      print('💾 [STORAGE] Saving: $serviceName for staff $staffId');

      final prefs = await SharedPreferences.getInstance();
      final List<StaffServiceHistory> allServices = await getAllServices();

      final newService = StaffServiceHistory(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        staffId: staffId,
        serviceName: serviceName,
        customerName: customerName,
        customerPhone: customerPhone,
        amount: amount,
        date: date,
        status: status,
        notes: notes,
      );

      allServices.add(newService);

      final jsonList = allServices.map((s) => s.toJson()).toList();
      final success = await prefs.setString(_key, jsonEncode(jsonList));

      print('✅ [STORAGE] Saved! Total: ${allServices.length}');
      return success;
    } catch (e) {
      print('❌ [STORAGE] Save failed: $e');
      return false;
    }
  }

  /// Get all services for a specific staff member
  static Future<List<StaffServiceHistory>> getServicesForStaff(
      String staffId) async {
    try {
      final allServices = await getAllServices();
      final staffServices =
          allServices.where((s) => s.staffId == staffId).toList();

      // Sort by date (newest first)
      staffServices.sort((a, b) => b.date.compareTo(a.date));

      print(
          '📋 [STORAGE] Found ${staffServices.length} services for staff $staffId');
      return staffServices;
    } catch (e) {
      print('❌ [STORAGE] Failed to get services for staff: $e');
      return [];
    }
  }

  /// Get all services (for all staff members)
  static Future<List<StaffServiceHistory>> getAllServices() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_key);

      if (jsonString == null || jsonString.isEmpty) {
        print('📋 [STORAGE] No data in storage');
        return [];
      }

      final jsonList = jsonDecode(jsonString) as List<dynamic>;
      final services = jsonList
          .map((json) =>
              StaffServiceHistory.fromJson(json as Map<String, dynamic>))
          .toList();

      print('📋 [STORAGE] Loaded ${services.length} total services');
      return services;
    } catch (e) {
      print('❌ [STORAGE] Get failed: $e');
      return [];
    }
  }

  /// Clear all service history (for testing or data reset)
  static Future<void> clearAllServices() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
      print('🗑️ [STORAGE] Cleared all services');
    } catch (e) {
      print('❌ [STORAGE] Failed to clear services: $e');
    }
  }

  /// Get service count for a staff member
  static Future<int> getServiceCountForStaff(String staffId) async {
    final services = await getServicesForStaff(staffId);
    return services.length;
  }
}
