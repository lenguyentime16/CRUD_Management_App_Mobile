/// Application constants
class AppConstants {
  /// Backend API base URL
  /// Using device IP for Android connection (192.168.1.27)
  static const String apiBaseUrl = 'http://192.168.1.27:3000/api';

  /// Backend server base URL (for file serving)
  static const String serverBaseUrl = 'http://192.168.1.27:3000';

  /// Build image URL for product/user images
  static String buildImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return '';
    }
    return '$serverBaseUrl$imagePath';
  }
}
