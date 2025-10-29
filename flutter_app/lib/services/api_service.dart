import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:crud_mobile/models/user.dart';
import 'package:crud_mobile/utils/constants.dart';

class ApiService {
  static final String baseUrl = AppConstants.apiBaseUrl;

  // Login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      print('DEBUG: API baseUrl: $baseUrl');
      print('DEBUG: Login URL: $baseUrl/auth/login');
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      print('DEBUG: Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        final error = jsonDecode(response.body);
        return {'success': false, 'error': error['error'] ?? 'Login failed'};
      }
    } catch (e) {
      print('DEBUG: Catch error: $e');
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  // Create user
  static Future<Map<String, dynamic>> createUser({
    required String username,
    required String email,
    required String password,
    File? imageFile,
  }) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/users'));
      request.fields['username'] = username;
      request.fields['email'] = email;
      request.fields['password'] = password;

      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('image', imageFile.path),
        );
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 201) {
        return {
          'success': true,
          'data': User.fromJson(jsonDecode(responseBody))
        };
      } else {
        final error = jsonDecode(responseBody);
        return {
          'success': false,
          'error': error['error'] ?? 'Create user failed'
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  // Get all users
  static Future<Map<String, dynamic>> getUsers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final users = data.map((json) => User.fromJson(json)).toList();
        return {'success': true, 'data': users};
      } else {
        return {'success': false, 'error': 'Failed to load users'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  // Get user by id
  static Future<Map<String, dynamic>> getUserById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': User.fromJson(jsonDecode(response.body))
        };
      } else {
        return {'success': false, 'error': 'User not found'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  // Update user
  static Future<Map<String, dynamic>> updateUser({
    required String id,
    String? username,
    String? email,
    String? password,
    File? imageFile,
  }) async {
    try {
      var request =
          http.MultipartRequest('PUT', Uri.parse('$baseUrl/users/$id'));

      if (username != null) request.fields['username'] = username;
      if (email != null) request.fields['email'] = email;
      if (password != null) request.fields['password'] = password;

      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('image', imageFile.path),
        );
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': User.fromJson(jsonDecode(responseBody))
        };
      } else {
        final error = jsonDecode(responseBody);
        return {'success': false, 'error': error['error'] ?? 'Update failed'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  // Delete user
  static Future<Map<String, dynamic>> deleteUser(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/users/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        return {'success': false, 'error': 'Delete failed'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  // Change password
  static Future<Map<String, dynamic>> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/$userId/change-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        }),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'error': error['error'] ?? 'Change password failed'
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  // ============ PRODUCT METHODS ============

  // Get all products
  static Future<Map<String, dynamic>> getProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to load products'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  // Get product by id
  static Future<Map<String, dynamic>> getProductById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Product not found'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  // Create product
  static Future<Map<String, dynamic>> createProduct({
    required String name,
    required String brand,
    required double price,
    String? description,
    File? imageFile,
    dynamic webImageBytes,
    String? webImageName,
  }) async {
    try {
      var request =
          http.MultipartRequest('POST', Uri.parse('$baseUrl/products'));
      request.fields['name'] = name;
      request.fields['brand'] = brand;
      request.fields['price'] = price.toString();
      if (description != null) request.fields['description'] = description;

      // Handle both mobile (File) and web (bytes) image
      print(
          'createProduct - imageFile: ${imageFile != null}, webImageBytes: ${webImageBytes != null}, webImageName: $webImageName');
      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('image', imageFile.path),
        );
        print('Added mobile image from file');
      } else if (webImageBytes != null && webImageName != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            webImageBytes,
            filename: webImageName,
          ),
        );
        print('Added web image: $webImageName (${webImageBytes.length} bytes)');
      } else {
        print('No image provided');
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 201) {
        return {'success': true, 'data': jsonDecode(responseBody)};
      } else {
        final error = jsonDecode(responseBody);
        return {
          'success': false,
          'error': error['error'] ?? 'Create product failed'
        };
      }
    } catch (e) {
      print('Error creating product: $e');
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  // Update product
  static Future<Map<String, dynamic>> updateProduct({
    required String id,
    String? name,
    String? brand,
    double? price,
    String? description,
    File? imageFile,
    dynamic webImageBytes,
    String? webImageName,
  }) async {
    try {
      var request =
          http.MultipartRequest('PUT', Uri.parse('$baseUrl/products/$id'));

      if (name != null) request.fields['name'] = name;
      if (brand != null) request.fields['brand'] = brand;
      if (price != null) request.fields['price'] = price.toString();
      if (description != null) request.fields['description'] = description;

      // Handle both mobile (File) and web (bytes) image
      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('image', imageFile.path),
        );
      } else if (webImageBytes != null && webImageName != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            webImageBytes,
            filename: webImageName,
          ),
        );
        print('Added web image: $webImageName (${webImageBytes.length} bytes)');
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(responseBody)};
      } else {
        final error = jsonDecode(responseBody);
        return {'success': false, 'error': error['error'] ?? 'Update failed'};
      }
    } catch (e) {
      print('Error updating product: $e');
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  // Delete product
  static Future<Map<String, dynamic>> deleteProduct(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/products/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        return {'success': false, 'error': 'Delete failed'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }
}
