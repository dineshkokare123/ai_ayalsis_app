import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Secure configuration for API keys and app settings
class AppConfig {
  /// Gemini API Key - Load from environment
  static String get geminiApiKey {
    return dotenv.env['GEMINI_API_KEY'] ?? '';
  }

  /// Check if API key is configured
  static bool get hasGeminiApiKey {
    return geminiApiKey.isNotEmpty && geminiApiKey != 'your_api_key_here';
  }

  /// App name
  static String get appName {
    return dotenv.env['APP_NAME'] ?? 'Smart AI Vision';
  }

  /// App version
  static String get appVersion {
    return dotenv.env['APP_VERSION'] ?? '1.0.0';
  }

  /// Model paths
  static const String objectDetectionModel =
      'assets/models/ssd_mobilenet.tflite';
  static const String imageClassificationModel =
      'assets/models/mobilenet_v1_1.0_224.tflite';

  /// Max image size for ML processing
  static const int maxImageSize = 1024;

  /// Confidence threshold for ML predictions
  static const double confidenceThreshold = 0.5;
}
