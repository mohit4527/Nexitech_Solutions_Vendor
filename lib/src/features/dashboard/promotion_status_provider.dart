import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Promotion request status state
class PromotionStatus {
  final bool hasRecommendationRequest;
  final bool hasAdvertisementRequest;
  final DateTime? recommendationRequestDate;
  final DateTime? advertisementRequestDate;

  const PromotionStatus({
    this.hasRecommendationRequest = false,
    this.hasAdvertisementRequest = false,
    this.recommendationRequestDate,
    this.advertisementRequestDate,
  });

  PromotionStatus copyWith({
    bool? hasRecommendationRequest,
    bool? hasAdvertisementRequest,
    DateTime? recommendationRequestDate,
    DateTime? advertisementRequestDate,
  }) {
    return PromotionStatus(
      hasRecommendationRequest:
          hasRecommendationRequest ?? this.hasRecommendationRequest,
      hasAdvertisementRequest:
          hasAdvertisementRequest ?? this.hasAdvertisementRequest,
      recommendationRequestDate:
          recommendationRequestDate ?? this.recommendationRequestDate,
      advertisementRequestDate:
          advertisementRequestDate ?? this.advertisementRequestDate,
    );
  }
}

/// Promotion status notifier
class PromotionStatusNotifier extends StateNotifier<PromotionStatus> {
  PromotionStatusNotifier() : super(const PromotionStatus()) {
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final hasRecommendation =
        prefs.getBool('has_recommendation_request') ?? false;
    final hasAdvertisement =
        prefs.getBool('has_advertisement_request') ?? false;

    final recDateStr = prefs.getString('recommendation_request_date');
    final adDateStr = prefs.getString('advertisement_request_date');

    state = PromotionStatus(
      hasRecommendationRequest: hasRecommendation,
      hasAdvertisementRequest: hasAdvertisement,
      recommendationRequestDate:
          recDateStr != null ? DateTime.tryParse(recDateStr) : null,
      advertisementRequestDate:
          adDateStr != null ? DateTime.tryParse(adDateStr) : null,
    );
  }

  Future<void> setRecommendationRequest() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    await prefs.setBool('has_recommendation_request', true);
    await prefs.setString('recommendation_request_date', now.toIso8601String());

    state = state.copyWith(
      hasRecommendationRequest: true,
      recommendationRequestDate: now,
    );
  }

  Future<void> setAdvertisementRequest() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    await prefs.setBool('has_advertisement_request', true);
    await prefs.setString('advertisement_request_date', now.toIso8601String());

    state = state.copyWith(
      hasAdvertisementRequest: true,
      advertisementRequestDate: now,
    );
  }

  Future<void> clearRecommendationRequest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('has_recommendation_request');
    await prefs.remove('recommendation_request_date');

    state = state.copyWith(
      hasRecommendationRequest: false,
      recommendationRequestDate: null,
    );
  }

  Future<void> clearAdvertisementRequest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('has_advertisement_request');
    await prefs.remove('advertisement_request_date');

    state = state.copyWith(
      hasAdvertisementRequest: false,
      advertisementRequestDate: null,
    );
  }
}

/// Provider for promotion status
final promotionStatusProvider =
    StateNotifierProvider<PromotionStatusNotifier, PromotionStatus>((ref) {
  return PromotionStatusNotifier();
});
