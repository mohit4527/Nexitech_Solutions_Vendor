/// Token debugging utility
library;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/constants.dart';

class TokenDebugger {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  /// Check if tokens exist in storage
  static Future<void> checkTokensInStorage() async {
    print('🔍 [TOKEN_DEBUG] Checking tokens in secure storage...');

    final accessToken = await _storage.read(key: AppConstants.accessTokenKey);
    final refreshToken = await _storage.read(key: AppConstants.refreshTokenKey);
    final userData = await _storage.read(key: AppConstants.userDataKey);

    print('🔍 [TOKEN_DEBUG] Access Token Key: ${AppConstants.accessTokenKey}');
    print(
        '🔍 [TOKEN_DEBUG] Access Token Present: ${accessToken != null && accessToken.isNotEmpty}');
    if (accessToken != null) {
      print('🔍 [TOKEN_DEBUG] Access Token Length: ${accessToken.length}');
      print(
          '🔍 [TOKEN_DEBUG] Access Token Preview: ${accessToken.substring(0, accessToken.length > 20 ? 20 : accessToken.length)}...');
    }

    print(
        '🔍 [TOKEN_DEBUG] Refresh Token Key: ${AppConstants.refreshTokenKey}');
    print(
        '🔍 [TOKEN_DEBUG] Refresh Token Present: ${refreshToken != null && refreshToken.isNotEmpty}');
    if (refreshToken != null) {
      print('🔍 [TOKEN_DEBUG] Refresh Token Length: ${refreshToken.length}');
    }

    print('🔍 [TOKEN_DEBUG] User Data Key: ${AppConstants.userDataKey}');
    print(
        '🔍 [TOKEN_DEBUG] User Data Present: ${userData != null && userData.isNotEmpty}');
    if (userData != null) {
      print('🔍 [TOKEN_DEBUG] User Data Length: ${userData.length}');
    }

    print('🔍 [TOKEN_DEBUG] === End Token Check ===');
  }

  /// Clear all tokens
  static Future<void> clearAllTokens() async {
    print('🧹 [TOKEN_DEBUG] Clearing all tokens...');

    await _storage.delete(key: AppConstants.accessTokenKey);
    await _storage.delete(key: AppConstants.refreshTokenKey);
    await _storage.delete(key: AppConstants.userDataKey);

    print('🧹 [TOKEN_DEBUG] All tokens cleared');
  }

  /// Manually set tokens for testing
  static Future<void> setTestTokens(String accessToken,
      {String? refreshToken}) async {
    print('🧪 [TOKEN_DEBUG] Setting test tokens...');

    await _storage.write(key: AppConstants.accessTokenKey, value: accessToken);

    if (refreshToken != null) {
      await _storage.write(
          key: AppConstants.refreshTokenKey, value: refreshToken);
    }

    print('🧪 [TOKEN_DEBUG] Test tokens set');
    await checkTokensInStorage();
  }
}
