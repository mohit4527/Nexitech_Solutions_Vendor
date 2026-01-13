/// Firebase Cloud Messaging Service
///
/// Manages FCM token generation, storage, and updates
library;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class FcmService {
  static final FcmService _instance = FcmService._internal();
  factory FcmService() => _instance;
  FcmService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String _fcmTokenKey = 'fcm_token';

  String? _currentToken;

  /// Initialize FCM and get token
  Future<void> initialize() async {
    try {
      print('🔔 [FCM_SERVICE] Initializing Firebase Cloud Messaging...');

      // Request permission for notifications
      final settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      print(
          '🔔 [FCM_SERVICE] Notification permission status: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        print('✅ [FCM_SERVICE] Notification permission granted');

        // Get FCM token
        await getFcmToken();

        // Listen for token refresh
        _firebaseMessaging.onTokenRefresh.listen((newToken) {
          print('🔄 [FCM_SERVICE] Token refreshed: $newToken');
          _currentToken = newToken;
          _saveTokenToStorage(newToken);
        });
      } else {
        print('⚠️ [FCM_SERVICE] Notification permission denied');
      }
    } catch (e) {
      print('❌ [FCM_SERVICE] Error initializing FCM: $e');
    }
  }

  /// Get current FCM token
  Future<String?> getFcmToken() async {
    try {
      // Try to get from cache first
      if (_currentToken != null) {
        print('📱 [FCM_SERVICE] Using cached token');
        return _currentToken;
      }

      // Try to get from storage
      final storedToken = await _storage.read(key: _fcmTokenKey);
      if (storedToken != null && storedToken.isNotEmpty) {
        print('💾 [FCM_SERVICE] Using stored token');
        _currentToken = storedToken;
        return storedToken;
      }

      // Get new token from Firebase
      print('🔄 [FCM_SERVICE] Fetching new FCM token...');
      final token = await _firebaseMessaging.getToken();

      if (token != null) {
        print('✅ [FCM_SERVICE] FCM Token obtained successfully');
        print('📱 [FCM_TOKEN] ========================================');
        print('📱 [FCM_TOKEN] $token');
        print('📱 [FCM_TOKEN] ========================================');
        _currentToken = token;
        await _saveTokenToStorage(token);
        return token;
      } else {
        print('⚠️ [FCM_SERVICE] FCM Token is null');
        return null;
      }
    } catch (e) {
      print('❌ [FCM_SERVICE] Error getting FCM token: $e');
      return null;
    }
  }

  /// Save token to secure storage
  Future<void> _saveTokenToStorage(String token) async {
    try {
      await _storage.write(key: _fcmTokenKey, value: token);
      print('💾 [FCM_SERVICE] Token saved to secure storage');
    } catch (e) {
      print('❌ [FCM_SERVICE] Error saving token: $e');
    }
  }

  /// Clear stored token
  Future<void> clearToken() async {
    try {
      await _storage.delete(key: _fcmTokenKey);
      _currentToken = null;
      print('🗑️ [FCM_SERVICE] Token cleared');
    } catch (e) {
      print('❌ [FCM_SERVICE] Error clearing token: $e');
    }
  }

  /// Delete FCM token from Firebase
  Future<void> deleteToken() async {
    try {
      await _firebaseMessaging.deleteToken();
      await clearToken();
      print('🗑️ [FCM_SERVICE] Token deleted from Firebase');
    } catch (e) {
      print('❌ [FCM_SERVICE] Error deleting token: $e');
    }
  }
}
