import 'package:dio/dio.dart';

/// Service to handle shop promotion requests (recommendation and advertisement)
class PromotionService {
  final Dio _dio;

  PromotionService({Dio? dio}) : _dio = dio ?? Dio();

  /// Submit recommendation request to admin panel
  Future<Map<String, dynamic>> submitRecommendation({
    required String salonId,
    required String authToken,
  }) async {
    try {
      print('📤 [PROMOTION] Submitting recommendation request...');
      print('📤 [PROMOTION] Salon ID: $salonId');

      final response = await _dio.put(
        'https://backend.fixsservices.com/api/salons/$salonId/request-recommend',
        options: Options(
          headers: {
            'Authorization': 'Bearer $authToken',
            'Content-Type': 'application/json',
          },
        ),
      );

      print('✅ [PROMOTION] Recommendation request submitted successfully');
      print('✅ [PROMOTION] Response: ${response.data}');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      print('❌ [PROMOTION] Error submitting recommendation: ${e.message}');
      print('❌ [PROMOTION] Response: ${e.response?.data}');
      throw Exception(
          'Failed to submit recommendation: ${e.response?.data?['message'] ?? e.message}');
    } catch (e) {
      print('❌ [PROMOTION] Unexpected error: $e');
      throw Exception('Failed to submit recommendation: $e');
    }
  }

  /// Submit advertisement request with images to admin panel
  Future<Map<String, dynamic>> submitAdvertisement({
    required String shopName,
    required String mobile,
    required List<String> imagePaths,
  }) async {
    try {
      print('📤 [PROMOTION] Submitting advertisement request...');
      print('📤 [PROMOTION] Shop: $shopName, Mobile: $mobile');
      print('📤 [PROMOTION] Images: ${imagePaths.length} files');

      // Create FormData for multipart upload
      final formData = FormData.fromMap({
        'salonName': shopName,

        // Add multiple images
        'mobile': mobile,
      });
      for (var imagePath in imagePaths) {
        formData.files.add(
          MapEntry(
            'images',
            await MultipartFile.fromFile(imagePath),
          ),
        );
      }
      final response = await _dio.post(
        'https://backend.fixsservices.com/api/ads',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );
      print('✅ [PROMOTION] Advertisement submitted successfully');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      print('❌ [PROMOTION] Error submitting advertisement: ${e.message}');
      print('❌ [PROMOTION] Response: ${e.response?.data}');
      throw Exception(
          'Failed to submit advertisement: ${e.response?.data?['message'] ?? e.message}');
    } catch (e) {
      print('❌ [PROMOTION] Unexpected error: $e');
      throw Exception('Failed to submit advertisement: $e');
    }
  }
}
