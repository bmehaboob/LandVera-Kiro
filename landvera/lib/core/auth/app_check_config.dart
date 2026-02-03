import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

/// Configuration for Firebase App Check
/// 
/// Enables App Check for API security as specified in Requirements 1.6
class AppCheckConfig {
  /// Initialize Firebase App Check with appropriate providers
  /// 
  /// Uses different attestation providers based on platform:
  /// - Android: Play Integrity (production) or Debug (development)
  /// - iOS: Device Check (production) or Debug (development)
  /// - Web: reCAPTCHA v3 (production) or Debug (development)
  static Future<void> initialize() async {
    await FirebaseAppCheck.instance.activate(
      // Android attestation provider
      androidProvider: kDebugMode 
          ? AndroidProvider.debug 
          : AndroidProvider.playIntegrity,
      
      // iOS attestation provider
      appleProvider: kDebugMode 
          ? AppleProvider.debug 
          : AppleProvider.deviceCheck,
      
      // Web attestation provider (reCAPTCHA site key should be configured)
      webProvider: kDebugMode
          ? ReCaptchaEnterpriseProvider('debug-token')
          : ReCaptchaEnterpriseProvider('your-recaptcha-site-key'),
    );
  }

  /// Get the current App Check token
  /// 
  /// Returns null if App Check is not initialized or token retrieval fails.
  static Future<String?> getToken() async {
    try {
      return await FirebaseAppCheck.instance.getToken();
    } catch (e) {
      debugPrint('Failed to get App Check token: $e');
      return null;
    }
  }

  /// Set up token refresh listener
  /// 
  /// Useful for monitoring token changes and handling token refresh events.
  static void setTokenRefreshListener(void Function(String?) onTokenRefresh) {
    FirebaseAppCheck.instance.onTokenChange.listen(onTokenRefresh);
  }
}
