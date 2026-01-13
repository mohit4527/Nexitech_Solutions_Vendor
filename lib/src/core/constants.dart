/// Core application constants
///
/// Contains all app-wide constants including API endpoints, keys, and configuration values.
/// TODO: Replace BASE_URL with actual backend URL
/// TODO: Add actual API keys and configuration values

class AppConstants {
  // API Configuration
  static const String baseUrl =
      'https://backend.fixsservices.com/api'; // Production API endpoint
  static const String apiVersion = 'v1';
  static const Duration apiTimeout = Duration(seconds: 30);

  // Storage Keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';
  static const String isFirstLaunchKey = 'is_first_launch';
  static const String themeKey = 'theme_mode';

  // OTP Configuration
  static const int otpLength = 6;
  static const Duration otpTimeout = Duration(minutes: 2);
  static const Duration otpResendDelay = Duration(seconds: 30);

  // Booking Status
  static const String bookingPending = 'pending';
  static const String bookingConfirmed = 'confirmed';
  static const String bookingInProgress = 'in_progress';
  static const String bookingCompleted = 'completed';
  static const String bookingCancelled = 'cancelled';
  static const String bookingRescheduled = 'rescheduled';

  // Payment Status
  static const String paymentPending = 'pending';
  static const String paymentCompleted = 'completed';
  static const String paymentFailed = 'failed';
  static const String paymentRefunded = 'refunded';

  // Service Categories
  static const List<String> serviceCategories = [
    'Haircut',
    'Hair Color',
    'Spa & Massage',
    'Makeup',
    'Nails',
    'Skincare',
    'Eyebrows',
    'Beard & Mustache'
  ];

  // Image Configuration
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'webp'];

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Validation
  static const int minPasswordLength = 8;
  static const int maxNameLength = 50;
  static const int maxDescriptionLength = 500;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Firebase/Push Notification Topics
  static const String vendorNotificationTopic = 'vendor_notifications';
  static const String bookingUpdatesTopic = 'booking_updates';

  // Support & Legal
  static const String supportEmail = 'support@fixssalon.com';
  static const String supportPhone =
      '+91-XXXXXXXXXX'; // TODO: Add actual support number
  static const String privacyPolicyUrl = 'https://fixssalon.com/privacy-policy';
  static const String termsOfServiceUrl =
      'https://fixssalon.com/terms-of-service';

  // App Store URLs
  static const String androidAppUrl =
      'https://play.google.com/store/apps/details?id=com.fixssalon.vendor';
  static const String iosAppUrl =
      'https://apps.apple.com/app/fixs-salon-vendor/id123456789';

  // Rating & Review
  static const double minRating = 1.0;
  static const double maxRating = 5.0;

  // Working Hours
  static const String defaultOpenTime = '09:00';
  static const String defaultCloseTime = '21:00';
}

/// Environment-specific configuration
enum Environment { dev, staging, production }

class EnvironmentConfig {
  static Environment get environment {
    // TODO: Implement proper environment detection
    return Environment.dev;
  }

  static String get baseUrl {
    switch (environment) {
      case Environment.dev:
        return 'https://backend.fixsservices.com/api';
      case Environment.staging:
        return 'https://backend.fixsservices.com/api';
      case Environment.production:
        return 'https://backend.fixsservices.com/api';
    }
  }

  static bool get isDebugMode {
    return environment != Environment.production;
  }
}
