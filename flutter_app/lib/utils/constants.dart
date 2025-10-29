/// Application constants
class AppConstants {
  /// Backend API base URL
  /// Using 127.0.0.1 instead of localhost for better web compatibility
  static const String apiBaseUrl = 'http://127.0.0.1:3000/api';

  /// Backend server base URL (for file serving)
  static const String serverBaseUrl = 'http://127.0.0.1:3000';

  /// Build image URL for product/user images
  static String buildImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return '';
    }
    return '$serverBaseUrl$imagePath';
  }
}
